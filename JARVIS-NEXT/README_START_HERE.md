# README_START_HERE.md

Welcome. This is the **JARVIS NEXT preparation package**. It contains documents and one read-only script. It contains **no application code**, and nothing in it has been compiled or tested.

## 1. What is in the folder

```
JARVIS-NEXT/
  README_START_HERE.md        <- you are here
  README.md  AGENTS.md        <- AGENTS.md is read by OpenCode every session
  docs/
    PRODUCT_SPEC.md  ARCHITECTURE.md  REPOSITORY_AUDIT.md  DEPENDENCIES.md
    SECURITY.md  MODEL_BENCHMARKS.md  ROADMAP.md  ACCEPTANCE_CRITERIA.md
    FIRST_IMPLEMENTATION_PLAN.md  FIRST_OPENCODE_PROMPT.md  MASTER_INSTRUCTION.md
    DECISIONS/0000-decision-log.md
    diagrams/architecture.png  architecture.svg
  scripts/verify-environment.sh   <- read-only; prints your Mac's facts
```

## 2. How to open it in OpenCode Desktop

OpenCode reads `AGENTS.md` from the project root, so the folder you open must be the `JARVIS-NEXT` folder itself.

1. Unzip the package somewhere sensible, for example `~/Documents/JARVIS-NEXT`. Do **not** put it inside your existing JARVIS project.
2. Install OpenCode Desktop if you do not have it: download from https://opencode.ai/download, or `brew install --cask opencode-desktop` (desktop app is described as beta).
3. Launch OpenCode Desktop and open the `JARVIS-NEXT` folder as the project (use the app's open-project / open-folder option). **[A] I could not verify the exact menu wording of the current version.**
4. Terminal alternative: `cd ~/Documents/JARVIS-NEXT` then run `opencode`.
5. Choose a model provider inside OpenCode (that is your own setup; the project itself has no cloud dependency).
6. You do not need `/init`. `AGENTS.md` already exists and was written for this project. (OpenCode's docs say `/init` improves an existing `AGENTS.md` in place; I'd skip it so the hard rules are not reworded.)
7. Optional: make it a new git repository (`git init`) so you can see every change the agent makes.

## 3. The exact first prompt

It is in `docs/FIRST_OPENCODE_PROMPT.md`. Copy the text inside the code block as your first message. It starts Session 1: read the docs, run the environment script, ask your approval, clone the reference repos for **read-only study**, and finish the source-level audit. It writes no app code.

## 4. What to do next, step by step

1. Unzip and open the folder in OpenCode (section 2).
2. Paste the first prompt. When it asks permission to clone the three repos, check the plan and say yes.
3. Tell it what `swift-wright` is (or the corrected URL). See "Things only you can answer" below.
4. Let it run `scripts/verify-environment.sh` and save `docs/ENVIRONMENT.md`. Check that the macOS, Xcode and Swift versions look right.
5. Review the updated `docs/REPOSITORY_AUDIT.md`. Anything still tagged [A] was not verified.
6. Read its final report and recommendations for Phase 1 (deployment target, signing/sandbox, Swift mode). Approve or change them.
7. Start Session 2 with the prompt at the bottom of `docs/FIRST_IMPLEMENTATION_PLAN.md`.
8. Move through the roadmap phase by phase. Do **not** skip Phase 2's benchmarks: they choose your default model.

## 5. Verified facts, recommendations, assumptions

### Verified this session (seen in a fetched page; sources in REPOSITORY_AUDIT.md and DEPENDENCIES.md)
- **KofTwentyTwo/Jarvis**: MIT licence; Swift host + WKWebView/React Three Fiber HUD; defaults to Claude Opus 4.7 with Ollama as fallback; memory uses SQLite + FTS5 + sqlite-vec with an automatic extractor; voice uses openWakeWord `hey_jarvis`, Silero VAD, SpeechAnalyzer; alpha status, 588 commits on `develop`, requires macOS 26 and Xcode 16+. (README level only.)
- **gklab/MacWork**: Apache-2.0; Accessibility-API based, Python engine plus a Swift helper; strong safety and privacy design ideas; early stage; its own evaluation is 13/27 on one run; default decision model is a hosted service.
- **BatmanOnTop/jarvis**: exists; v1.0.0 release; described as a fully local macOS voice assistant (wake word, on-device speech, local LLM with tools, memory, menu bar); Apple Silicon, macOS 14+. Only the release page was read.
- openWakeWord's pretrained models (including `hey_jarvis`) are licensed **CC BY-NC-SA 4.0** (non-commercial, share-alike).
- Gemma 4 E2B is Apache-2.0, and on Ollama the `gemma4:e2b` tag is about **7.2 GB**, too large for comfortable use on 8 GB.
- MiniCPM5-2B is Apache-2.0 with GGUF and MLX builds; no official Ollama library entry was seen.
- Apple's `SpeechAnalyzer` (on-device speech to text) and the Foundation Models framework exist (WWDC25); WWDC26 describes a rebuilt on-device model, vision input, and a Private Cloud Compute server model.
- Gemini API has a free tier with per-project, per-model limits shown only in AI Studio; no free service here is unlimited.
- OpenCode reads `AGENTS.md` from the project root.

### Recommendations (judgement, in the docs)
Native SwiftUI HUD instead of the WebView stack; Ollama first, MLX Swift and Apple Foundation Models only after benchmarking; one resident model at a time; Accessibility-first control; risk tiers T0-T3; Verified/Unverified/Failed reporting; memory items need approval; no vector DB until benchmarks justify it; Apple SpeechAnalyzer and AVSpeech as default voice; cloud off by default.

### Assumptions / not verified
- **`namuan/swift-wright` was not found.** Nothing was assumed about it.
- Your Mac: M1, 8 GB, macOS 27, Xcode/Swift version, Ollama contents. I had no access to your Mac. Run the script.
- The source code of all four repos. Only READMEs/release pages were read (BatmanOnTop: release page only).
- Which Llama 3.2 size you have.
- No benchmark was run. Every number in MODEL_BENCHMARKS.md section 2 is someone else's claim.
- Whether Ollama's MLX engine works on 8 GB, whether token probabilities are available, and whether FTS5 is available in the linked SQLite.
- Echo cancellation with system TTS, and wake-word false-accept rates for a bare "JARVIS".
- The Safari automation route (Apple Events JavaScript setting).

## 6. Things only you can answer
1. What is `swift-wright`? (Wrong URL, private repo, renamed?)
2. Which Llama 3.2 tag is installed (`ollama list`)?
3. Do you have Apple Intelligence enabled on the Mac?
4. Will JARVIS NEXT ever be shared with others? (decides wake-word options)
5. Mail/messaging accounts you want supported (Mail.app and Messages only are planned).
6. Do you want git initialised, and do you have a stable code-signing identity (a free personal one works for local builds)?
7. Address form: "Sir", or your name?

## 7. Known risks (top five)
1. 8 GB memory pressure with a 2B-4B model plus voice.
2. Small local models picking wrong tools: mitigated by validation, tiers and verification, but must be measured.
3. Voice self-triggering and bare-"JARVIS" false accepts.
4. Accessibility permission tied to code signature, lost on rebuilds with changing signatures.
5. Prompt injection via web pages, mail and documents.

Full risk table: `docs/SECURITY.md` section 12.

## 8. Ground rules the project follows
Your existing JARVIS stays untouched. No dependency or model download without your approval. No paid APIs. No "built/tested" claims without a real run. No application code until Session 1 is signed off.
