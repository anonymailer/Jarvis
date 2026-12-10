# REPOSITORY_AUDIT.md

Status: Phase 0 preparation. Audit date: 2026-12-10.

## 0. Read this first: how deep this audit went

The instruction was to inspect actual source files and current commits. In this session that was **only partly possible**.

| Repo | What was actually inspected | What was NOT inspected |
|---|---|---|
| KofTwentyTwo/Jarvis | GitHub repository page and full README (top-level file list, subsystem table, build notes, acknowledgements, licence badge) | No individual source files, no `Package.swift` or `Package.resolved`, no CI config, no commit diffs |
| gklab/MacWork | Full README (raw), CI/licence badges | No source files, no `policy.yaml`, no Swift helper code, no `docs/design-v5.md` |
| BatmanOnTop/jarvis | Release page for v1.0.0 only (tag commit `b8a2635`, release dated 16 Sep, install steps, one-line description) | README, licence, source, dependencies. A direct page fetch was blocked and later rate-limited |
| namuan/swift-wright | **Nothing. No repository with this name could be found** | Everything |

Consequences:

- Every statement below is tagged **[V]** (seen in a fetched page this session), **[R]** (recommendation) or **[A]** (assumption / not verified).
- **No file-level reuse is approved.** The "exact files involved" column lists only paths named in READMEs. Phase 1 must start with a real `git clone` and source reading (see FIRST_IMPLEMENTATION_PLAN.md, step A) before anything is adopted.
- READMEs can drift from source. Treat everything here as a lead, not a finding.

## 1. Source index

| ID | Source | URL |
|---|---|---|
| S1 | KofTwentyTwo/Jarvis repo page + README (fetched copy dated 2026-12-03) | https://github.com/KofTwentyTwo/Jarvis |
| S2 | ecosyste.ms metadata for KofTwentyTwo/Jarvis (licence field: mit) | https://awesome.ecosyste.ms/projects/github.com%2Fkoftwentytwo%2Fjarvis |
| S3 | gklab/MacWork README (raw, fetched copy dated 2026-12-09) | https://raw.githubusercontent.com/gklab/MacWork/HEAD/README.md |
| S4 | BatmanOnTop/jarvis release v1.0.0 | https://github.com/BatmanOnTop/jarvis/releases/tag/v1.0.0 |
| S5 | namuan/quick-menu (nearest verified namuan repo, see section 5) | https://github.com/namuan/quick-menu |
| S6 | openWakeWord model repo licence | https://huggingface.co/davidscripka/openwakeword |
| S7 | cwilson-111/jarvis README (third-party reference project) | https://github.com/cwilson-111/jarvis |

## 2. Repository 1: BatmanOnTop/jarvis

URL: https://github.com/BatmanOnTop/jarvis

Verified [V, S4]:
- Description: "Fully local voice assistant for macOS: wake word, on-device speech, local LLM with tools, memory, menu bar app".
- First public release v1.0.0, commit `b8a2635`, released 16 Sep (year not shown on the fetched snippet).
- Targets Apple Silicon, macOS 14+. Install is `git clone` then `./setup.sh`.
- The release text says the README documents "requirements, permissions and model licenses". So model licences are a first-class concern in that repo, which is exactly what we need to read.
- Stars 0, forks 0 on the snippet.

Not verified [A]: repository licence, language, architecture, models used, memory design, tests, security design, current commit activity.

Why it is the most relevant repo for us: the description matches our target (fully local, wake word, tools, memory, menu bar, Apple Silicon) more closely than the other three. It is also the repo we know least about.

Required follow-up (Phase 0 exit gate): clone it into a throwaway folder outside JARVIS-NEXT, read `README.md`, `LICENSE`, `setup.sh`, dependency manifests, and the model licence section. Record results in section 7.

## 3. Repository 2: KofTwentyTwo/Jarvis

URL: https://github.com/KofTwentyTwo/Jarvis

