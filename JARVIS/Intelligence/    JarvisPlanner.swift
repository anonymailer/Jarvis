import Foundation

enum JarvisStepStatus: String, Codable {
    case pending
    case running
    case completed
    case failed
    case waitingForConfirmation
}

enum JarvisRiskLevel: String, Codable {
    case low
    case medium
    case high
}

struct JarvisPlanStep: Identifiable, Codable {

    var id = UUID()

    var description: String
    var toolID: String
    var arguments: [String: String]

    var requiredCapability: String
    var riskLevel: JarvisRiskLevel

    var requiresConfirmation: Bool
    var status: JarvisStepStatus = .pending
}

struct JarvisPlan: Identifiable, Codable {

    var id = UUID()

    var goal: String
    var steps: [JarvisPlanStep]
    var createdAt = Date()

    var isCompleted: Bool {
        !steps.isEmpty &&
        steps.allSatisfy { $0.status == .completed }
    }

    var hasFailedSteps: Bool {
        steps.contains { $0.status == .failed }
    }
}

final class JarvisPlanner {

    func createPlan(
        goal: String,
        steps: [JarvisPlanStep]
    ) -> JarvisPlan {

        JarvisPlan(
            goal: goal,
            steps: steps
        )
    }

    func validatePlan(_ plan: JarvisPlan) -> Bool {

        !plan.goal.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
        &&
        !plan.steps.isEmpty
        &&
        plan.steps.allSatisfy {
            !$0.description.isEmpty &&
            !$0.toolID.isEmpty &&
            !$0.requiredCapability.isEmpty
        }
    }

    func prepareNextStep(
        in plan: inout JarvisPlan
    ) -> JarvisPlanStep? {

        guard let index = plan.steps.firstIndex(
            where: { $0.status == .pending }
        ) else {
            return nil
        }

        if plan.steps[index].requiresConfirmation {
            plan.steps[index].status = .waitingForConfirmation
        } else {
            plan.steps[index].status = .running
        }

        return plan.steps[index]
    }

    func confirmStep(
        in plan: inout JarvisPlan,
        stepID: UUID,
        approved: Bool
    ) -> Bool {

        guard let index = plan.steps.firstIndex(where: {
            $0.id == stepID &&
            $0.status == .waitingForConfirmation
        }) else {
            return false
        }

        plan.steps[index].status = approved ? .running : .failed

        return true
    }

    func completeStep(
        in plan: inout JarvisPlan,
        stepID: UUID
    ) -> Bool {

        updateStatus(
            in: &plan,
            stepID: stepID,
            status: .completed,
            expectedStatus: .running
        )
    }

    func failStep(
        in plan: inout JarvisPlan,
        stepID: UUID
    ) -> Bool {

        updateStatus(
            in: &plan,
            stepID: stepID,
            status: .failed,
            expectedStatus: .running
        )
    }

    private func updateStatus(
        in plan: inout JarvisPlan,
        stepID: UUID,
        status: JarvisStepStatus,
        expectedStatus: JarvisStepStatus
    ) -> Bool {

        guard let index = plan.steps.firstIndex(where: {
            $0.id == stepID &&
            $0.status == expectedStatus
        }) else {
            return false
        }

        plan.steps[index].status = status

        return true
    }
}
