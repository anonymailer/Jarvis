import Foundation
import Combine

struct JarvisPendingQuestion: Identifiable {

    let id: UUID
    let originalRequest: String
    let question: String
    let createdAt: Date

    init(
        originalRequest: String,
        question: String
    ) {

        self.id = UUID()
        self.originalRequest = originalRequest
        self.question = question
        self.createdAt = Date()
    }
}

struct JarvisClarificationAnswer {

    let originalRequest: String
    let question: String
    let answer: String
}

@MainActor
final class JarvisClarification: ObservableObject {

    @Published private(set) var pendingQuestion: JarvisPendingQuestion?

    var isWaitingForAnswer: Bool {
        pendingQuestion != nil
    }

    func ask(
        question: String,
        originalRequest: String
    ) {

        pendingQuestion = JarvisPendingQuestion(
            originalRequest: originalRequest,
            question: question
        )
    }

    func receiveAnswer(
        _ answer: String
    ) -> JarvisClarificationAnswer? {

        guard let pending = pendingQuestion else {
            return nil
        }

        let cleanedAnswer = answer.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanedAnswer.isEmpty else {
            return nil
        }

        let result = JarvisClarificationAnswer(
            originalRequest: pending.originalRequest,
            question: pending.question,
            answer: cleanedAnswer
        )

        pendingQuestion = nil

        return result
    }

    func cancel() {
        pendingQuestion = nil
    }
}
