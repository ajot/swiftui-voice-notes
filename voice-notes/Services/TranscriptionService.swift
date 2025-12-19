//
//  TranscriptionService.swift
//  voice-notes
//

import Foundation

@Observable
class TranscriptionService {
    /// Current transcription engine (default: Apple)
//    var engine: TranscriptionEngine = AppleTranscriptionEngine()
    var engine: TranscriptionEngine = WhisperTranscriptionEngine()


    var isTranscribing = false
    var errorMessage: String?

    /// Name of the current engine
    var engineName: String {
        engine.name
    }

    /// Whether the current engine is available
    var isAvailable: Bool {
        engine.isAvailable
    }

    /// Switch to a different transcription engine
    func setEngine(_ engine: TranscriptionEngine) {
        self.engine = engine
    }

    /// Transcribe audio using the current engine
    func transcribe(audioURL: URL) async throws -> String {
        guard engine.isAvailable else {
            throw TranscriptionError.engineUnavailable
        }

        isTranscribing = true
        defer { isTranscribing = false }

        return try await engine.transcribe(audioURL: audioURL)
    }
}
