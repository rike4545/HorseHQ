import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

struct EquiKeepAssistantSnapshot: Sendable {
    let horses: [String]
    let todayEvents: [String]
    let upcomingCare: [String]
    let careHistory: [String]
    let unpaidInvoices: [String]
    let recurringBilling: [String]
    let collaborationNotes: [String]

    var promptContext: String {
        """
        HORSES
        \(horses.prefix(30).joined(separator: "\n"))

        TODAY'S SCHEDULE
        \(todayEvents.prefix(30).joined(separator: "\n"))

        UPCOMING CARE
        \(upcomingCare.prefix(30).joined(separator: "\n"))

        CARE HISTORY
        \(careHistory.prefix(40).joined(separator: "\n"))

        UNPAID INVOICES
        \(unpaidInvoices.prefix(30).joined(separator: "\n"))

        RECURRING BILLING
        \(recurringBilling.prefix(30).joined(separator: "\n"))

        COLLABORATION NOTES
        \(collaborationNotes.prefix(30).joined(separator: "\n"))
        """
    }
}

enum EquiKeepFoundationAssistant {
    static func answer(question: String, snapshot: EquiKeepAssistantSnapshot) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let model = SystemLanguageModel.default
            guard case .available = model.availability else {
                return nil
            }

            do {
                let session = LanguageModelSession(
                    model: model,
                    instructions: """
                    You are EquiKeep Assistant, a concise equestrian barn-management assistant.
                    Answer only from the barn data provided by the app.
                    Never invent medical, billing, scheduling, client, staff, or horse facts.
                    If the requested fact is not present, say that EquiKeep does not have that information yet.
                    For veterinary or medication questions, summarize recorded information but do not diagnose or prescribe.
                    Prefer short, actionable answers.
                    """
                )

                let response = try await session.respond(
                    to: """
                    Barn data:
                    \(snapshot.promptContext)

                    User question:
                    \(question)
                    """
                )
                return response.content
            } catch {
                return nil
            }
        }
        #endif

        return nil
    }
}
