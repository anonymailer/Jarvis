import SwiftUI
import AppKit

struct ChatMessage: Identifiable {

    let id = UUID()
    let text: String
    let isUser: Bool
}

@MainActor
struct ContentView: View {

    // MARK: - Managers

    @StateObject private var ollama = OllamaManager()

    @StateObject private var wakeWord = WakeWordManager()

    @StateObject private var jarvisSpeech = JarvisSpeech()

    @StateObject private var capabilityManager =
        JarvisCapabilityManager()

    @StateObject private var clarification =
        JarvisClarification()

    @State private var jarvisAI = JarvisAI()

    @State private var jarvisVoice = JarvisVoice()

    @State private var planner = JarvisPlanner()

    @State private var toolRouter = JarvisToolRouter()

    private var macControl: JarvisMacControl {
        JarvisMacControl(
            capabilityManager: capabilityManager
        )
    }

    // MARK: - Settings

    @State private var wakeWordEnabled = false

    @State private var conversationActive = false

    @State private var autoSpeak = true

    @State private var isStartingAI = false

    @State private var approvedToolIDs: Set<String> = []

    @State private var pendingConfirmationToolID: String?

    // MARK: - Chat

    @State private var inputText = ""

    @State private var messages: [ChatMessage] = []

    @State private var isThinking = false

    // MARK: - Interface

