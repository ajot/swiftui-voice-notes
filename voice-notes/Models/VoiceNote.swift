//
//  VoiceNote.swift
//  voice-notes
//

import Foundation
import SwiftData

@Model
class VoiceNote {
    var id: UUID
    var title: String
    var dateCreated: Date
    var audioFileName: String
    var transcription: String?
    var duration: TimeInterval
    var isTranscribing: Bool

    init(
        id: UUID = UUID(),
        title: String = "New Recording",
        dateCreated: Date = Date(),
        audioFileName: String,
        transcription: String? = nil,
        duration: TimeInterval = 0,
        isTranscribing: Bool = false
    ) {
        self.id = id
        self.title = title
        self.dateCreated = dateCreated
        self.audioFileName = audioFileName
        self.transcription = transcription
        self.duration = duration
        self.isTranscribing = isTranscribing
    }

    var audioURL: URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documentsPath.appendingPathComponent(audioFileName)
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: dateCreated)
    }
}
