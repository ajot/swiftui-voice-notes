//
//  ContentView.swift
//  voice-notes
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \VoiceNote.dateCreated, order: .reverse) private var notes: [VoiceNote]
    @State private var viewModel = VoiceNotesViewModel()
    @State private var showingRecording = false

    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    emptyStateView
                } else {
                    notesList
                }
            }
            .navigationTitle("Voice Notes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingRecording = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(!viewModel.permissionManager.microphonePermission.isGranted)
                }
            }
            .sheet(isPresented: $showingRecording) {
                RecordingView(viewModel: viewModel)
            }
            .alert("Error", isPresented: $viewModel.showingError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error")
            }
            .task {
                await viewModel.requestPermissions()
            }
        }
        .environment(viewModel)
    }

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Voice Notes", systemImage: "waveform")
        } description: {
            Text("Tap the + button to record your first voice note")
        } actions: {
            Button {
                showingRecording = true
            } label: {
                Text("Record Note")
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.permissionManager.microphonePermission.isGranted)
        }
    }

    private var notesList: some View {
        List {
            ForEach(notes) { note in
                NavigationLink(destination: NoteDetailView(note: note, viewModel: viewModel)) {
                    VoiceNoteRow(note: note)
                }
            }
            .onDelete(perform: deleteNotes)
        }
    }

    private func deleteNotes(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteNote(notes[index], modelContext: modelContext)
        }
    }
}

struct VoiceNoteRow: View {
    let note: VoiceNote

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title)
                .font(.headline)

            HStack {
                Text(note.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(note.formattedDuration)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if note.transcription != nil {
                    Image(systemName: "text.quote")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

extension PermissionManager.PermissionStatus {
    var isGranted: Bool {
        self == .granted
    }
}

#Preview {
    ContentView()
        .modelContainer(for: VoiceNote.self, inMemory: true)
}
