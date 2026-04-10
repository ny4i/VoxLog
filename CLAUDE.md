# VoxLog - On-Device Voice-Assisted POTA Logger

## Project Overview
Native iOS app that uses WhisperKit for on-device speech-to-text transcription of ham radio audio, extracts callsigns (regex + NATO phonetic decoding), and logs POTA (Parks on the Air) QSOs with ADIF export.

**100% on-device. No internet required after initial model download.**

## Build & Run
1. Generate Xcode project: `xcodegen generate`
2. Open `VoxLog.xcodeproj` in Xcode
3. Select a physical iOS device (simulator lacks real microphone)
4. Build and run (Cmd+R)
5. WhisperKit `base.en` model downloads on first launch (~140MB, cached locally)

## Run Tests
```bash
xcodebuild test -project VoxLog.xcodeproj -scheme VoxLogTests -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Architecture

### CONSTRAINT: All global CLAUDE.md rules apply
- No god classes (500 line yellow, 1000 red, 1500 blocked)
- Single responsibility per class
- Business logic separated from UI views
- Services receive dependencies, don't create them
- Tests must grow with features

### Data Flow
```
Microphone (AVAudioEngine) → AudioCaptureService (16kHz mono, 6s rolling buffers)
→ TranscriptionService (WhisperKit base.en) → CallsignExtractor (regex + NATO)
→ UI (operator confirms) → POTALog → ADIF export
```

### Services (business logic — no UI code)
| File | Responsibility |
|------|---------------|
| `Services/AudioCaptureService.swift` | AVAudioEngine mic capture, buffer management |
| `Services/TranscriptionService.swift` | WhisperKit wrapper, model lifecycle |
| `Services/CallsignExtractor.swift` | Regex + NATO phonetic callsign extraction |
| `Services/POTALog.swift` | QSO storage (JSON), entry management |

### Models (data only — no logic)
| File | Purpose |
|------|---------|
| `Models/QSOEntry.swift` | Single QSO record (Codable) |
| `Models/POTASession.swift` | Session config (callsign, park, freq, mode) |
| `Models/TranscriptionResult.swift` | Transcript segments, callsign candidates |

### Views (UI only — delegate to services)
| File | Purpose |
|------|---------|
| `Views/ContentView.swift` | Tab container, service initialization |
| `Views/SessionSetupView.swift` | Session configuration form |
| `Views/TranscriptionView.swift` | Live transcript + callsign capture |
| `Views/LogListView.swift` | QSO log table |
| `Views/ExportView.swift` | ADIF export + share sheet |

### Utilities
| File | Purpose |
|------|---------|
| `Utilities/ADIFFormatter.swift` | ADIF file generation with POTA fields |
| `Utilities/BandLookup.swift` | Frequency → band mapping |

## Key Conventions
- **SwiftUI** throughout, no UIKit except for share sheet wrapper
- **@Observable** over ObservableObject
- **Swift concurrency** (async/await), no Combine
- **iOS 17+** minimum deployment target
- **SPM** for dependencies (WhisperKit)
- WhisperKit model files are NOT tracked in git (downloaded at runtime)
- FCC database (when added) will be bundled as an asset, built from `uls2sqlite`

## ADIF POTA Fields
Required fields for pota.app upload:
- `STATION_CALLSIGN`, `MY_SIG=POTA`, `MY_SIG_INFO` (your park ref)
- `CALL`, `QSO_DATE`, `TIME_ON`, `FREQ`, `BAND`, `MODE`
- `RST_SENT`, `RST_RCVD`
- `SIG=POTA`, `SIG_INFO` (their park ref, optional)
