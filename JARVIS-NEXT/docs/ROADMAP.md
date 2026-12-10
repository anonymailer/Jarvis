# ROADMAP.md

Status: plan only. Complexity scale: S (days), M (about 1-2 weeks), L (several weeks), XL (a month or more). These are rough single-developer-with-coding-agent estimates, **[A]** not validated.

Global rules for every phase: update DEPENDENCIES.md and the decision log; ask before any dependency or model download; only claim "built/tested" after the command ran and passed; the existing JARVIS app is never touched; components appear in the phase that needs them (no empty placeholder files).

Phase order is as you specified. One recommendation: **start Phase 6's wake-word and echo spikes early (as research, not code in the app)** because they carry the highest uncertainty.

---

## Phase 0: Preparation and repository audit
| | |
|---|---|
| Features | This documentation package; real source audit of the four repos; toolchain verification; resolve `swift-wright`; decide open items |
| Files/modules | `docs/*`, `scripts/verify-environment.sh`. No app code |
| Dependencies | git (to clone reference repos outside the project) |
| Risks | READMEs misleading; `swift-wright` unresolved; one repo only partly inspected so far |
| Implementation order | (1) run `verify-environment.sh`; (2) clone reference repos to a research folder; (3) read the files listed in REPOSITORY_AUDIT s7; (4) update audit, dependencies, decision log; (5) approve moving to Phase 1 |
| Tests | Documentation consistency check (module names, phase numbers, decision IDs agree across files) |
| Acceptance | Every [A] in REPOSITORY_AUDIT s2-s6 replaced or explicitly accepted; toolchain versions recorded; licence table complete for any asset to be used; you sign off |
| Complexity | S |

## Phase 1: Native SwiftUI application foundation
| | |
|---|---|
| Features | Xcode project, app shell, window and menu-bar presence decision, Chat and Settings screens (stub chat echo), `AssistantState` enum with all 11 states and a debug state switcher, logging, config, Activity Logger v0 (SQLite append-only), module/lint scripts |
| Files/modules | `App/`, `Core/Orchestration` (state only), `Interface/Chat`, `Interface/Settings`, `Infrastructure/` (Logging, Config, Paths, ActivityLogger v0), `Tests/Unit`, `scripts/check-*.sh` |
| Dependencies | None third-party. Apple: SwiftUI, os, SQLite3 |
| Risks | Signing identity and entitlements choice (sandbox vs not); Swift 6 strict concurrency friction; target OS choice |
| Implementation order | (1) toolchain check and deployment target decision; (2) project + local package skeleton; (3) state model; (4) shell UI; (5) logging + config; (6) activity logger v0; (7) layering lint; (8) CI-like local script |
| Tests | Unit tests for state transitions and logger; build via `xcodebuild`; layering lint passes |
| Acceptance | App launches; all 11 states reachable from a debug control; idle memory measured and recorded; build + tests pass with commands shown; no network calls |
| Complexity | M |

## Phase 2: Local AI provider and conversations
| | |
|---|---|
| Features | `AIProvider` protocol; `OllamaProvider` (streaming chat, model list, health, `keep_alive`, `num_ctx`, thinking flag); `LocalAIManager` (one resident model, unload on idle); conversation storage; British persona prompt v1; **model benchmark harness and first results** |
| Files/modules | `AI/Providers/Ollama`, `AI/Routing` (ModelRegistry, LocalAIManager), `Memory/` (conversation tables only), `Interface/Chat`, `Tests/Hardware` fixtures |
| Dependencies | None third-party (URLSession). Possible approval request: download of Gemma 4 E2B / MiniCPM5-2B for the benchmark |
| Risks | 8 GB pressure; Ollama behaviour with MLX engine on 8 GB; Gemma 4 E2B default tag too large (7.2 GB); tokens/probabilities not exposed |
| Implementation order | (1) provider protocol; (2) Ollama provider against a stub; (3) real Ollama streaming; (4) conversation persistence; (5) memory-pressure aware unload; (6) benchmark harness; (7) run benchmarks and fill MODEL_BENCHMARKS.md; (8) set D-004/D-005/D-006 |
| Tests | Stub-server unit tests; opt-in hardware tests with real Ollama; benchmark runs with recorded settings |
| Acceptance | You can chat locally with streaming; resident memory meets the budget or the failure is documented; benchmark tables 6.1/6.2 filled with real numbers; default model chosen from data |
| Complexity | M-L |

