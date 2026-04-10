# Origin: On-Device Voice Transcription for Callsign Extraction

> This document captures the original feature proposal and discussion from [ny4i/TR4QT#90](https://github.com/ny4i/TR4QT/issues/90) that inspired VoxLog. The original issue proposed this as a TR4QT feature; VoxLog implements the concept as a standalone iOS app for POTA logging.

---

## Overview

During a phone (SSB) contest, the operator hears a callsign in the audio but must manually type it into the entry window. This feature proposes a real-time pipeline that:

1. Captures audio from the radio's receiver (line-in / soundcard)
2. Transcribes it locally using **whisper.cpp** (fully on-device, no cloud)
3. Post-processes the transcript to extract candidate ham radio callsigns
4. Stages them in a UI panel for the operator to confirm with a click or hotkey

All inference runs locally — no internet connection required, making it suitable for remote contest sites and POTA activations.

---

## Motivation

The LLM/speech-to-text landscape has matured to the point where models like OpenAI Whisper, compiled natively via [whisper.cpp](https://github.com/ggerganov/whisper.cpp), run faster than real-time on a modern laptop (and on iPhone Neural Engine). The `tiny.en` model is ~150 MB. This makes fully on-device voice capture viable as a contest assist tool — reducing typing errors and letting the operator stay focused on the radio.

---

## Architecture

### Pipeline

```
Radio audio (line-in / microphone)
    │
    ▼
Audio Capture (16 kHz mono float32)
    │
    ▼
Whisper Transcription (on-device, base.en model)
    │
    ▼
CallsignExtractor (regex + NATO phonetic alphabet decoder)
    │
    ▼
Candidate callsigns + confidence
    │
    ▼
Operator confirms → QSO logged
```

### Design Principles

- **Standalone app**: VoxLog runs as a dedicated iOS app (evolved from the original TR4QT companion process concept)
- **Fully on-device**: No cloud APIs, no internet required after initial model download
- The operator always has final confirmation — no callsign is auto-logged

---

## The Hard Problem: Ham Radio Audio

Standard speech models struggle with contest audio because:

- **SSB audio is narrow-band and noisy** — Whisper was trained on wideband speech
- **NATO phonetics are used deliberately** — "November Yankee Four India" must map to `NY4I`
- **Partial callsigns** are common mid-QSO
- **CW (Morse code)** is not speech — out of scope

### Two-Stage Post-Processing

1. **Whisper** transcribes audio as heard: *"november yankee four india"*
2. **PhoneticDecoder** maps NATO alphabet words to letters, then **CallsignRegex** validates the result

---

## Community Discussion (from TR4QT#90)

### m13v — Whisper Integration Experience

> Shipped something similar for a voice-controlled macOS agent. Notes:
>
> - The 3-second rolling buffer with 1-second stride works for conversational speech, but for ham radio with narrow-band SSB audio, you want a **longer window (5-6 seconds) with more overlap**. Whisper's attention mechanism struggles with very short utterances in noisy environments, and contest exchanges often have the full callsign in a single transmission that spans 3-4 seconds.
>
> - For the PhoneticDecoder, build a small lookup table that maps **common Whisper misrecognitions** in the ham context. Whisper hears "alpha" fine but consistently misrecognizes "foxtrot" as "fox trot" (two words) and "november" sometimes comes through as "remember" in noisy audio. A post-processing step that fuzzy-matches against the NATO alphabet within a small edit distance catches most of these.
>
> - On model selection, **tiny.en is fast but base.en is worth the extra 200ms** for callsign accuracy. The difference is stark with QRM (interference). For CoreML acceleration on Apple Silicon, pre-converting the model to CoreML format at build time rather than runtime avoids a 10-15 second cold start on first transcription.
>
> - The **operator confirmation UI is the right call**. Auto-logging would be a nightmare.

Reference implementation: [m13v/fazm TranscriptionService.swift](https://github.com/m13v/fazm/blob/main/Desktop/Sources/TranscriptionService.swift)

### ny4i — POTA Use Case

> Initial use case is as a POTA logger. Leave the iPhone listening and have it fill the calls with confirmation. Already have FCC database download code for offline callsign validation.

### m13v — FCC Database + Socket Service

> Having the FCC database locally makes callsign lookups instant without needing network during a session. Could expose the transcription engine as a simple local service over a socket so other ham radio tools can tap into it.

---

## References

- [whisper.cpp GitHub](https://github.com/ggerganov/whisper.cpp) — MIT licensed
- [WhisperKit GitHub](https://github.com/argmaxinc/WhisperKit) — Swift/CoreML implementation (used by VoxLog)
- [m13v/fazm](https://github.com/m13v/fazm) — Reference transcription implementation
- [NATO Phonetic Alphabet](https://en.wikipedia.org/wiki/NATO_phonetic_alphabet)
- [Qt Multimedia / QAudioSource](https://doc.qt.io/qt-6/qaudiosource.html) — original TR4QT proposal used Qt

---

## Out of Scope

- CW (Morse code) decoding — separate feature
- Cloud-based transcription (by design — must be fully local)
- Auto-logging without operator confirmation
