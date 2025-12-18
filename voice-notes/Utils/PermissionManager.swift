//
//  PermissionManager.swift
//  voice-notes
//

import AVFoundation
import Speech

@Observable
class PermissionManager {
    var microphonePermission: PermissionStatus = .unknown
    var speechPermission: PermissionStatus = .unknown

    enum PermissionStatus {
        case unknown
        case granted
        case denied
    }

    var allPermissionsGranted: Bool {
        microphonePermission == .granted && speechPermission == .granted
    }

    init() {
        checkPermissions()
    }

    func checkPermissions() {
        checkMicrophonePermission()
        checkSpeechPermission()
    }

    private func checkMicrophonePermission() {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            microphonePermission = .granted
        case .denied:
            microphonePermission = .denied
        case .undetermined:
            microphonePermission = .unknown
        @unknown default:
            microphonePermission = .unknown
        }
    }

    private func checkSpeechPermission() {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            speechPermission = .granted
        case .denied, .restricted:
            speechPermission = .denied
        case .notDetermined:
            speechPermission = .unknown
        @unknown default:
            speechPermission = .unknown
        }
    }

    func requestMicrophonePermission() async -> Bool {
        let granted = await AVAudioApplication.requestRecordPermission()
        await MainActor.run {
            microphonePermission = granted ? .granted : .denied
        }
        return granted
    }

    func requestSpeechPermission() async -> Bool {
        return await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                let granted = status == .authorized
                Task { @MainActor in
                    self.speechPermission = granted ? .granted : .denied
                }
                continuation.resume(returning: granted)
            }
        }
    }

    func requestAllPermissions() async -> Bool {
        let micGranted = await requestMicrophonePermission()
        let speechGranted = await requestSpeechPermission()
        return micGranted && speechGranted
    }
}
