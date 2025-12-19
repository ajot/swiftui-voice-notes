//
//  NoteDetailView.swift
//  voice-notes
//

import SwiftUI
import SwiftData
import UIKit

enum TranscriptionEngineOption: String, CaseIterable {
    case apple = "Apple"
    case whisper = "Whisper"
}

struct NoteDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var note: VoiceNote
    @Bindable var viewModel: VoiceNotesViewModel

    @State private var showingDeleteConfirmation = false
    @State private var showingCopiedFeedback = false
    @State private var selectedEngine: TranscriptionEngineOption = .apple

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                titleSection

                playbackSection

                transcriptionSection

                Spacer(minLength: 40)
            }
            .padding()
        }
        .navigationTitle("Voice Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .confirmationDialog("Delete Note?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                viewModel.deleteNote(note, modelContext: modelContext)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete the recording and transcription.")
        }
        .onAppear {
            viewModel.loadAudio(for: note)
        }
        .onDisappear {
            viewModel.stopPlayback()
            viewModel.playerService.cleanup()
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Title")
                .font(.caption)
                .foregroundStyle(.secondary)

            TextField("Note title", text: $note.title)
                .textFieldStyle(.roundedBorder)

            Text(note.formattedDate)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var playbackSection: some View {
        VStack(spacing: 16) {
            Text("Recording")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack {
                Text(viewModel.playerService.formattedCurrentTime)
                    .font(.caption)
                    .monospacedDigit()

                ProgressView(value: viewModel.playerService.progress)
                    .progressViewStyle(.linear)

                Text(viewModel.playerService.formattedDuration)
                    .font(.caption)
                    .monospacedDigit()
            }

            HStack(spacing: 40) {
                Button {
                    viewModel.playerService.seek(to: max(0, viewModel.playerService.currentTime - 10))
                } label: {
                    Image(systemName: "gobackward.10")
                        .font(.title2)
                }

                Button {
                    viewModel.togglePlayback()
                } label: {
                    Image(systemName: viewModel.playerService.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 60))
                }

                Button {
                    viewModel.playerService.seek(to: min(viewModel.playerService.duration, viewModel.playerService.currentTime + 10))
                } label: {
                    Image(systemName: "goforward.10")
                        .font(.title2)
                }
            }
            .foregroundStyle(.primary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var transcriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Transcription")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                if note.isTranscribing {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }

            if note.transcription == nil && !note.isTranscribing {
                VStack(spacing: 12) {
                    Picker("Engine", selection: $selectedEngine) {
                        ForEach(TranscriptionEngineOption.allCases, id: \.self) { engine in
                            Text(engine.rawValue).tag(engine)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedEngine) { _, newValue in
                        switch newValue {
                        case .apple:
                            viewModel.transcriptionService.setEngine(AppleTranscriptionEngine())
                        case .whisper:
                            viewModel.transcriptionService.setEngine(WhisperTranscriptionEngine(apiKey: Secrets.openAIKey))
                        }
                    }

                    Button {
                        Task {
                            await viewModel.transcribe(note: note)
                        }
                    } label: {
                        Label("Transcribe", systemImage: "text.quote")
                    }
                    .buttonStyle(.bordered)
                    .disabled(!viewModel.permissionManager.speechPermission.isGranted)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            if let transcription = note.transcription {
                VStack(alignment: .leading, spacing: 8) {
                    Text(transcription)
                        .font(.body)

                    Divider()

                    Button {
                        UIPasteboard.general.string = transcription
                        showingCopiedFeedback = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showingCopiedFeedback = false
                        }
                    } label: {
                        HStack {
                            Image(systemName: showingCopiedFeedback ? "checkmark" : "doc.on.doc")
                            Text(showingCopiedFeedback ? "Copied!" : "Copy transcript")
                        }
                        .font(.caption)
                        .foregroundStyle(showingCopiedFeedback ? .green : .blue)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else if note.isTranscribing {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        ProgressView()
                        Text("Transcribing...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

#Preview {
    NavigationStack {
        NoteDetailView(
            note: VoiceNote(audioFileName: "test.m4a", duration: 125),
            viewModel: VoiceNotesViewModel()
        )
    }
    .modelContainer(for: VoiceNote.self, inMemory: true)
}