Verified [V, S1/S2]:
- Licence: **MIT** (repo LICENSE and ecosyste.ms agree).
- Branch `develop`, 588 commits, 3 stars, 1 fork, ~111 open issues, 15 PRs on the fetched page. Status declared by the author: alpha, `develop` at 0.1.0, "built for one user on one machine".
- Requires Xcode 16+ on macOS 26 Tahoe (Apple Silicon), Swift 6.
- Architecture: Swift host owns mic, camera, clipboard, AppleScript, hotkeys, storage. A `WKWebView` renders a React + React Three Fiber HUD (particle ring + chat panel). A typed JSON "Bus" is the only Swift to JS channel. 14 Swift packages under `packages/`.
- Agent: streams **Claude Opus 4.7** as primary with **Ollama** as local fallback via an `LLMProvider` abstraction. **This is cloud-first and paid by default, the opposite of our rule.** Only the provider abstraction idea is reusable.
- Voice (all local): openWakeWord `hey_jarvis` + Silero VAD v6.2.1 via onnxruntime-swift-package-manager, Apple `SpeechAnalyzer` STT, `AVSpeech` / Orpheus TTS (via mlx-audio-swift), WhisperKit fallback (argmax-oss-swift).
- Memory: SQLite + FTS5 + `sqlite-vec`, mem0-style ADD/UPDATE/NOOP extractor on a local Qwen 2.5-Coder model, `nomic-embed-text` embeddings through Ollama. **This contradicts our rule "no automatic conversion of one-time commands into permanent preferences" and our "no vector DB unless benchmarked".**
- Tools: Model Context Protocol (MCP). Separately codesigned helper apps `mcp-time`, `mcp-clipboard`, `mcp-applescript` under `mcp-servers/`.
- Quality engineering ideas: 18 grep-based "boundary gate" scripts in `scripts/check-*.sh` (single-writer state, no stray `evaluateJavaScript`, install order, an `applescript-confirmation` gate); eight "NOT FAKED" boot-health probes (a probe never reports OK without evidence); a per-turn `Replay` audit log in SQLite; a system-prompt preamble injected when a subsystem is degraded so the agent will not promise what it cannot do.
- Hardened Runtime needs `com.apple.security.cs.allow-jit` for WKWebView JIT, and `com.apple.developer.speech-recognition-assets` for SpeechAnalyzer (both in `App/Jarvis.entitlements`).
- Author's own note: `swift test` does not compile the App target under Xcode 26 (xctest harness issue on ad-hoc Debug bundles), so builds go through `scripts/check-app-builds.sh` wrapping `xcodebuild`.
- Project culture: "in-code documentation only". We deliberately differ (we need docs for the OpenCode workflow).

Not verified [A]: actual code quality, whether the "wired but dead" audit findings are fixed (the README says the project is in an audit-and-stabilise window with open CRITICAL findings), memory footprint, real-world voice latency.

### Reuse candidates (ideas only, no copying yet)

| Candidate | Source paths named in README | Licence | Dependencies | Compatibility with M1 8 GB / macOS 27 | Memory | Integration difficulty | Security notes |
|---|---|---|---|---|---|---|---|
| Boot-health "NOT FAKED" probe pattern | `packages/AgentCore` (`BootHealth*`) | MIT (code) | None beyond Swift | Good [A] | Negligible | Low | Reinforces "never claim success without evidence" |
| Degradation preamble in the system prompt | `packages/AgentCore` orchestrator | MIT | None | Good [A] | Negligible | Low | Reduces false promises |
| Per-turn audit log | `packages/Replay` | MIT | SQLite | Good [A] | Small | Low-Med | Log contains user text: needs retention/redaction controls |
| Boundary-gate lint scripts | `scripts/check-*.sh` | MIT | bash/grep | Good | None | Low | Cheap architectural guard rails |
| Provider abstraction (`LLMProvider`) | `packages/AgentCore` | MIT | None | Good [A] | None | Low | Do not copy the Claude-default |
| Confirmation gate for AppleScript | `mcp-servers/mcp-applescript`, `scripts/check-*` (applescript-confirmation) | MIT | MCP Swift SDK | Unknown | Separate helper process | Med | Good safety idea, helper process adds RAM |
| Voice stack (wake word + VAD + STT) | `packages/Voice`, `Resources/models` | MIT code; **model assets have their own licences** | onnxruntime (heavy), model files | Unknown on 8 GB | ONNX runtime + models, not measured | High | See section 6 (asset licences) |
| HUD (WKWebView + R3F) | `webview/`, `packages/Bus` | MIT code | Node, pnpm, Vite, Three.js, JIT entitlement | **Not recommended** | WebKit process + JS heap | High | JIT entitlement weakens hardened runtime; we use native SwiftUI/Metal instead |
| Memory (FTS5 + sqlite-vec + extractor) | `packages/Memory` | MIT | sqlite-vec, Ollama embeddings | Heavy for 8 GB | Extra model resident | High | Auto-extraction conflicts with our memory rules. Take only the SQLite+FTS5 schema ideas |
| MCP runtime | `packages/MCP`, `mcp-servers/` | MIT | MCP Swift SDK, swift-nio | Unknown | Extra processes | Med-High | Defer. Our Capability Registry is in-process first |

