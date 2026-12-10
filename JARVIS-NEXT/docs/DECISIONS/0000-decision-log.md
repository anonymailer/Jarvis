# Decision log

Format: ID, status (Proposed / Accepted / Open), decision, reason, what would change it. "Accepted" here means accepted **for preparation**; you confirm by approving the first implementation session.

| ID | Status | Decision | Reason | Revisit when |
|---|---|---|---|---|
| D-001 | Proposed | Native SwiftUI interface. No WKWebView, React or Three.js in the default build | M1 8 GB budget; avoids JIT entitlement and a JS toolchain [REPOSITORY_AUDIT s3]; you asked for native-first | A SwiftUI/Canvas HUD cannot reach acceptable visuals at ≤ the CPU budget (Phase 9) |
| D-002 | Proposed | One Xcode app target plus local Swift package(s) holding Core, AI, Safety, Memory logic so it is unit-testable without the UI. Folder layout follows your structure | KofTwentyTwo notes `swift test` cannot build its App target under Xcode 26 [V], so pure-logic packages matter | Toolchain check shows a simpler layout works |
| D-003 | Proposed | `AIProvider` protocol; Ollama (localhost HTTP) is the first provider | Already installed; provider independence required | Benchmarks show MLX Swift in-process is clearly better |
| D-004 | Open | Default local model. Provisional: Qwen3.5 2B (installed, smallest of your installed tool-capable models) | Memory budget | MODEL_BENCHMARKS results |
| D-005 | Open | Escalation local model, loaded on demand. Provisional: Qwen3.5 4B | Quality vs RAM | Same |
| D-006 | Open | MLX Swift as second provider: evaluate only | Extra dependency; Ollama's own MLX path status on 8 GB unclear | Phase 2 benchmark |
| D-007 | Open | Apple Foundation Models as optional provider | Zero download, but eligibility/quality on 8 GB unverified; Private Cloud Compute is a cloud path | Phase 4 evaluation |
| D-008 | Proposed | Computer control priority: AX → NSWorkspace/APIs → AppleScript → synthetic input → screen observation | Matches your priority list; MacWork and quick-menu validate AX [V] | Phase 5 findings |
| D-009 | Proposed | Memory in system SQLite; items are `proposed` until you approve; no auto-promotion of one-time commands; no vector DB | Your requirements; KofTwentyTwo's auto-extractor deliberately not adopted | Benchmarks show keyword search is insufficient |
| D-010 | Proposed | Cloud disabled by default; per-provider opt-in; PrivacyGuard gates every request; free tiers treated as non-private | Your requirements; free-tier data-use caveats [V secondary] | n/a |
| D-011 | Proposed | Voice defaults: SpeechAnalyzer (STT) and AVSpeechSynthesizer (TTS, British voice). Wake word and VAD open | No extra model RAM; openWakeWord models are non-commercial CC BY-NC-SA [V] | Phase 6 spikes |
| D-012 | Proposed | Three outcome states: Verified / Unverified / Failed. Success wording only for Verified | "Never report success because a tool was called" | n/a |
| D-013 | Proposed | Risk tiers T0-T3 (SECURITY.md s2); classification by action, not text | Prompt-injection defence [V pattern in MacWork] | n/a |
| D-014 | Proposed | No third-party package or model download without your explicit approval; each recorded in DEPENDENCIES.md | Your rule | n/a |
| D-015 | Proposed | Tools are in-process Swift modules first; MCP is deferred | Extra helper processes cost RAM; revisit for third-party tool ecosystem | Phase 8+ |
| D-016 | Proposed | Hardened Runtime, no JIT entitlement; stable local signing identity for AX grants | AX grants are bound to code signature [V S3/S5] | Phase 1 signing test |
| D-017 | Proposed | Documentation lives in `docs/`; decisions logged here | OpenCode reads AGENTS.md and referenced docs [V] | n/a |