## Phase 3: AI orchestration and tool calling
| | |
|---|---|
| Features | `CapabilityRegistry` with schemas, tiers and verification recipes; `TaskClassifier`; `TaskPlanner` producing typed plans; `ToolRouter`; `ResponseValidator` (schema, tool, args, one repair retry); `Executor`; `ActionVerifier` framework; `OutcomeReporter`; `ClarificationManager`; `PermissionManager` (tiers); first **safe demo tools** (current time, list running apps, read-only) |
| Files/modules | `Core/CapabilityRegistry`, `Core/Planning`, `Core/Tools`, `Core/Verification`, `Core/Safety`, `Core/Orchestration`, `AI/Routing` (TaskClassifier, ResponseValidator, ModelOrchestrator v1) |
| Dependencies | None |
| Risks | 2B models mis-planning; prompt size growth; verification recipes for every tool; scope creep |
| Implementation order | (1) tool protocol and registry; (2) validator; (3) planner with schema-constrained output; (4) router and executor; (5) verifier with 2-3 recipes; (6) reporter wording rules; (7) clarification and confirmation flow in Chat; (8) must-not tests |
| Tests | Unit: validator, risk classifier, verifier recipes with fakes; eval set for tool choice (60 prompts) per model; injection tests |
| Acceptance | ≥ 90% correct tool choice on the eval set for the default model (or documented fallback); zero hallucinated tools after validation; no success message without Verified; confirmation required for any T2 demo tool |
| Complexity | L |

## Phase 4: Hybrid local/cloud intelligence
| | |
|---|---|
| Features | `CloudAIManager`, one free provider first (candidate Google AI Studio free tier), Keychain key storage, `PrivacyGuard`, `UsageMonitor` with local caps, provider/model labelling in UI, per-request disclosure, local fallback; optional evaluation of Apple Foundation Models as a provider |
| Files/modules | `AI/Routing` (CloudAIManager, PrivacyGuard, UsageMonitor), `AI/Providers/<Cloud>`, `Interface/Settings` (cloud section) |
| Dependencies | None (URLSession). Needs your approval and a free-tier key from you |
| Risks | Free-tier data-use terms; limits change; accidentally using a billing-enabled key; redaction misses (MacWork documents its own blind spots) |
| Implementation order | (1) UsageMonitor and caps; (2) PrivacyGuard classify + redact + block; (3) provider adapter; (4) orchestrator escalation policy; (5) UI disclosure and toggles; (6) fallback tests; (7) Foundation Models evaluation memo |
| Tests | Fake cloud server; privacy test corpus (synthetic personal data); failure-injection (timeout, 429, offline) |
| Acceptance | Cloud off at first launch; nothing is sent without opt-in; a test request with fake sensitive data is blocked/redacted as designed; 429 and offline fall back to local; usage counters match logs |
| Complexity | M-L |

## Phase 5: macOS computer control
| | |
|---|---|
| Features | AX engine (element search, press, set value, menu traversal, observers); NSWorkspace tools (open/close/list apps, frontmost); input fallback (keys, scroll, click); file tools in approved folders (with Trash, not delete); selected system settings; verification recipes for each; permission onboarding screen; Mac Controls screen; full Activity Log screen |
| Files/modules | `ComputerControl/Accessibility`, `ComputerControl/Input`, `ComputerControl/AppleScript` (named scripts only), `Core/Safety` extensions, `Interface/` (Mac Controls, Activity Log) |
| Dependencies | None (Apple frameworks) |
| Risks | AX permission tied to signature; apps with poor AX trees (browsers); focus races; destructive actions; large-tree performance |
| Implementation order | (1) permission checks and onboarding; (2) app lifecycle tools; (3) AX read-only tools; (4) AX actions with verification; (5) menus; (6) files (approved folders); (7) AppleScript named scripts; (8) input fallback; (9) screen observation only if needed |
| Tests | Unit with fake AX trees; Hardware tests on a throwaway test app and TextEdit; must-not suite (injected instructions in a document) |
| Acceptance | "Open TextEdit, type X, and tell me what it says" works and is **Verified by read-back**; failure cases report Failed with a reason; every T2 action asked; AX walk of a typical app completes under a documented time budget |
| Complexity | XL |

## Phase 6: Advanced voice interaction
| | |
|---|---|
| Features | Audio engine with echo control; VAD; wake word ("JARVIS" and "Hey JARVIS" compared); SpeechAnalyzer STT with live partials; AVSpeech British TTS with sentence streaming; barge-in state machine; push-to-talk fallback; mute control and indicator |
| Files/modules | `Voice/` (Audio, VAD, WakeWord, STT, TTS, BargeIn), `Interface/` (state wiring) |
| Dependencies | Possibly ONNX Runtime for openWakeWord (needs approval); wake-word model file (licence CC BY-NC-SA); possible speech asset downloads |
| Risks | Echo/self-trigger; "JARVIS" alone false accepts; always-on CPU/battery; AEC with AVSpeech; STT assets and language availability; non-commercial wake-word licence |
| Implementation order | (1) **spikes** (can run in Phase 2-3 as separate research): echo test, wake-word false-accept/-reject measurement; (2) STT push-to-talk; (3) TTS streaming; (4) VAD; (5) wake word; (6) barge-in; (7) tune thresholds; (8) soak test |
| Tests | Recorded audio fixtures for wake word/VAD; latency instrumentation; hardware tests with speakers on and off |
| Acceptance | While speaking, saying "JARVIS" stops speech within the measured target (proposal ≤ 300 ms to silence), says "Yes, Sir?", takes a command, verifies, answers; false accepts ≤ 1 per hour in normal room noise (proposal); idle CPU for listening documented |
| Complexity | XL |