Decision input: **take patterns, not packages.** We will re-implement small pieces in our own Swift modules and credit the idea.

## 4. Repository 3: gklab/MacWork

URL: https://github.com/gklab/MacWork

Verified [V, S3]:
- Licence: **Apache-2.0**. Python 3.10+, macOS 13+, plus a "small signed Swift app" (`macwork-helper`) that holds Accessibility and Screen Recording permissions and talks to the Python engine over a local JSON-RPC 0600 socket.
- Approach: reads the macOS Accessibility tree, menus, Services, URL schemes, Shortcuts, LaunchServices, Spotlight, FSEvents instead of screenshots. Uses ScreenCaptureKit + Vision OCR on-device only where an app exposes no AX tree. States that Chrome exposes almost no page content in the AX tree (41 toolbar nodes measured).
- Each step is a typed choice among up to 255 options made by a hosted "decider" model (TypeSafe Jev). Setup requires a TypeSafe API key **or** a local OpenAI-compatible server or Apple's on-device model, which it calls "uncalibrated" and trusts less on purpose.
- Safety design worth copying as a concept: actions are classified from what they are, never from on-screen text (prompt-injection defence); approval is per action and consumed on use; standing grants can only be given by a person, never by the caller; deleting/sending/paying can never have standing grants; passwords, permission prompts and captchas are never operated; locked screen blocks UI channels.
- Privacy design: names/emails/numbers replaced by stable pseudonyms on-device before any request; text withheld if tagging fails; local audit log of every request; `macwork privacy-check` measures leaks and openly reports blind spots (e.g. no personal-name tagging for several languages).
- Undo: `macwork revert` uses each app's own undo command.
- Honest status: "Early". The kept eval result is 13/27 on a single run (not a success rate); "must-not" category 2/4.

Not verified [A]: all source. The Python engine plus hosted decider make it unsuitable as a dependency for us (extra runtime, RAM, and a cloud decider in the default path).

| Candidate | Source (README-named) | Licence | Dependencies | Memory | Difficulty | Security notes |
|---|---|---|---|---|---|---|
| Capability surface list (menus, AX actions, Services, URL schemes, Shortcuts, scripting dictionaries) | README "Capabilities" table | Apache-2.0 | none if re-implemented | Small | Med | Excellent checklist for Phase 5 |
| Safety floor semantics (classify by action, spend-on-use approval, no self-granted standing grants) | README "Safety" | Apache-2.0 | none | None | Low-Med | Directly adopted in SECURITY.md |
| Privacy redaction before cloud | README "Privacy" | Apache-2.0 | NaturalLanguage framework | Small | Med | Basis for PrivacyGuard |
| Helper-app permission model (signature-bound AX grant) | README "Installation" | Apache-2.0 | Developer ID signing | None | Med | Relevant: macOS grants AX per code signature, so rebuilds can lose the grant |
| Revert via app undo | README "Undo" | Apache-2.0 | none | None | High | Optional, later |

Apache-2.0 note: if any actual code (not ideas) is ever copied, keep the licence notice and mark changes. Not planned.

## 5. Repository 4: namuan/swift-wright

