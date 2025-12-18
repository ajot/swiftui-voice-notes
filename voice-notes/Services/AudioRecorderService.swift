//
//  AudioRecorderService.swift
//  voice-notes
//

import AVFoundation

@Observable
class AudioRecorderService: NSObject {
    private var audioRecorder: AVAudioRecorder?
    private var recordingStartTime: Date?

    var isRecording = false
    var currentTime: TimeInterval = 0
    var errorMessage: String?

    private var timer: Timer?

    var formattedCurrentTime: String {
        let minutes = Int(currentTime) / 60
        let seconds = Int(currentTime) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    func setupAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try audioSession.setActive(true)
    }

    func startRecording() throws -> String {
        try setupAudioSession()

        let fileName = "\(UUID().uuidString).m4a"
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFileURL = documentsPath.appendingPathComponent(fileName)

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        audioRecorder = try AVAudioRecorder(url: audioFileURL, settings: settings)
        audioRecorder?.delegate = self
        audioRecorder?.record()

        isRecording = true
        recordingStartTime = Date()
        currentTime = 0
        errorMessage = nil

        startTimer()

        return fileName
    }

    func stopRecording() -> TimeInterval {
        audioRecorder?.stop()
        stopTimer()

        let duration = currentTime
        isRecording = false
        audioRecorder = nil
        recordingStartTime = nil

        return duration
    }

    func cancelRecording() {
        guard let recorder = audioRecorder else { return }

        let url = recorder.url
        recorder.stop()
        stopTimer()

        try? FileManager.default.removeItem(at: url)

        isRecording = false
        audioRecorder = nil
        recordingStartTime = nil
        currentTime = 0
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let startTime = self.recordingStartTime else { return }
            self.currentTime = Date().timeIntervalSince(startTime)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

extension AudioRecorderService: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            errorMessage = "Recording failed"
        }
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        errorMessage = error?.localizedDescription ?? "Encoding error"
        isRecording = false
    }
}
