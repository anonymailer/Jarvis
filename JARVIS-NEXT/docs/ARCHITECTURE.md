# ARCHITECTURE.md

Status: design for Phase 0. **Nothing in this document has been implemented, compiled or tested.** Code-like sketches are design notes, not source. Tags: [V] verified, [R] recommendation, [A] assumption.

Diagram: `docs/diagrams/architecture.png` (source `architecture.svg`).

## 1. Principles

1. Local-first, cloud-optional (cloud off by default).
2. Native macOS technologies; no WebView, no Python/Node sidecar in the default build.
3. One model resident at a time on 8 GB; everything else is system services.
4. The model proposes, **code disposes**: schemas, registry, safety tiers and the verifier sit between the model and the Mac.
5. A tool call is not a result. Success is reported only with evidence.
6. Components are introduced when their phase starts. No placeholder files.
7. Natural-language understanding comes from the model plus tool schemas, **not from hand-written phrase lists**.

## 2. Module map (matches your proposed layout)

```
Sources/
  App/                 app entry, window/scene setup, dependency wiring
  Core/
    Orchestration/     AgentLoop, TurnState, OutcomeReporter
    Planning/          TaskPlanner, Plan/Step types
    Tools/             Tool protocol, ToolRouter, ToolResult
    CapabilityRegistry/  registry, schemas, discovery
    Verification/      ActionVerifier, Evidence types
    Safety/            RiskClassifier, PermissionManager, ClarificationManager
  AI/
    Providers/         AIProvider protocol; Ollama/, MLX/ (later), AppleFM/ (maybe)
    Routing/           ModelRegistry, ModelOrchestrator, TaskClassifier,
                       ResponseValidator, PrivacyGuard, UsageMonitor,
                       LocalAIManager, CloudAIManager
  Voice/               audio session, VAD, wake word, STT, TTS, barge-in
  ComputerControl/     Accessibility/, AppleScript/, Input/
  Integrations/        Safari/, Calendar/, Reminders/, Mail/, Messaging/
  Memory/              SQLite store, schema, review/edit/delete services
  Interface/           Dashboard/, Chat/, HUD/, Settings/ (+ later screens)
  Infrastructure/      ActivityLogger, Config, Keychain, Logging, Paths
Tests/ Unit/ Integration/ Hardware/
docs/  scripts/  AGENTS.md  README.md
```