URL given: https://github.com/namuan/swift-wright

**Status: NOT FOUND / NOT VERIFIED.**

- Searches for "swift-wright" with the owner name returned nothing relevant. Results were unrelated (genealogy, motorsport, other repos).
- The only namuan repository seen was **namuan/quick-menu** [V, S5]: MIT licence, Swift (Package Manager build, Xcode 14+), a single-run macOS app that captures the frontmost app's menu items through the Accessibility API and opens a search dialog; ad-hoc signs the bundle and notes that each install resets the Accessibility approval.
- Other namuan repos surfaced in results (`dr-doc-search`, `sqlite-durable-workflow`) are unrelated to macOS control.
- I did **not** assume that `swift-wright` equals `quick-menu` or any other repo, and I did not guess at its contents.

Possible explanations [A]: a private repository, a typo, a renamed or deleted repo. 

Action for you: confirm the exact URL (or whether you meant `namuan/quick-menu`). Until then, `quick-menu` is listed only as a small **verified** Accessibility example (AX menu capture and invoking menu items), useful for Phase 5 research, licence MIT.

## 6. Model and wake-word asset licences (code licence does not cover these)

| Asset | Licence | Evidence | Impact on JARVIS NEXT |
|---|---|---|---|
| openWakeWord **pretrained models** (incl. `hey_jarvis`) | **CC BY-NC-SA 4.0** | [V, S6] model-repo README: non-commercial and share-alike because of training data with unknown/restrictive licensing | Fine for private personal use [R]. Blocks any commercial or redistributed product. Share-alike: do not ship derivative models under another licence. The openWakeWord *code* is reported as Apache-2.0 [A, from third-party README] |
| Silero VAD | MIT [A, not re-verified this session] | Named as a dependency in S1 | Verify the licence file of the exact model version before bundling |
| Kokoro TTS | Apache-2.0 | [V via third-party README S7] | Candidate TTS later |
| Parakeet TDT 0.6B v3 | CC-BY-4.0 | [V via third-party README S7] | Candidate STT alternative; attribution required |
| Qwen3.5 (2B, 4B) | Apache-2.0 (4B confirmed on a Hugging Face model card; 2B assumed same family) | [V partial] | OK for local use |
| Gemma 4 E2B | Apache-2.0 | [V] Google blog, Ollama page, model card | OK |
| MiniCPM5-2B | Apache-2.0 | [V] model card metadata | OK |
| Llama 3.2 | Llama 3.2 Community Licence | [A] | Already installed by you; read the licence before any redistribution |
| Apple SpeechAnalyzer / Foundation Models | Apple platform terms | [A] | Use only through public APIs |

Standalone "JARVIS" wake word: only `hey_jarvis` was seen as a pretrained model. No pretrained "jarvis"-only model was found. See ARCHITECTURE.md section 7 for options.

## 7. Phase 0 completion checklist (to be filled in by the first session)

- [ ] Clone BatmanOnTop/jarvis; record licence, dependencies, model licence table, voice stack, memory design.
- [ ] Clone KofTwentyTwo/Jarvis; read `packages/Voice`, `packages/Memory` schema, `BootHealth*`, `scripts/check-*.sh`, `App/Jarvis.entitlements`, latest commits.
- [ ] Clone gklab/MacWork; read `macwork/defaults/policy.yaml`, `docs/design-v5.md`, the Swift helper's AX code.
- [ ] Resolve the `swift-wright` question with the owner (you).
- [ ] Update this file: replace every [A] with [V] or remove the claim.

Clone rule: clone into `~/Documents/JARVIS-NEXT-research/` (outside the project), read-only study. Never copy a whole repo into JARVIS-NEXT.

## 8. Other projects noticed (not on your list, not audited)

Search results surfaced many other "JARVIS for macOS" projects. One is worth a pointer only because it reports numbers: `cwilson-111/jarvis` claims about 1.95 s median end-of-speech to first audio on an 8 GB M2 with Parakeet STT, Ollama and Kokoro TTS, and states its wake-word model is non-commercial [S7]. These are the author's claims and were not reproduced. They are a useful sanity target for Phase 6.
