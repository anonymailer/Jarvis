# FIRST_IMPLEMENTATION_PLAN.md

Covers **Session 1 (Phase 0 exit)** in detail and **Session 2 (Phase 1)** as the next step. No application code is written in Session 1.

## Session 1: finish Phase 0 (no app code)

Goal: replace assumptions with verified facts, then stop for your review.

### Step A: research folder and clones (needs your OK)
1. Create `~/Documents/JARVIS-NEXT-research/` (outside the project).
2. `git clone` the three repos that exist, into that folder, read-only study:
   - https://github.com/BatmanOnTop/jarvis
   - https://github.com/KofTwentyTwo/Jarvis
   - https://github.com/gklab/MacWork
3. Do **not** run their setup scripts, build them, or install their dependencies.
4. For `namuan/swift-wright`: try cloning once. If it fails, record "not found", ask you for the correct URL, and optionally study `https://github.com/namuan/quick-menu` instead (only with your approval).

### Step B: environment facts
1. Run `bash scripts/verify-environment.sh` and save the output into `docs/ENVIRONMENT.md` (new file, Session 1 only).
2. Record macOS, Xcode, Swift, RAM, Ollama version, installed models (exact tags and sizes), FTS5 result, Apple Intelligence status (ask you).
3. Update `docs/DEPENDENCIES.md` s2 and the Llama 3.2 row.

### Step C: source-level audit
For each repo, open the real files and fill REPOSITORY_AUDIT s7:
- BatmanOnTop/jarvis: `README.md`, `LICENSE`, `setup.sh`, dependency manifests, model licence section, voice stack, memory design, tests, latest commits.
- KofTwentyTwo/Jarvis: `packages/Voice`, `packages/Memory` (schema only), `packages/AgentCore` `BootHealth*`, `scripts/check-*.sh`, `App/Jarvis.entitlements`, `.planning/decisions/*`, last 30 commits, open CRITICAL issues.
- gklab/MacWork: `macwork/defaults/policy.yaml`, `docs/design-v5.md`, Swift helper AX code, tests and `evals/`.

For every reuse idea, update the table: exact files, licence (file text), dependencies, memory, difficulty, security. Mark each previous [A] as verified or removed.

### Step D: update the docs
Update REPOSITORY_AUDIT, DEPENDENCIES, SECURITY (anything learned), decision log. Keep all files consistent.

### Step E: stop and report
Deliver a short report: what changed, what remains uncertain, a recommendation for Phase 1 settings (deployment target, signing/sandbox choice, Swift mode). **Wait for your approval.**

Session 1 exit criteria: ACCEPTANCE_CRITERIA section B.

## Session 2: Phase 1 foundation (after approval)

Order (details in ROADMAP Phase 1):
1. Confirm target OS, signing identity, sandbox decision (D-016, SECURITY s5), Swift language mode. Record in decision log.
2. Create `JARVISNext.xcodeproj` and a local Swift package for logic modules. Folder layout follows ARCHITECTURE s2. Only create folders that contain real files.
3. `AssistantState` (11 states) plus a debug switcher.
4. SwiftUI shell: Chat (echo stub) and Settings.
5. Infrastructure: logging, config, paths, `ActivityLogger` v0 on SQLite.
6. Layering lint script and a single `scripts/check-all.sh`.
7. Unit tests; run `xcodebuild` build + tests; record real output.
8. Measure idle memory and launch network activity; record.
9. Report against ACCEPTANCE_CRITERIA section C.

Explicitly **not** in Session 2: Ollama calls (Phase 2), tools, voice, memory UI, HUD, any cloud code.

## Suggested prompt for Session 2 (use after Session 1 is approved)

```
Read AGENTS.md and docs/FIRST_IMPLEMENTATION_PLAN.md. Session 1 is approved and docs/ENVIRONMENT.md exists.
Start Phase 1 only (Native SwiftUI application foundation). Follow ROADMAP Phase 1 and ACCEPTANCE_CRITERIA section C.
First propose the deployment target, signing/sandbox choice and Swift language mode with reasons, then wait for my approval before creating the Xcode project.
No third-party dependencies, no network calls, no Ollama yet. Show real build and test output; say "not run" for anything you did not run.
```
