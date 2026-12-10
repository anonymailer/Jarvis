# AGENTS.md: JARVIS NEXT

You are a coding agent working on **JARVIS NEXT**, a brand-new, voice-first macOS AI assistant. Read this file fully at the start of every session.

## Project in one paragraph
Local-first, cloud-optional, native Swift/SwiftUI assistant for a MacBook Air M1 (8 GB, macOS 27 as stated by the owner, **verify**). Natural-language requests are turned into plans over registered tools; actions are verified with evidence before success is reported. Full detail is in `docs/`.

## Hard rules (never break)
1. **The owner's existing JARVIS project must not be touched.** Do not read-modify, merge, move or copy files from it. If asked to look at it, read-only and only after the owner names the path.
2. **Do not install dependencies** (Homebrew, pip, npm, Swift packages, Xcode components) **without explicit approval.** Ask, state why, name the licence and size.
3. **Do not download models** (Ollama pulls, Hugging Face, MLX, speech assets) **without explicit approval.** State size and licence first.
4. **No paid APIs, no billing-enabled keys.** Cloud is disabled by default and gated by PrivacyGuard. Never claim a free tier is unlimited.
5. **Do not claim anything compiled, ran, or passed unless you ran the command in this session.** Show the command and the real result. If you could not run it, say "not run".
6. **Do not assume macOS 27 / Xcode / Swift versions.** Run `scripts/verify-environment.sh` and read the output first.
7. **A tool call is not a result.** Code you write must report success only when the Action Verifier has evidence. Wording: Verified / Unverified / Failed.
8. **No source code before the current phase's prerequisites are met.** Follow `docs/ROADMAP.md` and `docs/FIRST_IMPLEMENTATION_PLAN.md`. Introduce a module only when its phase starts. **No empty placeholder files** for future features.
9. **Do not copy entire projects** from reference repos. Adopt ideas; if any code is reused, record repo, files, licence, and keep notices.
10. **Asset licences differ from code licences** (e.g. openWakeWord models are CC BY-NC-SA 4.0). Check before bundling anything.
11. **No secrets in files, logs, prompts or Git.** Keychain only.
12. Destructive or irreversible actions in development (rm -rf, sudo, force-push, deleting user files) need explicit approval each time.

## Where truth lives
- Product: `docs/PRODUCT_SPEC.md`
- Architecture + module map: `docs/ARCHITECTURE.md` (diagram: `docs/diagrams/architecture.png`)
- Security tiers and privacy: `docs/SECURITY.md`
- Dependencies, models, licences: `docs/DEPENDENCIES.md`
- Benchmarks (method + results; currently NOT RUN): `docs/MODEL_BENCHMARKS.md`
- Reference repo audit and what is unverified: `docs/REPOSITORY_AUDIT.md`
- Plan and phases: `docs/ROADMAP.md`; criteria: `docs/ACCEPTANCE_CRITERIA.md`
- Decisions: `docs/DECISIONS/0000-decision-log.md`
- Original brief: `docs/MASTER_INSTRUCTION.md`

If code and docs disagree, stop and ask; do not silently diverge. Update the docs in the same change when a decision changes.

## Working style
- Start every session: read this file, `docs/FIRST_IMPLEMENTATION_PLAN.md`, check the current phase, run the environment script if toolchain facts are stale.
- Make a short plan, then work in small verified steps. Prefer the file tools; show diffs summaries.
- Swift: Swift 6 language mode with strict concurrency (confirm it builds); UI on the main actor; protocols at module boundaries; no force-unwraps in production paths; no global mutable state.
- Layering (ARCHITECTURE s2): Interface -> Core -> protocols; implementations injected. Do not import `Interface` from lower layers.
- Tests live in `Tests/Unit`, `Tests/Integration`, and opt-in `Tests/Hardware` (gated by an environment flag; never run against the owner's real data).
- Never run actions against the owner's real apps or documents in tests; use throwaway targets.
- Keep memory budgets in mind (8 GB machine): one resident model, no polling loops, cap frame rates.
- Commit messages are factual; one logical change per commit (only if the owner has initialised git).

## Definition of done for any task
1. Builds (command + result shown) or "not built" stated.
2. Tests relevant to the change run (command + result) or "not run" stated.
3. Docs and decision log updated if behaviour or decisions changed.
4. Acceptance criteria for the phase re-checked; no criterion marked met without evidence.
5. A summary listing: what changed, what was verified, what was not, open questions.

## Ask first (do not guess)
Any new dependency or model; any change to safety tiers or permission behaviour; enabling any network call beyond `127.0.0.1`; anything touching real user data; changing the module layout; choosing between open decisions (D-004 to D-007, D-011).

## Current phase
**Phase 0 exit, then Phase 1.** See `docs/FIRST_IMPLEMENTATION_PLAN.md`. Do not start Phase 2 without the owner's go-ahead.
