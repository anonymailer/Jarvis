MASTER INSTRUCTION: PREPARE JARVIS NEXT

Act as a senior macOS software architect, Swift engineer, AI systems engineer and technical project manager.

Your task is to prepare a completely new macOS AI assistant called JARVIS NEXT.

This is a new project. My existing JARVIS application must remain untouched.

Do not start by writing application code. First research, audit, organise and prepare the complete technical foundation.

1. MY HARDWARE AND ENVIRONMENT

Target computer:

* MacBook Air M1
* 8 GB unified memory
* macOS 27
* Apple Silicon
* Xcode and Swift
* Ollama already installed

Existing local AI models:

* Qwen 3.5 2B
* Qwen 3.5 4B
* Llama 3.2

Constraints:

* No paid APIs or subscriptions by default.
* Prefer local processing.
* Keep memory consumption low.
* Avoid unnecessary background processes.
* Avoid heavy frameworks unless genuinely necessary.
* Prefer native macOS technologies.

2. PROJECT VISION

Build JARVIS NEXT as a futuristic, intelligent, voice-first macOS assistant inspired by Iron Man’s JARVIS.

It should eventually support:

* Natural conversation.
* British JARVIS personality.
* Intelligent reasoning.
* Multi-step task planning.
* Dynamic capability discovery.
* Mac computer control.
* Safari automation.
* Voice recognition.
* Natural speech.
* Wake-word detection.
* Speech interruption.
* Persistent local memory.
* Email and messaging integrations.
* Calendar and reminders.
* Weather and research.
* Proactive intelligence.
* Activity logging.
* Animated Iron Man-inspired HUD.
* Verified execution of actions.

The assistant must not depend on manually programmed phrases for every command.

It should understand natural-language instructions and select appropriate registered tools.

3. REFERENCE GITHUB REPOSITORIES

Research these repositories:

1. https://github.com/BatmanOnTop/jarvis
2. https://github.com/KofTwentyTwo/Jarvis
3. https://github.com/gklab/MacWork
4. https://github.com/namuan/swift-wright

Inspect their:

* Architecture.
* Source code.
* Folder structure.
* Dependencies.
* Build systems.
* Licences.
* Model requirements.
* Security design.
* Memory systems.
* Computer-control systems.
* Voice systems.
* UI implementation.
* Testing strategy.

Do not assume README descriptions accurately reflect the current source.

Inspect actual files and current commits wherever possible.

Do not copy entire projects.

Identify individual components, ideas or implementation approaches that can safely improve JARVIS NEXT.

For every proposed reused component, document:

* Source repository.
* Exact files involved.
* Licence.
* Dependencies.
* Compatibility.
* Memory requirements.
* Integration difficulty.
* Security concerns.

Pay special attention to model and wake-word asset licences. Repository code licences do not automatically cover downloaded models or assets.

4. HYBRID AI ARCHITECTURE

Design a local-first, cloud-optional AI system.

Local AI

Use a provider-independent architecture.

Initially evaluate:

* Ollama.
* Qwen 3.5 2B.
* Qwen 3.5 4B.
* Gemma 4 E2B.
* MiniCPM5 2B.
* Apple MLX.

Do not assume every model is available through every runtime. Verify actual model identifiers, formats and compatibility.

Benchmark:

* Memory consumption.
* Response speed.
* Reasoning quality.
* Tool-calling reliability.
* Structured-output accuracy.

Cloud AI

Allow optional escalation when local AI cannot reliably complete a task.

Investigate genuinely free cloud model allowances.

Requirements:

* No paid API by default.
* Cloud disabled initially.
* No silent paid requests.
* Provider and model identification.
* Usage tracking.
* Privacy filtering.
* Explicit disclosure before sensitive data leaves the Mac.
* Automatic fallback to local AI if cloud is unavailable.

Do not claim free services provide unlimited access.

AI orchestration

Design:

* AIProvider protocol.
* LocalAIManager.
* CloudAIManager.
* ModelRegistry.
* ModelOrchestrator.
* TaskClassifier.
* ResponseValidator.
* PrivacyGuard.
* UsageMonitor.

The orchestrator should use measurable indicators rather than trusting a model’s self-reported confidence.

5. INTELLIGENT AGENT ARCHITECTURE

Design a system containing:

* AI Brain.
* Task Planner.
* Capability Registry.
* Dynamic Tool Discovery.
* Tool Router.
* Computer Control.
* Action Verifier.
* Safety and Permission Manager.
* Clarification Manager.
* Local Memory.
* Activity Logger.

Execution flow:

1. Understand the user’s request.
2. Determine task complexity.
3. Discover available capabilities.
4. Create an execution plan.
5. Validate the required tools and permissions.
6. Ask questions when necessary.
7. Request confirmation for consequential actions.
8. Execute actions.
9. Verify actual results.
10. Continue or recover.
11. Report the verified outcome.

Never report that an operation succeeded merely because a tool was called.

6. MACOS COMPUTER CONTROL

Investigate the best native macOS implementation.

Prioritise:

* Accessibility API.
* AppleScript.
* Native macOS APIs.
* Application process discovery.
* Semantic UI element selection.
* Keyboard and mouse automation.
* Screen observation when necessary.

Required future capabilities:

* Open and close applications.
* Detect running applications.
* Operate application windows.
* Read menus and buttons.
* Click interface elements.
* Type text.
* Scroll.
* Use shortcuts.
* Manage files and folders.
* Control supported system settings.
* Verify results.

