//
//  WhisperTranscriptionEngine.swift
//  voice-notes
//

import Foundation

/// OpenAI Whisper API transcription engine
class WhisperTranscriptionEngine: TranscriptionEngine {
    private let apiKey: String
    private let apiURL = URL(string: "https://api.openai.com/v1/audio/transcriptions")!

    var name: String { "OpenAI Whisper" }

    var isAvailable: Bool {
        !apiKey.isEmpty
    }

    init(apiKey: String = "YOUR_OPENAI_KEY_HERE") {
        self.apiKey = apiKey
    }

    func transcribe(audioURL: URL) async throws -> String {
        guard isAvailable else {
            throw TranscriptionError.invalidAPIKey
        }

        // Read audio file
        let audioData: Data
        do {
            audioData = try Data(contentsOf: audioURL)
        } catch {
            throw TranscriptionError.transcriptionFailed("Could not read audio file: \(error.localizedDescription)")
        }

        // Build multipart form request
        let boundary = UUID().uuidString
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add model parameter
        body.appendString("--\(boundary)\r\n")
        body.appendString("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        body.appendString("whisper-1\r\n")

        // Add audio file
        let filename = audioURL.lastPathComponent
        body.appendString("--\(boundary)\r\n")
        body.appendString("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n")
        body.appendString("Content-Type: audio/m4a\r\n\r\n")
        body.append(audioData)
        body.appendString("\r\n")

        // Close boundary
        body.appendString("--\(boundary)--\r\n")

        request.httpBody = body

        // Make request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw TranscriptionError.networkError(error.localizedDescription)
        }

        // Check HTTP status
        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
                if httpResponse.statusCode == 401 {
                    throw TranscriptionError.invalidAPIKey
                }
                throw TranscriptionError.transcriptionFailed("HTTP \(httpResponse.statusCode): \(errorBody)")
            }
        }

        // Parse response
        do {
            let whisperResponse = try JSONDecoder().decode(WhisperResponse.self, from: data)
            return whisperResponse.text
        } catch {
            throw TranscriptionError.transcriptionFailed("Could not parse response: \(error.localizedDescription)")
        }
    }
}

// MARK: - Response Model

private struct WhisperResponse: Codable {
    let text: String
}

// MARK: - Data Extension

private extension Data {
    mutating func appendString(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
