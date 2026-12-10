# DEPENDENCIES.md

Status: Phase 0. **Nothing here has been installed or approved.** Rule: no dependency is added without your explicit approval, and every addition gets an entry in `docs/DECISIONS/0000-decision-log.md`.

Tags: **[V]** verified this session, **[R]** recommendation, **[A]** assumption / needs verification.

## 1. Policy

1. Prefer Apple frameworks (SwiftUI, AVFoundation, Speech, Accessibility/ApplicationServices, AppKit, ScriptingBridge/NSAppleScript, EventKit, Network, Security, os, Foundation Models if suitable, system SQLite).
2. Third-party Swift packages only when an Apple API cannot do the job and the saving is large.
3. No Python sidecar, no Node/WebView stack in the default build.
4. No cloud SDKs. Cloud providers are reached through plain `URLSession` HTTPS calls behind the PrivacyGuard.
5. Every model/asset: record licence, size, source URL, checksum, and who approved the download.

## 2. Platform and toolchain

| Item | Status | Notes |
|---|---|---|
| MacBook Air M1, 8 GB, macOS 27 | Stated by you; **[A] not verified** | Run `scripts/verify-environment.sh` and paste output |
| Xcode / Swift version | **[A] not verified** | Do not assume Xcode 27 or a Swift version. Foundation-Models community docs mention Xcode 26.6 or 27 as supported [V, third-party]; a Swift skill page says Swift 6.3 was current as of August 2026 [V, secondary]. Neither confirms your machine |
| Deployment target | [R] macOS 26.0 minimum, decided after toolchain check | Needed for SpeechAnalyzer and Foundation Models (both introduced in the 26 generation) |
| Swift language mode | [R] Swift 6 language mode with strict concurrency | Verify it builds on the installed toolchain |

## 3. Apple frameworks (no extra install)

| Need | Framework | Phase | Evidence |
|---|---|---|---|
| UI | SwiftUI (+ AppKit bridging, Canvas/Metal for HUD) | 1, 9 | [R] |
| App control, windows, menus | `ApplicationServices` AX API (`AXUIElement`), `NSWorkspace`, `NSRunningApplication` | 5 | MacWork and quick-menu both use AX [V] |
| Scripting | `NSAppleScript` / ScriptingBridge | 5, 8 | [R] |
| Input events | `CGEvent` | 5 | [R] (fallback only) |
| Calendar / Reminders | EventKit | 8 | [R] |
| Mail / Messages / Safari | AppleScript scripting dictionaries (primary), AX (secondary) | 8 | [A] needs per-app verification |
| Speech to text | `SpeechAnalyzer` / `SpeechTranscriber` (on-device, long-form capable) | 6 | [V] WWDC25 session 277; Apple states a new model, on-device |
| Text to speech | `AVSpeechSynthesizer` | 6 | [R] First TTS because it costs no extra model RAM |
| Audio | `AVAudioEngine`, voice-processing I/O for echo cancellation | 6 | [A] effectiveness on M1 Air mics must be measured |
| On-device LLM (optional) | `FoundationModels` | 4 evaluate | [V] on-device ~3B model (WWDC25 286); WWDC26 session 241 describes a rebuilt on-device model, vision input, a Private Cloud Compute server model and a model-abstraction layer. **[A]** availability and quality on an 8 GB M1 under macOS 27 unverified. Private Cloud Compute is a server path: treat as "cloud" for PrivacyGuard purposes |
| Persistence | system `SQLite3` C library | 7 | [R]; FTS5 availability to be checked by `verify-environment.sh` (CLI check only; the linked library must be checked in code) |
| Secrets | Keychain Services | 4 | [R] |
| Logging | `os.Logger` | 1 | [R] |

## 4. Local model runtimes

| Runtime | Role | Verified facts | Risks | Decision |
|---|---|---|---|---|
| **Ollama** (already installed) | Primary local runtime, called over `http://127.0.0.1:11434` | Library tags exist for `qwen3.5:0.8b/2b/4b/9b/27b` (tools, thinking, vision flags) [V]; `gemma4:e2b/e4b/12b/26b/31b` [V] | Separate daemon uses RAM; Ollama's own MLX engine reports conflict: a preview (0.19, March 2026) reportedly needed 32 GB+ [V secondary, dev.to]; a later article says MLX became default on Apple Silicon in v0.30 (May 2026) [V secondary]. **[A]** what happens on 8 GB: measure with `ollama ps` | **Adopt for Phase 2** |
| **MLX Swift** (`mlx-swift-lm`) | Native, in-process alternative | Apache-2.0 Swift library; an OpenAI-compatible server wrapper exists (`defilantech/mlx-server`, macOS 14+, Apple Silicon, tool-call format `xml_function` for Qwen3.5-style models) [V]; MLX 4-bit builds exist for Gemma 4 E2B (`mlx-community/gemma-4-e2b-it-4bit`, 3.6 GB) and MiniCPM5-2B (MLX/4bit) [V] | SwiftPM dependency, model download, own memory management, tool-call parsing is our job | **Evaluate in Phase 2 benchmark; adopt only if it wins on memory or speed** |
| llama.cpp / LM Studio | Alternative GGUF runtime | GGUF builds exist for MiniCPM5-2B, Gemma 4 E2B [V] | Another runtime to support | Not planned |
| Apple Foundation Models | Optional provider | See section 3 | Eligibility, size limits, behaviour on 8 GB unverified | Evaluate in Phase 4 |

### 4.1 Candidate models

Sizes are file sizes at default quantisation; runtime RAM is higher (KV cache, runtime overhead). **None of these were run on your Mac.**

