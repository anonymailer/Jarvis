import Foundation

struct JarvisTool: Identifiable {

    let id: String
    let name: String
    let description: String

    let requiredCapability: String
    let requiresConfirmation: Bool
}

enum JarvisToolExecutionResult {
    case success(String)
    case failure(String)
}

enum JarvisToolResult {
    case ready(JarvisTool)
    case confirmationRequired(JarvisTool)
    case unavailable(String)
    case completed(String)
    case failed(String)
}

@MainActor
final class JarvisToolRouter {

    typealias ToolHandler =
        @MainActor ([String: String]) async -> JarvisToolExecutionResult

    private struct RegisteredTool {

        let tool: JarvisTool
        let handler: ToolHandler
    }

    private var registeredTools: [String: RegisteredTool] = [:]

    func register(
        _ tool: JarvisTool,
        handler: @escaping ToolHandler
    ) {

        registeredTools[tool.id] = RegisteredTool(
            tool: tool,
            handler: handler
        )
    }

    func unregister(id: String) {
        registeredTools.removeValue(forKey: id)
    }

    func availableTools() -> [JarvisTool] {

        registeredTools.values
            .map { $0.tool }
            .sorted { $0.name < $1.name }
    }

    func findTool(id: String) -> JarvisTool? {
        registeredTools[id]?.tool
    }

    func validateExecution(
        id: String,
        availableCapabilities: Set<String>,
        confirmed: Bool = false
    ) -> JarvisToolResult {

        guard let registered = registeredTools[id] else {
            return .unavailable("This tool is not registered.")
        }

        let tool = registered.tool

        guard availableCapabilities.contains(
            tool.requiredCapability
        ) else {
            return .unavailable(
                "The required capability is unavailable."
            )
        }

        if tool.requiresConfirmation && !confirmed {
            return .confirmationRequired(tool)
        }

        return .ready(tool)
    }

    func execute(
        id: String,
        arguments: [String: String],
        availableCapabilities: Set<String>,
        confirmed: Bool = false
    ) async -> JarvisToolResult {

        let validation = validateExecution(
            id: id,
            availableCapabilities: availableCapabilities,
            confirmed: confirmed
        )

        switch validation {

        case .unavailable(let reason):
            return .unavailable(reason)

        case .confirmationRequired(let tool):
            return .confirmationRequired(tool)

        case .ready(let tool):

            guard let registered = registeredTools[tool.id] else {
                return .unavailable("Tool registration disappeared.")
            }

            let result = await registered.handler(arguments)

            switch result {

            case .success(let message):
                return .completed(message)

            case .failure(let message):
                return .failed(message)
            }

        case .completed(let message):
            return .completed(message)

        case .failed(let message):
            return .failed(message)
        }
    }
    }
