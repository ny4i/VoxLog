# Contributing to VoxLog

## Development Setup

1. **Xcode 16+** required
2. **Physical iOS device** recommended (simulator lacks real microphone input)
3. Clone the repo and generate the Xcode project:

```bash
git clone git@github.com:ny4i/VoxLog.git
cd VoxLog
brew install xcodegen  # if needed
xcodegen generate
open VoxLog.xcodeproj
```

4. First build will fetch WhisperKit via SPM (takes a few minutes)
5. First launch on device will download the `base.en` model (~140MB)

## Code Style

- **Swift 6**, SwiftUI, structured concurrency (async/await)
- `@Observable` over `ObservableObject`
- No Combine unless unavoidable
- No force unwraps (`!`) — use `guard` or optional chaining
- Services contain business logic; views only display and delegate
- Keep files under 500 lines. If approaching that, extract responsibilities.

## Architecture

See [CLAUDE.md](CLAUDE.md) for the full architecture guide. Key principle:

- **Views** display data and capture input — they don't process it
- **Services** contain logic — they don't touch UI
- **Models** hold data — they don't contain behavior beyond Codable conformance

## Pull Requests

- Branch from `main`
- Describe what you changed and how you tested it
- Include test coverage for new logic (especially CallsignExtractor patterns)
- One focused change per PR

## Areas That Need Help

- NATO phonetic decoding improvements (common Whisper misrecognitions)
- Non-US callsign pattern support
- FCC database integration
- UI/UX feedback from actual POTA operators
- WhisperKit performance tuning for ham radio audio characteristics
