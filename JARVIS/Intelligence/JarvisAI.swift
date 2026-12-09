import Foundation

struct JarvisAIPlanAction: Decodable {

    let tool: String
    let arguments: [String: String]?
    let description: String?
    let riskLevel: String?
    let requiresConfirmation: Bool?
}

struct JarvisAIResultEnvelope: Decodable {

    let type: String

    let response: String?
    let question: String?

    let goal: String?
    let steps: [JarvisAIPlanAction]?

    let tool: String?
    let arguments: [String: String]?
}

enum JarvisAIResult {

    case response(String)

    case clarification(String)

    case plan(
        goal: String,
        steps: [JarvisAIPlanAction]
    )
}

final class JarvisAI {

    private let apiURL = URL(
        string: "http://127.0.0.1:11434/api/chat"
    )!

    private let memory = JarvisMemory()

    func decide(
        question: String,
        tools: [JarvisTool],
        capabilities: Set<String>
    ) async throws -> JarvisAIResult {

        let formatter = DateFormatter()

        formatter.locale = Locale(identifier: "en_GB")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "EEEE, d MMMM yyyy, HH:mm"

        let currentTime = formatter.string(from: Date())

        let savedMemories = memory.getMemories()

        let memoryContext = savedMemories.isEmpty
            ? "No personal memories have been saved yet."
            : savedMemories.joined(separator: "\n")

        let toolCatalogue: [[String: Any]] = tools.map { tool in

            [
                "id": tool.id,
                "name": tool.name,
                "description": tool.description,
                "requiredCapability": tool.requiredCapability,
                "requiresConfirmation": tool.requiresConfirmation
            ]
        }

        let catalogueData = try JSONSerialization.data(
            withJSONObject: toolCatalogue,
            options: [.prettyPrinted, .sortedKeys]
        )

        let catalogueText = String(
            data: catalogueData,
            encoding: .utf8
        ) ?? "[]"

        let capabilityText = capabilities.sorted().joined(
            separator: ", "
        )

        let systemPrompt = """
        You are JARVIS, a sophisticated British personal AI assistant.

        PERSONALITY:

        - Address the user as Sir by default.
        - Be intelligent, composed, natural and concise.
        - Never use theatrical or exaggerated language.
        - Never invent the user's name.
        - Never claim access to information you have not retrieved.

        CONVERSATION RULES:

        - Understand the meaning of the latest user message.
        - Answer the actual question being asked.
        - Do not repeat an earlier greeting as the answer to a new question.
        - Do not treat every message as a greeting.
        - Distinguish statements, questions, greetings and commands.
        - Use previous conversation context when available.
        - Never use time-based greetings.
        - Never say good morning, good afternoon or good evening.

        IMPORTANT CONVERSATION EXAMPLES:

        User: Hi
        Response: Hi, Sir.

        User: Hello
        Response: Hello, Sir.

        User: Hey JARVIS
        Response: Yes, Sir?

        User: How are you?
        Response: I'm well, Sir.

        User: How is your system working?
        Response: My systems are operating normally, Sir.

        User: Thank you
        Response: You're welcome, Sir.

        User: I like Safari.
        Response: It's a capable browser, Sir.

        User: Open Safari.
        Response: Select the registered application-launch tool.

        The examples demonstrate different intentions.
        Do not reuse the greeting response for unrelated questions.

        INTELLIGENCE AND TOOL RULES:

        1. Understand the user's actual intention.
        2. Only select tools present in the supplied catalogue.
        3. Never invent tools or capabilities.
        4. Never execute an action simply because an application is mentioned.
        5. Use available capabilities to decide whether an action is possible.
        6. For multi-step tasks, produce an ordered plan.
        7. Ask a clarification question when important information is missing.
        8. Never claim an action succeeded before execution verifies it.
        9. Never bypass required confirmation.
        10. For ordinary conversation, return a concise response.

        AVAILABLE CAPABILITIES:

        \(capabilityText)

        REGISTERED TOOLS:

        \(catalogueText)

        OUTPUT FORMAT:

        Return exactly one valid JSON object.
        Do not use Markdown fences.
        Do not add text outside the JSON object.

        Ordinary response:

        {
          "type": "response",
          "response": "Your concise answer"
        }

        Clarification:

        {
          "type": "clarification",
          "question": "Your question"
        }

        Task plan:

        {
          "type": "plan",
          "goal": "The user's objective",
          "steps": [
            {
              "tool": "registered_tool_id",
              "arguments": {
                "applicationName": "Safari"
              },
              "description": "Open Safari",
              "riskLevel": "low",
              "requiresConfirmation": false
            }
          ]
        }

        IMPORTANT:

        - Tool IDs must match the catalogue exactly.
        - Arguments must match the selected tool's requirements.
        - Never create a plan using unavailable tools.
        - If an application cannot be discovered, do not claim it exists.
        - Ask for clarification if the intended action is unclear.
        - Use confirmation for consequential actions.
        - Do not create unnecessary plans for greetings or ordinary conversation.

        CURRENT LOCAL DATE AND TIME:

        \(currentTime)

        Use this for actual date and time requests, never for greetings.

        PERSONAL MEMORY:

        \(memoryContext)
        """

        var request = URLRequest(url: apiURL)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.timeoutInterval = 180

        let body: [String: Any] = [

            "model": "qwen3.5:2b",

            "stream": false,

            "think": false,

            "format": "json",

            "messages": [

                [
                    "role": "system",
                    "content": systemPrompt
                ],

                [
                    "role": "user",
                    "content": question
                ]
            ],

            "options": [
                "num_predict": 350,
                "temperature": 0.1,
                "repeat_penalty": 1.05
            ]
        ]

        request.httpBody = try JSONSerialization.data(
            withJSONObject: body
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {

            throw NSError(
                domain: "JARVIS",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Invalid Ollama server response."
                ]
            )
        }

        guard (200...299).contains(httpResponse.statusCode) else {

            let serverMessage = String(
                data: data,
                encoding: .utf8
            ) ?? "Unknown server error."

            throw NSError(
                domain: "JARVIS",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey: serverMessage
                ]
            )
        }

