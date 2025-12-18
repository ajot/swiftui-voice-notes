# MVVM Architecture - How the App Works

## MVC vs MVVM

```
MVC (Traditional iOS - UIKit)          MVVM (SwiftUI)
┌─────────────────────┐                ┌─────────────────────┐
│       View          │                │       View          │
│   (UIViewController)│                │   (SwiftUI View)    │
└─────────┬───────────┘                └─────────┬───────────┘
          │                                      │
          │ controls                             │ observes
          ▼                                      ▼
┌─────────────────────┐                ┌─────────────────────┐
│    Controller       │                │    ViewModel        │
│  (mixed with View)  │                │  (business logic)   │
└─────────┬───────────┘                └─────────┬───────────┘
          │                                      │
          │ updates                              │ uses
          ▼                                      ▼
┌─────────────────────┐                ┌─────────────────────┐
│       Model         │                │       Model         │
│      (data)         │                │      (data)         │
└─────────────────────┘                └─────────────────────┘
```

---

## What Each Layer Does

### Model (Data) → `VoiceNote.swift`
Just data. No logic. "What is a voice note?"
```swift
@Model
class VoiceNote {
    var title: String
    var audioFileName: String
    var transcription: String?
}
```

### View (UI) → `ContentView.swift`, `RecordingView.swift`, etc.
Just UI. Displays things, handles taps. "What does the user see?"
```swift
struct RecordingView: View {
    var body: some View {
        Button { viewModel.startRecording() }  // Just tells ViewModel what happened
    }
}
```

### ViewModel (Brain) → `VoiceNotesViewModel.swift`
Business logic. Connects everything. "What happens when user does X?"
```swift
class VoiceNotesViewModel {
    func startRecording() {
        // Check permissions
        // Tell recorder service to record
        // Handle errors
    }
}
```

### Services (Specialists) → `AudioRecorderService.swift`, etc.
Specific technical tasks. "How do I actually record audio?"
```swift
class AudioRecorderService {
    func startRecording() {
        // AVAudioRecorder setup
        // File management
    }
}
```

---

## How They Connect (Our App)

```
┌────────────────────────────────────────────────────────────────┐
│                         VIEWS                                   │
│  ┌──────────────┐  ┌───────────────┐  ┌──────────────────┐    │
│  │ ContentView  │  │ RecordingView │  │ NoteDetailView   │    │
│  └──────┬───────┘  └───────┬───────┘  └────────┬─────────┘    │
│         │                  │                    │               │
│         └──────────────────┼────────────────────┘               │
│                            │                                    │
│                            │ all share                          │
│                            ▼                                    │
│              ┌─────────────────────────┐                       │
│              │   VoiceNotesViewModel   │ ← BRAIN               │
│              │                         │                        │
│              │  - permissionManager    │                        │
│              │  - recorderService      │                        │
│              │  - playerService        │                        │
│              │  - transcriptionService │                        │
│              └───────────┬─────────────┘                       │
│                          │                                      │
│         ┌────────────────┼────────────────┐                    │
│         │                │                │                     │
│         ▼                ▼                ▼                     │
│  ┌─────────────┐  ┌─────────────┐  ┌──────────────┐           │
│  │  Recorder   │  │   Player    │  │ Transcription │  SERVICES │
│  │  Service    │  │   Service   │  │   Service     │           │
│  └─────────────┘  └─────────────┘  └──────────────┘           │
│                                                                 │
└────────────────────────────────────────────────────────────────┘
                            │
                            │ saves/loads
                            ▼
                   ┌─────────────────┐
                   │   VoiceNote     │  MODEL (SwiftData)
                   │   (database)    │
                   └─────────────────┘
```

---

## Real Example Flow: Recording a Note

```
1. User taps Record button
   │
   ▼
2. RecordingView (VIEW) sees tap
   │  "I don't know how to record, I'll ask ViewModel"
   │
   ▼
3. VoiceNotesViewModel (VIEWMODEL) receives request
   │  "Let me check permissions first..."
   │  "OK, I'll tell the recorder service to start"
   │
   ▼
4. AudioRecorderService (SERVICE) does the work
   │  "I know how to use AVAudioRecorder"
   │  "Recording to Documents/abc123.m4a"
   │
   ▼
5. User taps Stop
   │
   ▼
6. ViewModel creates VoiceNote (MODEL) and saves it
   │
   ▼
7. ContentView (VIEW) automatically updates
   "SwiftData told me there's a new note, I'll show it"
```

---

## Code Flow: What Happens When You Tap Record

### 1. Button Tap → `RecordingView.swift:77-83`
```swift
Button {
    if viewModel.recorderService.isRecording {
        // Stop recording (if already recording)
    } else {
        viewModel.startRecording()  // ← This gets called
    }
}
```

### 2. ViewModel → `VoiceNotesViewModel.swift:26-36`
```swift
func startRecording() {
    // Check permission first
    guard permissionManager.microphonePermission == .granted else {
        showError("Microphone permission required")
        return
    }

    // Delegate to recorder service
    currentRecordingFileName = try recorderService.startRecording()
}
```

### 3. Recorder Service → `AudioRecorderService.swift:24-52`
```swift
func startRecording() throws -> String {
    // A. Configure audio session
    try setupAudioSession()  // Sets category to .playAndRecord

    // B. Generate unique filename
    let fileName = "\(UUID().uuidString).m4a"

    // C. Build file path in Documents folder
    let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    let audioFileURL = documentsPath.appendingPathComponent(fileName)

    // D. Configure recording settings (AAC format, 44.1kHz, mono)
    let settings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44100,
        AVNumberOfChannelsKey: 1,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]

    // E. Create and start recorder
    audioRecorder = try AVAudioRecorder(url: audioFileURL, settings: settings)
    audioRecorder?.record()  // ← Recording starts here

    // F. Start timer to track duration
    isRecording = true
    startTimer()

    return fileName  // Return filename so we can save it later
}
```

---

## Why Separate Files?

| Without separation | With separation |
|-------------------|-----------------|
| One huge file with everything | Small focused files |
| Hard to find things | Easy to find things |
| Change one thing, break others | Change one thing safely |
| Can't test pieces | Can test each piece |

---

## The Magic: `@Observable`

Views automatically update when ViewModel changes:

```swift
// ViewModel
@Observable
class VoiceNotesViewModel {
    var isRecording = false  // When this changes...
}

// View
struct RecordingView: View {
    var body: some View {
        Text(viewModel.isRecording ? "Recording" : "Ready")  // ...this updates automatically
    }
}
```

No manual "refresh" needed. SwiftUI watches for changes.

---

## File Structure Summary

```
voice-notes/
├── voice_notesApp.swift              # App entry point
├── Models/
│   └── VoiceNote.swift               # DATA - what is a voice note?
├── Services/
│   ├── AudioRecorderService.swift    # HOW to record audio
│   ├── AudioPlayerService.swift      # HOW to play audio
│   └── TranscriptionService.swift    # HOW to transcribe
├── ViewModels/
│   └── VoiceNotesViewModel.swift     # BRAIN - coordinates everything
├── Views/
│   ├── ContentView.swift             # UI - list of notes
│   ├── RecordingView.swift           # UI - recording screen
│   └── NoteDetailView.swift          # UI - note details
└── Utils/
    └── PermissionManager.swift       # Handles permissions
```
