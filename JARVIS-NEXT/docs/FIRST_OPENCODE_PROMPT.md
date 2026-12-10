# FIRST_OPENCODE_PROMPT.md

Open the folder `JARVIS-NEXT` in OpenCode Desktop (see README_START_HERE.md), then paste the prompt below as your first message.

```
You are starting Session 1 of the JARVIS NEXT project (Phase 0 exit). Do not write any application code.

1. Read AGENTS.md, then docs/FIRST_IMPLEMENTATION_PLAN.md, docs/REPOSITORY_AUDIT.md, docs/DEPENDENCIES.md and docs/ROADMAP.md (Phase 0 and Phase 1). Summarise in 8 bullets what you understood and any inconsistency you find between the files.

2. Run `bash scripts/verify-environment.sh` and show me the output. Save it as docs/ENVIRONMENT.md. Do not assume the macOS, Xcode or Swift versions; use the real output.

3. Ask me for approval before cloning. Then clone only these into ~/Documents/JARVIS-NEXT-research/ (outside this project), read-only study, do not run their setup scripts or install anything:
   - https://github.com/BatmanOnTop/jarvis
   - https://github.com/KofTwentyTwo/Jarvis
   - https://github.com/gklab/MacWork
   Also try https://github.com/namuan/swift-wright. If it does not exist, tell me and ask what I meant; do not guess.

4. Do the source-level audit in docs/FIRST_IMPLEMENTATION_PLAN.md Step C. Read the actual files and recent commits. Do not trust READMEs. For each idea worth reusing, record: repo, exact files, licence text, dependencies, compatibility with an M1 8 GB Mac, memory, integration difficulty, security concerns. Pay special attention to model and wake-word asset licences. Replace every [A] in docs/REPOSITORY_AUDIT.md with a verified fact or remove it.

5. Update docs/DEPENDENCIES.md, docs/SECURITY.md and docs/DECISIONS/0000-decision-log.md where you learned something. Keep all documents consistent.

Rules: my existing JARVIS project must not be touched. Do not install dependencies. Do not download any model. Do not create paid API dependencies. Do not claim anything was built or tested unless you ran it and show the result. Do not create source files or placeholder files.

Finish with a short report: what you verified, what is still uncertain, and your recommendation for Phase 1 settings (deployment target, signing and sandbox choice, Swift language mode). Then stop and wait for my approval.
```