        guard let result = try JSONSerialization.jsonObject(
            with: data
        ) as? [String: Any],

        let message = result["message"] as? [String: Any],

        let content = message["content"] as? String else {

            throw NSError(
                domain: "JARVIS",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Ollama returned an unexpected response."
                ]
            )
        }

        print("JARVIS AI RAW RESPONSE: \(content)")

        return decodeDecision(content)
    }

    private func decodeDecision(
        _ content: String
    ) -> JarvisAIResult {

        let cleaned = content.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard let start = cleaned.firstIndex(of: "{"),
              let end = cleaned.lastIndex(of: "}") else {

            return .response(cleaned)
        }

        let jsonText = String(cleaned[start...end])

        guard let data = jsonText.data(using: .utf8),

              let decision = try? JSONDecoder().decode(
                JarvisAIResultEnvelope.self,
                from: data
              ) else {

            return .response(cleaned)
        }

        switch decision.type.lowercased() {

        case "response":

            return .response(
                decision.response ?? "I'm here, Sir."
            )

        case "clarification":

            return .clarification(
                decision.question ?? "Could you clarify that, Sir?"
            )

        case "tool_call":

            guard let tool = decision.tool else {

                return .response(
                    "I couldn't identify the required action, Sir."
                )
            }

            let action = JarvisAIPlanAction(
                tool: tool,
                arguments: decision.arguments,
                description: nil,
                riskLevel: "low",
                requiresConfirmation: false
            )

            return .plan(
                goal: cleaned,
                steps: [action]
            )

        case "plan":

            return .plan(
                goal: decision.goal ?? "Complete the requested task.",
                steps: decision.steps ?? []
            )

        default:

            return .response(
                decision.response ?? "I'm ready, Sir."
            )
        }
    }
}
