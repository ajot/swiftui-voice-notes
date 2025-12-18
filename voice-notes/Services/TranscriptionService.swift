//
//  TranscriptionService.swift
//  voice-notes
//

import Speech

@Observable
class TranscriptionService {
    private let recognizer: SFSpeechRecognizer?
    private var recognitionTask: SFSpeechRecognitionTask?

    var isTranscribing = false
    var errorMessage: String?

    init() {
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    }

    var isAvailable: Bool {
        recognizer?.isAvailable ?? false
    }

    func transcribe(audioURL: URL) async throws -> String {
        guard let recognizer = recognizer, recognizer.isAvailable else {
            throw TranscriptionError.recognizerUnavailable
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = SFSpeechURLRecognitionRequest(url: audioURL)
            request.shouldReportPartialResults = false
            request.addsPunctuation = true

            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                guard let self = self else { return }

                if let error = error {
                    self.isTranscribing = false
                    continuation.resume(throwing: TranscriptionError.recognitionFailed(error.localizedDescription))
                    return
                }

                guard let result = result else {
                    self.isTranscribing = false
                    continuation.resume(throwing: TranscriptionError.noResult)
                    return
                }

                if result.isFinal {
                    self.isTranscribing = false
                    let transcription = result.bestTranscription.formattedString
                    continuation.resume(returning: transcription)
                }
            }

            isTranscribing = true
        }
    }

    func cancelTranscription() {
        recognitionTask?.cancel()
        recognitionTask = nil
        isTranscribing = false
    }
}

enum TranscriptionError: LocalizedError {
    case recognizerUnavailable
    case recognitionFailed(String)
    case noResult

    var errorDescription: String? {
        switch self {
        case .recognizerUnavailable:
            return "Speech recognition is not available on this device"
        case .recognitionFailed(let message):
            return "Transcription failed: \(message)"
        case .noResult:
            return "No transcription result was returned"
        }
    }
}
