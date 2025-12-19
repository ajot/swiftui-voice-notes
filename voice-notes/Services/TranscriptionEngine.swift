//
//  TranscriptionEngine.swift
//  voice-notes
//

import Foundation

/// Protocol defining what any transcription engine must do
protocol TranscriptionEngine {
    /// Display name for the engine
    var name: String { get }

    /// Whether the engine is ready to use
    var isAvailable: Bool { get }

    /// Transcribe audio file to text
    func transcribe(audioURL: URL) async throws -> String
}

/// Errors that can occur during transcription
enum TranscriptionError: LocalizedError {
    case engineUnavailable
    case transcriptionFailed(String)
    case noResult
    case networkError(String)
    case invalidAPIKey

    var errorDescription: String? {
        switch self {
        case .engineUnavailable:
            return "Transcription engine is not available"
        case .transcriptionFailed(let message):
            return "Transcription failed: \(message)"
        case .noResult:
            return "No transcription result was returned"
        case .networkError(let message):
            return "Network error: \(message)"
        case .invalidAPIKey:
            return "Invalid API key"
        }
    }
}
