//
//  RecordingView.swift
//  voice-notes
//

import SwiftUI
import SwiftData

struct RecordingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: VoiceNotesViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 40) {
                Spacer()

                recordingIndicator

                timerDisplay

                Spacer()

                recordButton

                Spacer()
            }
            .padding()
            .navigationTitle("New Recording")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if viewModel.recorderService.isRecording {
                            viewModel.cancelRecording()
                        }
                        dismiss()
                    }
                }

                if viewModel.recorderService.isRecording {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            viewModel.stopRecording(modelContext: modelContext)
                            dismiss()
                        }
                    }
                }
            }
        }
    }

    private var recordingIndicator: some View {
        ZStack {
            Circle()
                .fill(viewModel.recorderService.isRecording ? Color.red.opacity(0.2) : Color.gray.opacity(0.1))
                .frame(width: 200, height: 200)

            Circle()
                .fill(viewModel.recorderService.isRecording ? Color.red.opacity(0.4) : Color.gray.opacity(0.2))
                .frame(width: 150, height: 150)

            Image(systemName: viewModel.recorderService.isRecording ? "waveform" : "mic.fill")
                .font(.system(size: 50))
                .foregroundStyle(viewModel.recorderService.isRecording ? .red : .gray)
                .symbolEffect(.variableColor, isActive: viewModel.recorderService.isRecording)
        }
    }

    private var timerDisplay: some View {
        Text(viewModel.recorderService.formattedCurrentTime)
            .font(.system(size: 48, weight: .light, design: .monospaced))
            .foregroundStyle(viewModel.recorderService.isRecording ? .primary : .secondary)
    }

    private var recordButton: some View {
        Button {
            if viewModel.recorderService.isRecording {
                viewModel.stopRecording(modelContext: modelContext)
                dismiss()
            } else {
                viewModel.startRecording()
            }
        } label: {
            ZStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 80, height: 80)

                if viewModel.recorderService.isRecording {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                } else {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 30, height: 30)
                }
            }
        }
        .accessibilityLabel(viewModel.recorderService.isRecording ? "Stop Recording" : "Start Recording")
    }
}

#Preview {
    RecordingView(viewModel: VoiceNotesViewModel())
        .modelContainer(for: VoiceNote.self, inMemory: true)
}
