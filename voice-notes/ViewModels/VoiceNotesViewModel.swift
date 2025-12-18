//
//  VoiceNotesViewModel.swift
//  voice-notes
//

import SwiftUI
import SwiftData

@Observable
class VoiceNotesViewModel {
    let permissionManager = PermissionManager()
    let recorderService = AudioRecorderService()
    let playerService = AudioPlayerService()
    let transcriptionService = TranscriptionService()

    var currentRecordingFileName: String?
    var showingRecordingSheet = false
    var errorMessage: String?
    var showingError = false

    // MARK: - Recording

    func startRecording() {
        guard permissionManager.microphonePermission == .granted else {
            showError("Microphone permission required")
            return
        }

        do {
            currentRecordingFileName = try recorderService.startRecording()
        } catch {
            showError("Failed to start recording: \(error.localizedDescription)")
        }
    }

    func stopRecording(modelContext: ModelContext) {
        guard let fileName = currentRecordingFileName else { return }

        let duration = recorderService.stopRecording()

        let note = VoiceNote(
            audioFileName: fileName,
            duration: duration
        )

        modelContext.insert(note)
        currentRecordingFileName = nil
    }

    func cancelRecording() {
        recorderService.cancelRecording()
        currentRecordingFileName = nil
    }

    // MARK: - Playback

    func loadAudio(for note: VoiceNote) {
        guard let url = note.audioURL else {
            showError("Audio file not found")
            return
        }

        do {
            try playerService.loadAudio(from: url)
        } catch {
            showError("Failed to load audio: \(error.localizedDescription)")
        }
    }

    func togglePlayback() {
        if playerService.isPlaying {
            playerService.pause()
        } else {
            playerService.play()
        }
    }

    func stopPlayback() {
        playerService.stop()
    }

    // MARK: - Transcription

    func transcribe(note: VoiceNote) async {
        guard permissionManager.speechPermission == .granted else {
            showError("Speech recognition permission required")
            return
        }

        guard let url = note.audioURL else {
            showError("Audio file not found")
            return
        }

        note.isTranscribing = true

        do {
            let transcription = try await transcriptionService.transcribe(audioURL: url)
            await MainActor.run {
                note.transcription = transcription
                note.isTranscribing = false
            }
        } catch {
            await MainActor.run {
                note.isTranscribing = false
                showError(error.localizedDescription)
            }
        }
    }

    // MARK: - Delete

    func deleteNote(_ note: VoiceNote, modelContext: ModelContext) {
        if let url = note.audioURL {
            try? FileManager.default.removeItem(at: url)
        }
        modelContext.delete(note)
    }

    // MARK: - Permissions

    func requestPermissions() async {
        _ = await permissionManager.requestAllPermissions()
    }

    // MARK: - Error Handling

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}