Sensitive operations require confirmation.

Avoid screenshot-coordinate automation when Accessibility information is available.

7. VOICE ARCHITECTURE

Research:

* Wake-word detection.
* Voice activity detection.
* Speech-to-text.
* Text-to-speech.
* Audio session management.
* Interruption detection.
* Echo suppression.

Required future behaviour:

When JARVIS is speaking and the user says “JARVIS”:

1. Stop speaking immediately.
2. Respond: “Yes, Sir?”
3. Listen for the new command.
4. Execute the command.
5. Verify the result.
6. Respond naturally.

Investigate standalone JARVIS wake-word detection separately from “Hey JARVIS”.

8. MEMORY

Design a local SQLite-based memory system.

It should eventually store:

* Conversations.
* User-approved preferences.
* Projects.
* Tasks.
* Important information.
* Successful workflows.
* Corrections.
* Experience history.

Requirements:

* Local storage.
* Memory review.
* Editing.
* Deletion.
* Provenance.
* Timestamps.
* No automatic conversion of one-time commands into permanent preferences.

Do not introduce vector databases unless benchmarking shows a genuine benefit.

9. INTERFACE

Design a premium Iron Man-inspired interface using native SwiftUI initially.

Required states:

* Idle.
* Listening.
* Transcribing.
* Thinking.
* Planning.
* Executing.
* Verifying.
* Speaking.
* Interrupted.
* Awaiting confirmation.
* Offline/error.

Proposed screens:

* Dashboard.
* Chat.
* Mac Controls.
* Browser.
* Personal Assistant.
* Memory.
* Activity Log.
* Settings.

Investigate the HUD implementation in KofTwentyTwo/Jarvis, but do not automatically adopt its WebView and React Three Fiber stack.

Prioritise M1 performance.

10. PROJECT ORGANISATION

Prepare this proposed structure:

JARVIS-NEXT/
AGENTS.md
README.md
docs/
PRODUCT_SPEC.md
ARCHITECTURE.md
REPOSITORY_AUDIT.md
ROADMAP.md
SECURITY.md
DEPENDENCIES.md
MODEL_BENCHMARKS.md
DECISIONS/
JARVISNext.xcodeproj
Sources/
App/
Core/
Orchestration/
Planning/
Tools/
CapabilityRegistry/
Verification/
Safety/
AI/
Providers/
Ollama/
MLX/
Routing/
Voice/
ComputerControl/
Accessibility/
AppleScript/
Input/
Integrations/
Safari/
Calendar/
Reminders/
Mail/
Messaging/
Memory/
Interface/
Dashboard/
Chat/
HUD/
Settings/
Infrastructure/
Tests/
Unit/
Integration/
Hardware/
scripts/

Do not create empty placeholder files for every future feature. Introduce components when their implementation phase begins.

11. DEVELOPMENT ROADMAP

Prepare a detailed roadmap:

Phase 0: Preparation and repository audit.

Phase 1: Native SwiftUI application foundation.

Phase 2: Local AI provider and conversations.

Phase 3: AI orchestration and tool calling.

Phase 4: Hybrid local/cloud intelligence.

Phase 5: macOS computer control.

Phase 6: Advanced voice interaction.

Phase 7: Persistent local memory.

Phase 8: Safari and productivity integrations.

Phase 9: Futuristic HUD.

Phase 10: Proactive intelligence.

Phase 11: Testing, optimisation and packaging.

For each phase, specify:

* Features.
* Files/modules.
* Dependencies.
* Risks.
* Implementation order.
* Tests.
* Acceptance criteria.
* Estimated complexity.

12. IMPORTANT DEVELOPMENT RULES

The existing JARVIS project must not be modified.

Do not merge old source files automatically.

Do not install dependencies without approval.

Do not download large models without approval.

Do not create paid API dependencies.

Do not create source code before completing the preparation documents.

Do not claim anything has been compiled or tested unless it actually has.

Do not make assumptions about macOS 27 or Xcode compatibility. Verify the installed toolchain when access is available.

13. REQUIRED DELIVERABLES

Create a complete downloadable preparation package containing:

1. README_START_HERE.md
2. PRODUCT_SPEC.md
3. ARCHITECTURE.md
4. REPOSITORY_AUDIT.md
5. DEPENDENCIES.md
6. SECURITY.md
7. MODEL_BENCHMARKS.md
8. ROADMAP.md
9. ACCEPTANCE_CRITERIA.md
10. AGENTS.md
11. FIRST_IMPLEMENTATION_PLAN.md
12. FIRST_OPENCODE_PROMPT.md

Also create a clear visual architecture diagram.

Include:

* Repository URLs.
* Source references.
* Licence findings.
* Technical decisions.
* Outstanding questions.
* Known risks.
* Next steps for the developer.

Keep the documentation consistent across all files.

Do not create the actual application implementation yet.

14. FINAL RESPONSE

When finished:

1. Provide the downloadable ZIP.
2. List the contents.
3. Explain what has been researched.
4. Distinguish verified facts from recommendations and assumptions.
5. Explain how I should open the folder in OpenCode Desktop.
6. Give me the exact first prompt to use.
7. Tell me what to do next, step by step.

The final result must be a professional, organised preparation package ready for the first JARVIS NEXT development session.