# PRODUCT_SPEC.md

Status: Phase 0 specification. Nothing is built.

## 1. Vision

JARVIS NEXT is a futuristic, voice-first macOS assistant inspired by Iron Man's JARVIS: calm British personality, natural conversation, real control of your Mac, and a verified account of what it actually did. It runs locally on a MacBook Air M1 with 8 GB, uses the cloud only if you turn it on, and never needs paid services by default.

It is a **new project**. Your existing JARVIS app is not modified, and no old source is merged automatically.

## 2. Target user and environment

One user (you), one machine: MacBook Air M1, 8 GB, macOS 27, Xcode/Swift, Ollama installed with Qwen 3.5 2B, Qwen 3.5 4B and Llama 3.2. **[A]** These are as you stated; run `scripts/verify-environment.sh` to verify.

## 3. Principles (product-level)

- Local and private first. Cloud is opt-in per provider.
- Natural language in, registered tools out. No hand-written phrase for each command.
- Honest outcomes: Verified / Unverified / Failed.
- Ask when unsure; confirm when consequential.
- Light on the machine: one resident model, no always-running extras beyond what is needed.
- You own the memory: reviewable, editable, deletable.

## 4. Capabilities and phase mapping

| # | Capability (from your list) | Phase | Priority |
|---|---|---|---|
| 1 | Natural conversation (text first) | 2 | Must |
| 2 | British JARVIS personality (system prompt + style tests) | 2 | Must |
| 3 | Intelligent reasoning (model selection by task) | 3 | Must |
| 4 | Multi-step task planning | 3 | Must |
| 5 | Dynamic capability discovery | 3, 5 | Must |
| 6 | Mac computer control | 5 | Must |
| 7 | Safari automation | 8 | Should |
| 8 | Voice recognition | 6 | Must |
| 9 | Natural speech | 6 | Must |
| 10 | Wake-word detection | 6 | Must |
| 11 | Speech interruption | 6 | Must |
| 12 | Persistent local memory | 7 | Must |
| 13 | Email and messaging integrations | 8 | Should |
| 14 | Calendar and reminders | 8 | Should |
| 15 | Weather and research | 8 (research via approved web/cloud) | Could |
| 16 | Proactive intelligence | 10 | Could |
| 17 | Activity logging | 1 (basic), 5 (full) | Must |
| 18 | Animated Iron Man-inspired HUD | 9 | Should |
| 19 | Verified execution of actions | 3, 5 | Must |
| 20 | Hybrid local/cloud AI (free tiers only) | 4 | Should |

## 5. Key user stories

1. "Open Safari and go to my calendar" → plan, open (T1, verified by process state), report.
2. "Delete the screenshots on my Desktop older than a month" → JARVIS lists what matches, asks to confirm (T2), moves to Trash, verifies the folder contents, reports counts.
3. While JARVIS is reading out a summary, you say "JARVIS": it stops, says "Yes, Sir?", listens, runs the new command, verifies, answers.
4. "Remember that I prefer dark mode in every app" → proposed memory appears for approval; "open Notes" is **not** stored as a preference.
5. "Summarise this long article" on a hard task → local first; if it fails validation, JARVIS says cloud could help and shows exactly what would be sent. Cloud is off, so it stays local and says what it could not do.
6. "What did you do for me yesterday?" → answer from the Activity Log.

## 6. Personality (British JARVIS)

Spec for the system prompt (to be tuned in Phase 2): courteous, dry wit, concise, addresses you as "Sir" (configurable), never overclaims, states uncertainty plainly. It must not impersonate Marvel's trademarked dialogue verbatim; original phrasing only. Personality never overrides safety or verification wording.

## 7. States the interface must show

Idle, Listening, Transcribing, Thinking, Planning, Executing, Verifying, Speaking, Interrupted, Awaiting confirmation, Offline/error.

## 8. Screens

Dashboard, Chat, Mac Controls, Browser, Personal Assistant, Memory, Activity Log, Settings. Introduced progressively: Phase 1 delivers a shell with Chat and Settings only.

## 9. Non-functional requirements

| Area | Requirement |
|---|---|
| Memory | App ≤ ~300 MB resident idle (target, measure); one chat model resident; no sustained swap in a 10-minute session |
| Responsiveness | First token ≤ 1.5 s warm (target); UI never blocks on model or AX calls |
| Idle CPU | Near zero without wake word; wake word budget measured and documented |
| Battery | HUD capped frame rate, pauses when hidden |
| Privacy | Offline by default; nothing leaves the Mac without a visible, logged opt-in |
| Reliability | Every tool has a verification recipe or is reported as Unverified |
| Safety | Tiers T0-T3; must-not tests pass |
| Maintainability | Modules per folder, unit-testable core, documented decisions |
| Portability | macOS only; Apple Silicon only |

## 10. Out of scope (for now)

Multi-user, iOS/watchOS, plugins marketplace, running in the background as a system service, fine-tuning models, commercial distribution (wake-word model licence is non-commercial), controlling banking/payments.

## 11. Success definition

By Phase 5 you can say a natural-language request, JARVIS plans it, asks/confirm when needed, performs it on the Mac, and **tells you accurately whether it worked**. By Phase 6 you can interrupt it by voice. Details: ACCEPTANCE_CRITERIA.md.

## 12. Outstanding product questions

1. Exact Llama 3.2 tag installed (1B or 3B)?
2. Is "Sir" the default address, or your name?
3. Which mail and messaging accounts (Mail.app, iMessage, others)? Mail.app and Messages are the only ones planned.
4. Which Safari tasks matter most (search, read a page, fill a form)?
5. Is Apple Intelligence enabled on this Mac (affects Foundation Models option)?
6. Will you ever share the app? If yes, the wake-word model choice changes.
7. What is `swift-wright`? (see REPOSITORY_AUDIT s5)