    var body: some View {

        ZStack {

            Color(
                red: 0.015,
                green: 0.025,
                blue: 0.06
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                // HEADER

                VStack(spacing: 6) {

                    Text("J.A.R.V.I.S")
                        .font(.system(size: 34, weight: .light))
                        .tracking(9)
                        .foregroundColor(.cyan)

                    Text("JUST A RATHER VERY INTELLIGENT SYSTEM")
                        .font(.system(size: 9))
                        .tracking(3)
                        .foregroundColor(.gray)

                    Text("SYSTEM ONLINE")
                        .font(.system(size: 11, weight: .medium))
                        .tracking(3)
                        .foregroundColor(.green)
                }
                .padding(.top, 20)

                // CENTRAL AI CORE

                ZStack {

                    Circle()
                        .fill(Color.cyan.opacity(0.06))
                        .frame(width: 170, height: 170)
                        .blur(radius: 15)

                    Circle()
                        .stroke(Color.cyan.opacity(0.25), lineWidth: 2)
                        .frame(width: 145, height: 145)

                    Circle()
                        .stroke(Color.cyan.opacity(0.5), lineWidth: 1)
                        .frame(width: 115, height: 115)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    .white,
                                    .cyan,
                                    .blue.opacity(0.5),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 2,
                                endRadius: 60
                            )
                        )
                        .frame(width: 85, height: 85)
                        .shadow(color: .cyan, radius: 25)
                }
                .padding(.vertical, 5)

                // STATUS

                Text(ollama.status)
                    .font(.system(size: 11, weight: .medium))
                    .tracking(2)
                    .foregroundColor(
                        ollama.isRunning ? .green : .orange
                    )

                Text(capabilityManager.discoveryStatus)
                    .font(.system(size: 10))
                    .tracking(1)
                    .foregroundColor(.cyan)

                Text(wakeWord.status)
                    .font(.system(size: 10))
                    .tracking(1)
                    .foregroundColor(.cyan)

                Text(jarvisSpeech.status)
                    .font(.system(size: 10))
                    .tracking(1)
                    .foregroundColor(
                        jarvisSpeech.isListening ? .green : .gray
                    )

                // CONTROL PANEL

                VStack(spacing: 14) {

                    Toggle(
                        "AI ENGINE",
                        isOn: Binding(
                            get: {
                                ollama.isRunning || isStartingAI
                            },
                            set: { enabled in

                                if enabled {
                                    startAI()
                                } else {

                                    conversationActive = false

                                    jarvisSpeech.stopListening()

                                    jarvisVoice.stop()

                                    ollama.stop()
                                }
                            }
                        )
                    )
                    .tint(.cyan)

                    Toggle(
                        "WAKE WORD LISTENING",
                        isOn: $wakeWordEnabled
                    )
                    .tint(.cyan)

                    Toggle(
                        "AUTO SPEAK",
                        isOn: $autoSpeak
                    )
                    .tint(.cyan)
                }
                .padding(18)
                .background(Color.white.opacity(0.04))
                .cornerRadius(12)
                .padding(.horizontal, 25)

                // CHAT AREA

                VStack(alignment: .leading, spacing: 10) {

                    Text("COMMUNICATION INTERFACE")
                        .font(.system(size: 10, weight: .medium))
                        .tracking(2)
                        .foregroundColor(.cyan)

                    ScrollView {

                        VStack(alignment: .leading, spacing: 12) {

                            if messages.isEmpty {

                                Text(
                                    "At your service, Sir. How may I assist you?"
                                )
                                .foregroundColor(.gray)
                                .font(.system(size: 14))
                                .padding(.vertical, 10)
                            }

                            ForEach(messages) { message in

                                HStack {

                                    if message.isUser {
                                        Spacer()
                                    }

                                    Text(message.text)
                                        .font(.system(size: 13))
                                        .foregroundColor(
                                            message.isUser ? .white : .cyan
                                        )
                                        .padding(12)
                                        .background(
                                            message.isUser
                                            ? Color.blue.opacity(0.25)
                                            : Color.cyan.opacity(0.08)
                                        )
                                        .cornerRadius(10)

                                    if !message.isUser {
                                        Spacer()
                                    }
                                }
                            }

                            if isThinking {

                                Text("JARVIS IS THINKING...")
                                    .font(.system(size: 11))
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                    .frame(minHeight: 100)
                }
                .padding(.horizontal, 22)

                // MESSAGE INPUT

                HStack(spacing: 10) {

                    TextField(
                        "Speak to JARVIS...",
                        text: $inputText
                    )
                    .textFieldStyle(.plain)
                    .padding(12)
                    .background(Color.white.opacity(0.07))
                    .cornerRadius(8)
                    .onSubmit {
                        sendMessage()
                    }

                    Button(action: {
                        sendMessage()
                    }) {

                        Text("SEND")
                            .font(.system(size: 12, weight: .bold))
                            .tracking(1)
                            .foregroundColor(.black)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(Color.cyan)
                            .cornerRadius(8)
                    }
                    .disabled(!ollama.isRunning || isThinking)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 20)
            }
        }

        // INITIAL SETUP

        .onAppear {

            capabilityManager.discoverCapabilities()

            registerTools()

            wakeWord.onWakeWord = {

                wakeWordEnabled = false

                conversationActive = true

                NSApp.activate(ignoringOtherApps: true)

                Task {
                    await startAIAndListen()
                }
            }

            jarvisSpeech.onCommand = { command in
                sendMessage(command)
            }

            jarvisVoice.onFinished = {

                guard conversationActive,
                      ollama.isRunning else {
                    return
                }

                Task {

                    try? await Task.sleep(
                        for: .milliseconds(500)
                    )

                    guard conversationActive,
                          ollama.isRunning else {
                        return
                    }

                    await jarvisSpeech.startListening()
                }
            }
        }

        // WAKE WORD SWITCH

        .onChange(of: wakeWordEnabled) { enabled in

            Task {

                if enabled {

                    conversationActive = false

                    await wakeWord.start()

                } else {

                    wakeWord.stop()
                }
            }
        }

        .frame(minWidth: 600, minHeight: 850)
    }

    // MARK: - Register Tools

    private func registerTools() {

        let controller = macControl

        toolRouter.register(
            JarvisTool(
                id: "open_application",
                name: "Open Application",
                description: """
                Launch an installed Mac application by its discovered name.
                """,
                requiredCapability: "application_launch",
                requiresConfirmation: false
            )
        ) { arguments in

            guard let applicationName =
                    arguments["applicationName"] else {

                return .failure(
                    "The application name was not provided."
                )
            }

            return await controller.openApplication(
                named: applicationName
            )
        }
    }

    // MARK: - Start AI

    private func startAI() {

        guard !ollama.isRunning && !isStartingAI else {
            return
        }

        isStartingAI = true

        Task {

            capabilityManager.discoverCapabilities()

            await ollama.start()

            isStartingAI = false
        }
    }

    // MARK: - Start AI and Listen

    private func startAIAndListen() async {

        if !ollama.isRunning {

            isStartingAI = true

            await ollama.start()

            isStartingAI = false
        }

        guard ollama.isRunning else {

            conversationActive = false

            messages.append(
                ChatMessage(
                    text: "I could not start my local intelligence engine, Sir.",
                    isUser: false
                )
            )

            return
        }

        capabilityManager.discoverCapabilities()

        await jarvisSpeech.startListening()
    }

    // MARK: - Resume Conversation

    private func resumeConversation() {

        guard conversationActive,
              ollama.isRunning else {
            return
        }

        Task {

            try? await Task.sleep(
                for: .milliseconds(500)
            )

            guard conversationActive,
                  ollama.isRunning else {
                return
            }

            await jarvisSpeech.startListening()
        }
    }

    // MARK: - Send Message

    private func sendMessage(_ spokenCommand: String? = nil) {

        let question = (
            spokenCommand ?? inputText
        )
        .trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !question.isEmpty,
              ollama.isRunning,
              !isThinking else {
            return
        }

        // GOODBYE COMMANDS

        let lowerQuestion = question.lowercased()

        if lowerQuestion == "goodbye jarvis"
            || lowerQuestion == "stop listening"
            || lowerQuestion == "that's all jarvis" {

            conversationActive = false

            jarvisSpeech.stopListening()

            messages.append(
                ChatMessage(
                    text: question,
                    isUser: true
                )
            )

            let farewell =
                "Very good, Sir. I shall await your next instruction."

            messages.append(
                ChatMessage(
                    text: farewell,
                    isUser: false
                )
            )

            if autoSpeak {
                jarvisVoice.speak(farewell)
            }

            inputText = ""

            return
        }

        // CLARIFICATION CONTEXT

        var effectiveQuestion = question

        if let pending = clarification.receiveAnswer(question) {

            if let pendingID = pendingConfirmationToolID {

                let approval = [
                    "yes",
                    "yes sir",
                    "approved",
                    "approve",
                    "go ahead",
                    "proceed",
                    "certainly"
                ]

                if approval.contains(lowerQuestion) {
                    approvedToolIDs.insert(pendingID)
                }

                pendingConfirmationToolID = nil
            }

            effectiveQuestion = """
            Original request:
            \(pending.originalRequest)

            JARVIS asked:
            \(pending.question)

            User's answer:
            \(pending.answer)

            Continue the original task using this clarification.
            Do not repeat the same clarification question unnecessarily.
            """
        }

        jarvisSpeech.stopListening()

        messages.append(
            ChatMessage(
                text: question,
                isUser: true
            )
        )

        inputText = ""

        isThinking = true

        Task {

            do {

                capabilityManager.refreshRunningApplications()

                let decision = try await jarvisAI.decide(
                    question: effectiveQuestion,
                    tools: toolRouter.availableTools(),
                    capabilities: capabilityManager.availableCapabilities
                )

                let finalAnswer: String

                switch decision {

                case .response(let response):

                    finalAnswer = response

                case .clarification(let question):

                    clarification.ask(
                        question: question,
                        originalRequest: effectiveQuestion
                    )

                    finalAnswer = question

                case .plan(let goal, let steps):

                    finalAnswer = await executePlan(
                        goal: goal,
                        actions: steps
                    )
                }

                messages.append(
                    ChatMessage(
                        text: finalAnswer,
                        isUser: false
                    )
                )

                isThinking = false

                if autoSpeak {

                    jarvisVoice.speak(finalAnswer)

                } else {

                    resumeConversation()
                }

            } catch {

                let errorMessage =
                    "I cannot reach my local intelligence engine, Sir."

                messages.append(
                    ChatMessage(
                        text: errorMessage,
                        isUser: false
                    )
                )

                print("JARVIS AI ERROR: \(error)")

                isThinking = false

                if autoSpeak {

                    jarvisVoice.speak(errorMessage)

                } else {

                    resumeConversation()
                }
            }
        }
    }

    // MARK: - Execute AI Plan

    private func executePlan(
        goal: String,
        actions: [JarvisAIPlanAction]
    ) async -> String {

        guard !actions.isEmpty else {
            return "I couldn't create a valid action plan, Sir."
        }

        var steps: [JarvisPlanStep] = []

        for action in actions {

            guard let tool = toolRouter.findTool(
                id: action.tool
            ) else {

                return """
                I cannot perform this task because the requested tool is unavailable, Sir.
                """
            }

            let risk = JarvisRiskLevel(
                rawValue: action.riskLevel ?? "low"
            ) ?? .low

            let step = JarvisPlanStep(
                description: action.description ?? tool.description,
                toolID: action.tool,
                arguments: action.arguments ?? [:],
                requiredCapability: tool.requiredCapability,
                riskLevel: risk,
                requiresConfirmation:
                    action.requiresConfirmation ??
                    tool.requiresConfirmation
            )

            steps.append(step)
        }

        var plan = planner.createPlan(
            goal: goal,
            steps: steps
        )

        guard planner.validatePlan(plan) else {
            return "I couldn't validate the requested action plan, Sir."
        }

        var results: [String] = []

        for _ in 0..<plan.steps.count {

            guard let step = planner.prepareNextStep(
                in: &plan
            ) else {
                break
            }

            let confirmed = approvedToolIDs.contains(step.toolID)

            if step.requiresConfirmation && confirmed {

                _ = planner.confirmStep(
                    in: &plan,
                    stepID: step.id,
                    approved: true
                )
            }

            let result = await toolRouter.execute(
                id: step.toolID,
                arguments: step.arguments,
                availableCapabilities: capabilityManager.availableCapabilities,
                confirmed: confirmed
            )

            approvedToolIDs.remove(step.toolID)

            switch result {

            case .completed(let message):

                _ = planner.completeStep(
                    in: &plan,
                    stepID: step.id
                )

                results.append(message)

            case .failed(let message):

                _ = planner.failStep(
                    in: &plan,
                    stepID: step.id
                )

                results.append(
                    "The action failed: \(message)"
                )

                return results.joined(separator: "\n")

            case .unavailable(let message):

                _ = planner.failStep(
                    in: &plan,
                    stepID: step.id
                )

                results.append(message)

                return results.joined(separator: "\n")

            case .confirmationRequired(let tool):

                clarification.ask(
                    question: "May I proceed with \(tool.name), Sir?",
                    originalRequest: goal
                )

                pendingConfirmationToolID = tool.id

                return "I need your confirmation before proceeding with \(tool.name), Sir."

            case .ready:

                results.append(
                    "The action was not executed."
                )

                return results.joined(separator: "\n")
            }
        }

        if plan.isCompleted {

            return results.joined(separator: "\n")
        }

        if results.isEmpty {
            return "I couldn't complete the requested task, Sir."
        }

        return results.joined(separator: "\n")
    }
}
