# VoxLog

On-device voice-assisted POTA (Parks on the Air) logger for iOS.

VoxLog uses [WhisperKit](https://github.com/argmaxinc/WhisperKit) to transcribe ham radio audio directly on your iPhone — no internet connection required. It extracts callsigns from the transcription using regex pattern matching and NATO phonetic alphabet decoding, then auto-populates a logging form for quick QSO entry.

## Status

**Proof of concept** — not production ready. Active development with collaborators.

## How It Works

```
iPhone mic (next to radio speaker)
    → Audio capture (16kHz mono, 6-second rolling buffers)
    → WhisperKit transcription (base.en model, on-device)
    → Callsign extraction (regex + NATO phonetic decoding)
    → Operator confirms callsign
    → QSO logged with UTC timestamp
    → Export as ADIF for upload to pota.app
```

## Requirements

- iOS 17.0+
- iPhone with microphone (simulator won't work for real audio)
- ~140MB free space for WhisperKit model (downloaded on first launch)
- Xcode 16+ for building

## Building

```bash
# Install xcodegen if you don't have it
brew install xcodegen

# Generate the Xcode project
cd VoxLog
xcodegen generate

# Open in Xcode
open VoxLog.xcodeproj
```

Select a physical iOS device and build (Cmd+R). The WhisperKit `base.en` model will download on first launch.

## Usage

1. **Session Setup** — Enter your callsign, park reference (e.g., K-1234), frequency, and mode
2. **Capture** — Tap Start to begin listening. Place your phone near the radio speaker.
3. **Log** — Extracted callsigns appear as tappable chips. Tap one or type manually, then tap "Log QSO"
4. **Export** — Generate an ADIF file and share it (AirDrop, email, Files, etc.)

## POTA ADIF Format

VoxLog exports ADIF files with all fields required by [pota.app](https://pota.app):

- `STATION_CALLSIGN`, `MY_SIG=POTA`, `MY_SIG_INFO` (your park)
- `CALL`, `QSO_DATE`, `TIME_ON`, `FREQ`, `BAND`, `MODE`
- `RST_SENT`, `RST_RCVD`
- `SIG=POTA`, `SIG_INFO` (their park, if park-to-park)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup instructions and development guidelines.

## Roadmap

- [x] Audio capture pipeline
- [x] WhisperKit transcription
- [x] Callsign extraction (regex)
- [x] NATO phonetic alphabet decoding
- [x] POTA logging UI
- [x] ADIF export
- [ ] FCC callsign database for validation
- [ ] Fuzzy callsign matching
- [ ] POTA API integration (park lookup, spot submission)
- [ ] Custom Whisper vocabulary for ham radio

## License

MIT — see [LICENSE](LICENSE).

## Credits

- [WhisperKit](https://github.com/argmaxinc/WhisperKit) by Argmax — on-device speech recognition
- [m13v/fazm](https://github.com/m13v/fazm) — reference transcription implementation
- Inspired by [ny4i/TR4QT#90](https://github.com/ny4i/TR4QT/issues/90)
