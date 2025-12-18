# Voice Notes MVP - Architecture Plan

**Target**: iOS 17+ | **Dependencies**: None (all native iOS)

---

## Technology Stack

| Component | Framework | Key Classes | Purpose |
|-----------|-----------|-------------|---------|
| UI | SwiftUI | View, @State, @Observable | Modern declarative UI |
| Audio Recording | AVFoundation | AVAudioRecorder, AVAudioSession | Record voice to file |
| Audio Playback | AVFoundation | AVAudioPlayer | Play back recordings |
| Transcription | Speech | SFSpeechRecognizer, SFSpeechURLRecognitionRequest | Convert audio to text |
| Persistence | SwiftData | @Model, ModelContainer | Store note metadata |
| File Storage | Foundation | FileManager | Store audio files |

---

## Required Permissions

Add to `Info.plist`:
```xml
NSMicrophoneUsageDescription - "Record voice notes"
NSSpeechRecognitionUsageDescription - "Transcribe your notes"
```

---

## Project Structure

```
voice-notes/
├── voice_notesApp.swift          # App entry point
├── Models/
│   └── VoiceNote.swift           # SwiftData model
├── Services/
│   ├── AudioRecorderService.swift    # Recording logic
│   ├── AudioPlayerService.swift      # Playback logic
│   └── TranscriptionService.swift    # Speech-to-text
├── ViewModels/
│   └── VoiceNotesViewModel.swift     # Main view model
├── Views/
│   ├── ContentView.swift             # Main list view
│   ├── RecordingView.swift           # Recording UI
│   └── NoteDetailView.swift          # View/edit single note
└── Utils/
    └── PermissionManager.swift       # Handle permissions
```

---

## Data Model

```swift
@Model
class VoiceNote {
    var id: UUID
    var title: String
    var dateCreated: Date
    var audioFileName: String      // Stored in Documents/
    var transcription: String?
    var duration: TimeInterval
    var isTranscribing: Bool
}
```

**Audio files**: Stored as `.m4a` in app's Documents directory
**Metadata**: Stored via SwiftData

---

## Core Services

### 1. AudioRecorderService
- Configure AVAudioSession for recording
- Start/stop recording with AVAudioRecorder
- Save audio as M4A format (good compression)
- Return recording duration

### 2. AudioPlayerService
- Load and play audio files
- Pause/resume playback
- Track playback progress
- Provide duration info

### 3. TranscriptionService
- Request speech recognition permission
- Transcribe saved audio file using SFSpeechURLRecognitionRequest
- Return transcription text
- Handle errors gracefully

---

## User Flow

```
┌─────────────────────────────────────────────────────────┐
│                    APP LAUNCH                           │
└─────────────────────┬───────────────────────────────────┘
                      ▼
┌─────────────────────────────────────────────────────────┐
│         Check/Request Permissions (mic, speech)         │
└─────────────────────┬───────────────────────────────────┘
                      ▼
┌─────────────────────────────────────────────────────────┐
│              MAIN LIST VIEW (ContentView)               │
│  • List of saved voice notes                            │
│  • Tap note → NoteDetailView                            │
│  • Record button → RecordingView                        │
└─────────────────────┬───────────────────────────────────┘
                      │
        ┌─────────────┴─────────────┐
        ▼                           ▼
┌───────────────────┐    ┌─────────────────────────────┐
│   RecordingView   │    │      NoteDetailView         │
│ • Start/Stop rec  │    │ • Play/Pause audio          │
│ • See duration    │    │ • View transcription        │
│ • Save note       │    │ • Trigger transcription     │
└───────────────────┘    │ • Edit title                │
                         │ • Delete note               │
                         └─────────────────────────────┘
```

---

## Implementation Steps

### Step 1: Set Up SwiftData Model
- Create `VoiceNote.swift` with @Model
- Configure model container in app entry point

### Step 2: Build Permission Manager
- Check microphone permission status
- Check speech recognition permission status
- Request permissions with proper error handling

### Step 3: Implement AudioRecorderService
- Configure audio session
- Create recorder with M4A settings
- Start/stop recording methods
- Generate unique filenames

### Step 4: Implement AudioPlayerService
- Load audio from file URL
- Play/pause controls
- Track current time and duration
- Publish state for SwiftUI binding

### Step 5: Implement TranscriptionService
- Create SFSpeechRecognizer instance
- Transcribe audio file URL
- Handle partial and final results
- Error handling for unavailable/denied

### Step 6: Create VoiceNotesViewModel
- Combine all services
- Manage recording state
- Manage playback state
- Handle transcription requests
- CRUD operations for notes

### Step 7: Build UI Views
- **ContentView**: List of notes with record button
- **RecordingView**: Recording interface with timer
- **NoteDetailView**: Playback, transcription display, edit

### Step 8: Polish & Error Handling
- Handle permission denied states
- Loading states during transcription
- Empty states
- Delete confirmation

---

## Key Files to Create/Modify

| File | Action | Purpose |
|------|--------|---------|
| `Info.plist` | Create | Add permission descriptions |
| `Models/VoiceNote.swift` | Create | SwiftData model |
| `Services/AudioRecorderService.swift` | Create | Recording logic |
| `Services/AudioPlayerService.swift` | Create | Playback logic |
| `Services/TranscriptionService.swift` | Create | Speech-to-text |
| `Utils/PermissionManager.swift` | Create | Permission handling |
| `ViewModels/VoiceNotesViewModel.swift` | Create | Main view model |
| `Views/ContentView.swift` | Modify | Main list view |
| `Views/RecordingView.swift` | Create | Recording UI |
| `Views/NoteDetailView.swift` | Create | Detail/playback view |
| `voice_notesApp.swift` | Modify | Add SwiftData container |

---

## Notes

- **No external packages needed** - all frameworks are native iOS
- **Test on real device** - Speech recognition is limited in simulator
- **Audio format**: M4A (AAC) provides good quality with small file size
- **SwiftData** simplifies persistence compared to Core Data
- Post-recording transcription is more reliable than real-time
