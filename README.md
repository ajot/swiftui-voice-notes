# Voice Notes

A simple iOS app for recording voice memos and transcribing them to text.

Built while learning iOS development, using AI as a thinking partner. The goal wasn't just to ship an app—it was to understand the platform deeply enough that the next project would be easier.

---

## Why This Exists

I've built plenty of things on the web. I know the stacks, the tools, the conventions. iOS was different—not worse, just unfamiliar.

This project was an experiment in **learning while building**. Every architectural decision, every framework choice, every error message became an opportunity to understand something new about the platform.

The app itself is simple. The learning captured along the way is the real value.

For the full story of how this was built, see [BLOG-POST.md](BLOG-POST.md).

---

## What You'll Learn

If you're new to iOS (especially coming from web development), this codebase demonstrates:

### Frameworks
| Framework | Purpose |
|-----------|---------|
| **AVFoundation** | Recording and playing audio |
| **Speech** | On-device speech-to-text |
| **SwiftData** | Data persistence (modern Core Data) |
| **SwiftUI** | Declarative UI |

### Architecture
- **MVVM pattern** — how Models, Views, and ViewModels connect
- **@Observable** — reactive state without manual refresh
- **Protocol-based design** — swappable transcription engines

### Practical Skills
- Requesting and handling permissions (microphone, speech recognition)
- File storage in the Documents directory
- Async/await for long-running operations
- Building multipart form requests for REST APIs

---

## Project Structure

```
voice-notes/
├── voice_notesApp.swift              # App entry point
│
├── Models/
│   └── VoiceNote.swift               # SwiftData model
│
├── Services/
│   ├── TranscriptionEngine.swift     # Protocol for transcription engines
│   ├── AppleTranscriptionEngine.swift    # On-device (Speech framework)
│   ├── WhisperTranscriptionEngine.swift  # Cloud (OpenAI Whisper API)
│   ├── TranscriptionService.swift    # Abstraction layer
│   ├── AudioRecorderService.swift    # AVAudioRecorder wrapper
│   └── AudioPlayerService.swift      # AVAudioPlayer wrapper
│
├── ViewModels/
│   └── VoiceNotesViewModel.swift     # The "brain" — coordinates everything
│
├── Views/
│   ├── ContentView.swift             # Note list
│   ├── RecordingView.swift           # Recording interface
│   └── NoteDetailView.swift          # Playback and transcription
│
└── Utils/
    └── PermissionManager.swift       # Microphone and speech permissions
```

---

## Key Concepts

### MVVM in This App

```
┌─────────────────────────────────────────────────┐
│                    VIEWS                         │
│   ContentView  │  RecordingView  │  DetailView  │
└─────────────────────────┬───────────────────────┘
                          │
                          ▼
              ┌───────────────────────┐
              │  VoiceNotesViewModel  │  ← The brain
              └───────────┬───────────┘
                          │
         ┌────────────────┼────────────────┐
         ▼                ▼                ▼
   AudioRecorder    AudioPlayer    TranscriptionService
     Service          Service
```

- **Model** (`VoiceNote`): Just data. What is a voice note?
- **View**: Just UI. What does the user see?
- **ViewModel**: The brain. What happens when user taps Record?
- **Services**: Specialists. How do I actually record audio?

### Swappable Transcription Engines

The app uses a protocol to define what any transcription engine must do:

```swift
protocol TranscriptionEngine {
    var name: String { get }
    var isAvailable: Bool { get }
    func transcribe(audioURL: URL) async throws -> String
}
```

Two implementations exist:

| Engine | Type | Best For |
|--------|------|----------|
| **AppleTranscriptionEngine** | On-device | Development, short clips, offline |
| **WhisperTranscriptionEngine** | Cloud API | Production, accuracy, longer recordings |

Switch at runtime:
```swift
transcriptionService.setEngine(WhisperTranscriptionEngine(apiKey: "..."))
```

The UI includes a picker to toggle between engines before transcribing.

---

## Getting Started

### Requirements
- Xcode 15+
- iOS 17+
- (Optional) OpenAI API key for Whisper

### Setup

1. Clone and open in Xcode
2. Add required permissions in the target's Info tab:
   - `Privacy - Microphone Usage Description`
   - `Privacy - Speech Recognition Usage Description`
3. Build and run

### Using Whisper (Optional)

To use OpenAI's Whisper API for higher-quality transcription:

1. Get an API key from [OpenAI](https://platform.openai.com/api-keys)
2. Add your key in `WhisperTranscriptionEngine.swift`:
   ```swift
   init(apiKey: String = "your-key-here")
   ```
3. Select "Whisper" in the engine picker before transcribing

---

## How It Works

### Recording
1. Tap the + button
2. App requests microphone permission (first time)
3. `AudioRecorderService` configures `AVAudioSession` and starts `AVAudioRecorder`
4. Audio saves as `.m4a` in the Documents directory
5. `VoiceNote` model is created and persisted with SwiftData

### Playback
1. Tap a note to open detail view
2. `AudioPlayerService` loads the audio file
3. Play/pause controls and seek buttons (±10 seconds)
4. Progress bar shows current position

### Transcription
1. Select engine (Apple or Whisper)
2. Tap "Transcribe"
3. App requests speech recognition permission (first time)
4. Engine processes the audio file
5. Result is saved to the `VoiceNote` and displayed
6. Tap "Copy" to copy transcript to clipboard

---

## Documentation

This project includes learning artifacts created during development:

- [**ARCHITECTURE.md**](ARCHITECTURE.md) — Technology decisions and project structure
- [**MVVM-FLOW.md**](MVVM-FLOW.md) — How data flows through the app
- [**BLOG-POST.md**](BLOG-POST.md) — The full learning journey

---

## What This Demonstrates

- Recording audio with AVFoundation
- Playing audio with seek controls
- On-device speech recognition
- Cloud-based transcription (Whisper API)
- SwiftData persistence
- MVVM architecture in SwiftUI
- Protocol-oriented design for extensibility
- Permission handling
- Reactive UI with @Observable
- Async/await patterns

---

## Credits

Built with [Claude](https://claude.ai) as a learning partner.

The code works. More importantly, I understand why it works.