Dependency rule (enforced by a lint script from Phase 1; idea borrowed from KofTwentyTwo's boundary gates [V, REPOSITORY_AUDIT s3]):

- `Interface` depends on `Core` (via view models), never on `ComputerControl`/`AI` directly.
- `Core` depends on protocols; implementations (`AI/Providers`, `ComputerControl`, `Integrations`, `Memory`) are injected.
- `ComputerControl`, `Integrations`, `Voice`, `Memory` never import `Interface`.
- Only `AI/Routing/PrivacyGuard` may hand data to `CloudAIManager`.

## 3. AI layer

### 3.1 Types (design sketch)

| Type | Responsibility |
|---|---|
| `AIProvider` (protocol) | `id`, `capabilities` (tools? JSON mode? streaming? vision?), `generate(request) -> stream of events`, `unload()`, `health()` |
| `OllamaProvider` | HTTP to `127.0.0.1:11434`; maps requests to `/api/chat`; passes `keep_alive`, `num_ctx`, `think` flag; reads token counts and timings from responses |
| `MLXProvider` (later) | In-process or local server; only if benchmark wins (D-006) |
| `AppleFMProvider` (later) | Wraps Foundation Models if D-007 accepts it |
| `CloudProvider`s (later) | Plain HTTPS via `URLSession`; one per provider; only reachable through `CloudAIManager` |
| `ModelRegistry` | Static + discovered models: id, runtime, size, context window, capabilities, measured benchmark profile (from MODEL_BENCHMARKS), licence note |
| `LocalAIManager` | Loads/unloads models, enforces "one resident model", watches memory pressure |
| `CloudAIManager` | Disabled unless enabled; talks only to providers the user switched on; applies caps from `UsageMonitor` |
| `TaskClassifier` | Cheap, deterministic-first classification of a request: chat / lookup / single tool / multi-step / risky. May use the small model, but result is validated |
| `ModelOrchestrator` | Chooses provider+model per call using measurable signals (3.2); owns retry/repair/escalate policy |
| `ResponseValidator` | Parses and validates model output: JSON schema, tool exists, args typed and in range |
| `PrivacyGuard` | Sensitivity classification + redaction + block/ask before any cloud call |
| `UsageMonitor` | Local counters (requests, tokens, time) per provider/model; enforces caps below provider limits; feeds the Usage UI |

### 3.2 Escalation uses measurable indicators, not self-reported confidence

Signals (full list in MODEL_BENCHMARKS s7): schema validity, tool-name validity, argument validity, repair-retry count, agreement between two samples on risky steps, token probabilities if exposed, latency/memory pressure, per-task-class historical success from verified outcomes, context length vs reliable window.

Policy sketch [R]:

1. Try the default local model with schema-constrained output where the runtime supports it.
2. On validation failure: one repair attempt with the validator error appended.
3. Still failing, or task class has poor historical success: try the larger local model (if memory allows).
4. Still failing: offer cloud escalation **only if** cloud is enabled, PrivacyGuard passes, and caps allow; otherwise tell the user plainly what could not be done.
5. If a cloud provider errors or is rate-limited: automatic fallback to local, with a visible note.

### 3.3 Cloud rules (all enforced in code)

Off by default · per-provider opt-in · provider and model name shown on every cloud answer · usage tracked · PrivacyGuard gate · sensitive data needs explicit per-request approval listing what leaves the Mac · never uses a paid plan or billing-enabled key silently (the app refuses keys whose tier it cannot classify as free, and shows a warning) · automatic local fallback. No claim of unlimited use anywhere in the UI.

## 4. Agent layer: execution flow

Maps your 11 steps to modules.

| # | Step | Module | Notes |
|---|---|---|---|
| 1 | Understand request | `AgentLoop` + `TaskClassifier` | Includes resolving references using conversation context and approved memory only |
| 2 | Determine complexity | `TaskClassifier` | chat / single-tool / multi-step / risky |
| 3 | Discover capabilities | `CapabilityRegistry` | Registry returns only the tools relevant to the request (names, one-line descriptions, schemas). Keeps prompts small for 2B-class models |
| 4 | Create plan | `TaskPlanner` | Output is typed steps: tool, arguments, expected evidence, tier. Validated by `ResponseValidator` |
| 5 | Validate tools and permissions | `ToolRouter` + `PermissionManager` | Tool exists? macOS permission granted? Otherwise explain how to grant |
| 6 | Ask questions | `ClarificationManager` | Asks only when an argument is missing or ambiguous; at most one question at a time |
| 7 | Confirm consequential actions | `PermissionManager` | T2 shows exact action; confirmation is single-use |
| 8 | Execute | `Executor` | Step state machine: pending → running → executed |
| 9 | Verify | `ActionVerifier` | Step becomes verified / unverified / failed |
| 10 | Continue or recover | `Recovery` | Bounded retries; replan; ask; stop. Never loops silently |
| 11 | Report | `OutcomeReporter` | Wording follows verification state |

### 4.1 Capability Registry and dynamic discovery

- A tool registers: `name`, human description, JSON-schema arguments, risk tier, required macOS permissions, **verification recipe** (how to check the effect), availability probe, estimated cost/latency.
- Discovery is two-level: (a) the registry itself (static modules), (b) runtime discovery of **what exists on this Mac**: running apps and their menus via AX, scripting dictionaries, installed apps, Shortcuts [V ideas from MacWork's capability list]. Discovered capabilities are marked `discovered` and default to T2 until classified.
- Tool selection is by the model reading registry entries. No per-phrase command tables.

### 4.2 Action Verifier

Each tool supplies a `VerificationRecipe`. Evidence kinds:

| Evidence | Example |
|---|---|
| Process state | App is running / frontmost after "open Safari" (`NSRunningApplication`) |
| AX read-back | Text field value equals typed text; window title changed; menu item state |
| File system | File exists, size > 0, hash/modification time as expected, destination folder contains item |
| App data read-back | EventKit query returns the new event/reminder with the right fields |
| Script return value | AppleScript result **plus** an independent read-back where possible |
| None available | Result = `Unverified` and the report says so |

States and wording: `Verified` ("Done, I can see…"), `Unverified` ("I've asked X to…; I can't confirm it happened"), `Failed` (reason + proposed next step). Send-type actions that cannot be verified (e.g. an email) are reported as Unverified unless the Sent folder read-back succeeds.

Timing: verification waits with a short, bounded poll (UI settles); no fixed sleeps.

### 4.3 Clarification and confirmation UI

Both appear as inline cards in Chat and as HUD "awaiting confirmation" state. Confirmation can also be spoken ("yes" / "no") once voice exists; spoken confirmation for T2 requires the exact action to be read back.

## 5. Computer control

Order of preference (D-008): (1) Accessibility API (`AXUIElement`): semantic element search by role/title/identifier/description, `AXPress`, `AXValue` set, menu bar traversal, observers for change; (2) NSWorkspace/Foundation/AppKit/EventKit etc. for apps, files, system info; (3) AppleScript through scripting dictionaries for apps that have them; (4) synthetic keyboard/mouse (`CGEvent`) as fallback; (5) on-device screen observation (ScreenCaptureKit + Vision OCR) only when the AX tree is empty [V pattern from MacWork; it reports Chrome exposes only toolbar nodes, so Safari automation will probably need AppleScript/`do JavaScript` or WebKit-specific paths, to be investigated in Phase 8 [A]].

Capability checklist for Phase 5 (from your list): open/close apps; detect running apps; operate windows; read menus and buttons; click elements; type text; scroll; shortcuts; files and folders (inside approved folders); supported system settings; verification of each.

Notes:

- AX trees can be large and slow; cap depth/breadth, cache with invalidation, query by predicate rather than dumping to the model.
- The model never sees raw dumps by default; it sees a compact, redacted element list (cheaper for a 2B model, and a privacy win).
- Accessibility permission is signature-bound; see D-016.
- Sensitive operations follow SECURITY.md tiers.

## 6. Voice architecture (Phase 6)

Pipeline: mic → `AVAudioEngine` → (voice-processing / echo cancellation) → VAD → wake word → STT → text to Agent Core → text from Agent Core → TTS.

| Concern | Plan | Status |
|---|---|---|
| Audio session | One `AVAudioEngine`; input tap feeds VAD, wake word, STT in parallel; output through the same engine or a synchronised player so echo cancellation has the reference signal | [A] verify AEC works for TTS from `AVSpeechSynthesizer` (it may not route through the engine; may need `AVSpeechSynthesizer.write` buffers into our engine) |
| VAD | Evaluate Silero VAD (ONNX) vs energy+Apple tools | Open |
| Wake word | Options: (a) openWakeWord `hey_jarvis` (pretrained, non-commercial licence [V]); (b) custom-trained standalone "JARVIS" model (same tooling; data-licence implications [A]); (c) keyword gating using Apple's recogniser on short windows after VAD (no extra model, higher CPU, to be measured). "JARVIS" alone is short and phonetically prone to false triggers; compare false-accept per hour for each | Open (D-011) |
| STT | `SpeechAnalyzer`/`SpeechTranscriber`, volatile results for live feedback [V Apple session 277]; model assets may need download | Default |
| TTS | `AVSpeechSynthesizer` with a British voice; Kokoro later if quality demands [R] | Default |
| Barge-in | See state machine below | Phase 6 |

### 6.1 Interrupt state machine (required behaviour)

```
Speaking --(wake word detected "JARVIS")--> Interrupted
Interrupted: stop TTS immediately (target: ≤ 200 ms to silence, to be measured)
          -> speak "Yes, Sir?" (short, pre-rendered/cached to avoid latency)
          -> Listening (capture until end-of-utterance by VAD)
          -> Transcribing -> Thinking/Planning -> Executing -> Verifying -> Speaking
```

Rules: while JARVIS speaks, wake word must still be heard (needs AEC). Ignore the wake word when it is part of JARVIS's own speech. Cancel in-flight TTS and any queued sentences; do **not** cancel an executing T2 action silently: the interruption is surfaced ("Shall I stop the file move?"). Push-to-talk hotkey is a permanent fallback.

## 7. Memory (Phase 7)

System SQLite (D-009). Design schema (names provisional):

| Table | Purpose |
|---|---|
| `conversations`, `messages` | Transcripts with timestamps, provider/model used |
| `memories` | `id, kind (preference/fact/project/task-note/…), text, status (proposed/approved/rejected/archived), source_type (user-stated / user-confirmed / inferred), source_ref (message id), created_at, updated_at, last_used_at, use_count` |
| `projects`, `tasks` | Structured items with status/due |
| `workflows` | A successful multi-step plan the user chose to save, with its verification outcome |
| `corrections` | "That was wrong; do this instead", linked to the original turn |
| `experience_events` | Per tool/task-class outcomes (Verified/Unverified/Failed, latency) feeding the orchestrator's historical signal |
| `activity_log` | Append-only audit of requests, plans, confirmations, results (separate DB file) |

Rules:

- A candidate memory is created as `proposed` and shown in the Memory screen; only `approved` items enter prompts.
- One-time commands ("open Safari now") are never turned into preferences. A preference needs an explicit statement ("always…", "I prefer…") **and** your approval.
- Every item has provenance and timestamps; edit and delete are first-class; delete also removes it from FTS.
- Retrieval: keyword/FTS5 (if verified present) with recency and use-count ranking, top-k small. Embeddings/vector DB only if a benchmark in Phase 7 shows keyword retrieval fails a defined recall target.
- Prompt budget for memory is capped (e.g. 300-500 tokens) because of the small context windows.

## 8. Interface (Phases 1, 9)

States (all required): Idle, Listening, Transcribing, Thinking, Planning, Executing, Verifying, Speaking, Interrupted, Awaiting confirmation, Offline/error. A single `AssistantState` source of truth, single writer (the orchestrator), many readers. [V pattern: KofTwentyTwo enforces a single-writer HUD state with a script gate.]

Screens: Dashboard, Chat, Mac Controls, Browser, Personal Assistant, Memory, Activity Log, Settings (introduced progressively; not all in Phase 1).

HUD (Phase 9): SwiftUI `Canvas`/`TimelineView` first; Metal only if needed. Targets [R]: ≤ 30 fps cap, pause when window hidden/occluded, reduced-motion option, measured CPU/GPU budget on M1 on battery. KofTwentyTwo's HUD (WKWebView + R3F particle ring) is studied for visual ideas only (ring that reacts to agent state), not adopted [V stack, REPOSITORY_AUDIT s3].

## 9. Concurrency and performance

- Swift concurrency, strict mode; UI on the main actor; models, voice, and control on dedicated actors.
- Streaming everywhere (tokens to UI and to TTS sentence by sentence).
- Idle cost near zero: no polling loops; AX observers and notifications instead; wake word is the only always-on component and must be measured.
- Memory: only one chat model resident; unload on idle (short `keep_alive`).
- Everything slow (AX walks, DB queries, model calls) off the main actor.

## 10. Testing strategy

| Layer | Approach |
|---|---|
| Unit | Planner/validator/risk classifier/verifier recipes with fake providers and fake AX trees (deterministic) |
| Integration | Provider against a stub HTTP server; DB migrations; registry-to-router flow |
| Hardware | Opt-in, gated by an environment flag: real Ollama, real microphone, real AX on throwaway apps; mirrors the opt-in "real hardware" gates in KofTwentyTwo [V] |
| Evals | Tool-choice and plan-quality sets versioned in `Tests/Hardware/Fixtures`; reported per model |
| Safety | A "must-not" suite (injection attempts, destructive requests) that must pass before any release; MacWork reports must-not as its weakest category [V], so we test it early |

## 11. Open architecture questions

1. App Sandbox vs non-sandboxed with Hardened Runtime for AX/Automation (SECURITY s5).
2. Can `AVSpeechSynthesizer` output be echo-cancelled by voice-processing I/O, or must TTS audio be routed through our engine?
3. Does Ollama expose token logprobs on your version? If not, signal 6 is dropped.
4. FTS5 availability in the linked system SQLite on macOS 27.
5. Safari: AppleScript/JavaScript-from-Apple-Events needs "Allow JavaScript from Apple Events" (a Safari setting) [A]; confirm on your setup.