| Model | Runtime identifier (verified to exist) | Size | Licence | Notes |
|---|---|---|---|---|
| Qwen3.5 2B | Ollama `qwen3.5:2b` | ~2.7 GB [V third-party table] | Apache-2.0 [A for 2B; V for 4B card] | You have it. "Thinking" can be toggled; default off in LM Studio's listing [V] |
| Qwen3.5 4B | Ollama `qwen3.5:4b` | ~3.4 GB [V third-party] | Apache-2.0 [V on a model card] | You have it. Tight on 8 GB with other components |
| Llama 3.2 | already installed; **exact tag unknown** | 1B / 3B unknown | Llama 3.2 Community Licence [A] | Ask you which tag (`ollama list`) |
| Gemma 4 E2B | Ollama `gemma4:e2b`: **7.2 GB, Q4_K_M, 5.12B params including embeddings** [V Ollama page] | 7.2 GB on Ollama; 3.1 GB (Q4_K_M GGUF, unsloth), 3.3 GB (Google QAT Q4_0 GGUF), 3.6 GB (MLX 4-bit) [V third-party listing]; Google quotes ~2.9 GB for Q4_0 weights and a "mobile" build far smaller [V] | Apache-2.0 [V] | **Important finding: the default Ollama tag is about 7.2 GB, which will not fit comfortably in 8 GB.** Do not `ollama pull gemma4:e2b` without checking tags. A QAT tag may exist in newer Ollama [A, secondary source]. Needs approval before any download |
| MiniCPM5-2B | HF `openbmb/MiniCPM5-2B`; GGUF and MLX 4-bit builds listed by the vendor [V]; **no official Ollama library entry seen**, only community `hf.co/...` GGUF routes [V] | 2.52B params, 131k context [V]; file size not verified | Apache-2.0 [V] | Vendor benchmark claims it tops its 2B class and beats the larger models in its comparison set (average 53.9; best other model listed 51.1) [V, vendor-reported, unreproduced] |

## 5. Voice assets (Phase 6, not before)

| Component | Candidate | Licence | Footprint | Decision |
|---|---|---|---|---|
| Wake word | openWakeWord `hey_jarvis` (ONNX) | Models CC BY-NC-SA 4.0 [V] | Needs ONNX Runtime (Swift package exists) [V in S1] | Evaluate. Personal-use only. Custom "JARVIS"-only model must be trained and has the same data-licence issue [A] |
| Wake word | Apple speech stack, keyword gating on a small always-on recogniser | Apple terms | Zero extra model | Evaluate against battery and CPU |
| VAD | Silero VAD v6.x | MIT [A] | Tiny ONNX | Evaluate with wake-word choice |
| STT | Apple SpeechAnalyzer | Apple | System model | **Default** |
| STT alt | WhisperKit, Parakeet | MIT [A] / CC-BY-4.0 [V third-party] | 0.6B+ params | Only if Apple STT fails |
| TTS | `AVSpeechSynthesizer` (British voice) | Apple | System | **Default** |
| TTS alt | Kokoro (Apache-2.0 [V third-party]) | | ~310 MB model per one README [V] | Phase 6 stretch |

## 6. Third-party Swift packages: currently approved

**None.** Candidates (each requires approval): `onnxruntime-swift-package-manager` (only if openWakeWord is chosen), `mlx-swift-lm` (only if it wins the benchmark), `argmax-oss-swift`/WhisperKit (only if Apple STT fails). `sqlite-vec` and a vector DB are **not** planned.

## 7. Developer tooling

| Tool | Purpose | Notes |
|---|---|---|
| Xcode + Swift | build/test | Verify installed |
| OpenCode (desktop, beta) | coding agent | Reads `AGENTS.md` in the project root [V, opencode docs]. `brew install --cask opencode-desktop` or download from opencode.ai/download [V, third-party repo README] |
| `swift-format` / SwiftLint | formatting | Optional, ask first |
| git | version control | Yours; new repo only |

## 8. Free cloud model allowances (Phase 4 only; disabled initially)

None are unlimited. Limits change; the **provider console is the source of truth** and the app must read limits from responses, not hard-code them.

| Provider | What was verified | Caveats |
|---|---|---|
| Google Gemini API (AI Studio) | A Free usage tier exists; limits are per project (not per key), depend on model and tier, and RPD resets at midnight Pacific [V, official docs]. Exact per-model numbers are only shown inside AI Studio, so none are quoted here | Third-party lists say free-tier prompts may be used by Google to improve products outside the UK/CH/EEA/EU [V secondary]. Treat free-tier data as non-private |
| OpenRouter `:free` models | Free models exist; roughly 50 requests/day without credit and about 1,000/day after buying credit [V secondary, several lists agree] | Rotating model set; ToS restrictions reported; **not verified from the official docs this session** |
| Groq | A free tier with request and token caps; some signup flows require phone verification [V secondary] | Token-per-minute and per-day caps bite before request caps [V secondary] |
| Apple Private Cloud Compute (via Foundation Models, macOS 27) | Exists per WWDC26 session 241 [V] | Pricing, quotas and eligibility for third-party apps unverified [A] |

Rules enforced in code later: cloud off by default; user enables per provider; per-request disclosure for anything classified sensitive; hard local daily caps below provider caps; show provider + model name on every cloud answer; automatic fallback to local.

## 9. Memory budget estimate (design target, not measured)

[A] macOS plus normal apps leave roughly 3-4 GB free on an 8 GB machine. Target budget when JARVIS is active: app < 300 MB resident, one local model resident (2B-class ~2-3 GB), STT/TTS system services, wake word < 100 MB. Therefore **only one chat model resident at a time**, a short `keep_alive`, and the 4B model only on demand. All numbers must be replaced by measurements in Phase 2.
