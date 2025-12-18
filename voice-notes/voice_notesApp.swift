//
//  voice_notesApp.swift
//  voice-notes
//

import SwiftUI
import SwiftData

@main
struct voice_notesApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: VoiceNote.self)
    }
}