## Phase 7: Persistent local memory
| | |
|---|---|
| Features | Memory schema, proposal → approval workflow, Memory screen (review/edit/delete), provenance, retrieval (keyword/FTS5), workflows, corrections, experience history feeding orchestrator, export/delete-all |
| Files/modules | `Memory/`, `Interface/` (Memory screen), `AI/Routing` (history signal) |
| Dependencies | None (system SQLite). **Vector DB: not planned** |
| Risks | FTS5 availability; privacy of stored text; prompt bloat; accidental auto-promotion |
| Implementation order | (1) migrations and store; (2) proposed/approved lifecycle; (3) Memory screen; (4) retrieval into prompts with a token cap; (5) corrections; (6) experience events; (7) benchmark retrieval; only then consider embeddings |
| Tests | Unit for lifecycle and "one-time command never becomes a preference"; retrieval recall test set; deletion completeness test |
| Acceptance | Nothing enters prompts unless approved; edits/deletes reflected immediately (including search index); delete-all verified; retrieval recall meets the target defined before testing |
| Complexity | M-L |

## Phase 8: Safari and productivity integrations
| | |
|---|---|
| Features | Safari (open URL, read page text, tabs; form-fill T2) via AppleScript/AX; Calendar and Reminders via EventKit; Mail and Messages via AppleScript with T2 for sending; weather and research via approved sources |
| Files/modules | `Integrations/Safari`, `Calendar`, `Reminders`, `Mail`, `Messaging`, tool registrations |
| Dependencies | None planned. Weather: free no-key source to be chosen and approved |
| Risks | Automation permission prompts per app; Safari JavaScript-from-Apple-Events setting; untrusted web content (prompt injection); Messages scripting limits; sending irreversible messages |
| Implementation order | (1) Calendar/Reminders read; (2) create with read-back verification; (3) Safari read-only; (4) Safari actions; (5) Mail drafts, then send with confirmation; (6) Messages; (7) weather/research |
| Tests | EventKit against a test calendar; Safari against local test pages; injection pages; draft-only mail tests |
| Acceptance | Created events and reminders verified by query; sending requires exact-content confirmation; injected page text cannot trigger tools; Unverified is reported for sends without read-back |
| Complexity | L |

## Phase 9: Futuristic HUD
| | |
|---|---|
| Features | SwiftUI Canvas/TimelineView HUD ring driven by `AssistantState` and audio level; theming; reduced motion; optional Metal path; HUD window modes |
| Files/modules | `Interface/HUD` |
| Dependencies | None planned |
| Risks | CPU/GPU use on M1; battery; visual quality vs performance |
| Implementation order | (1) static layouts; (2) state animations; (3) audio-reactive input; (4) performance caps and pause on hidden; (5) polish; (6) Metal only if profiling demands |
| Tests | Snapshot tests of states where practical; Instruments profiling recorded |
| Acceptance | All 11 states visibly distinct; ≤ budget CPU (set after measuring, proposal ≤ 10% of one core at 30 fps) ; pauses when hidden; reduced-motion honoured |
| Complexity | M-L |

## Phase 10: Proactive intelligence
| | |
|---|---|
| Features | Opt-in suggestions from calendar, reminders, activity patterns; notifications only; "morning briefing"; learn from corrections |
| Files/modules | `Core/Orchestration` (scheduler), `Memory` (experience), `Interface` |
| Dependencies | None |
| Risks | Annoyance; privacy creep; background cost; acting without consent |
| Implementation order | (1) triggers from system events (no polling); (2) suggestion engine with rate limits; (3) notification UI; (4) feedback loop |
| Tests | Rate-limit unit tests; "never executes T1+ without user action" test |
| Acceptance | Proactive items are suggestions only; each has "why am I seeing this"; can be disabled; idle cost unchanged within noise |
| Complexity | M |

## Phase 11: Testing, optimisation and packaging
| | |
|---|---|
| Features | Full regression, performance pass, memory-leak checks, crash handling, notarisation for personal use or ad-hoc signing plan, backup/export, user docs |
| Files/modules | `scripts/`, `Tests/*`, docs |
| Dependencies | Apple Developer ID if you want notarisation (a paid programme; optional and your decision) |
| Risks | AX permission persistence across updates; hidden regressions in small-model behaviour after updates |
| Implementation order | (1) regression suite; (2) Instruments passes; (3) soak test (24 h idle, 2 h active); (4) packaging; (5) release notes |
| Tests | Everything above, plus upgrade-from-previous-build test |
| Acceptance | All acceptance criteria in ACCEPTANCE_CRITERIA.md pass with evidence; known issues documented |
| Complexity | L |
