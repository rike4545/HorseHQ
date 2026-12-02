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

struct EquiKeepAssistantResult: Sendable {
    let text: String?
    let status: String
    let usedGenerativeModel: Bool
}

enum EquiKeepFoundationAssistant {
    private static let instructions = """
    You are EquiKeep Assistant, a concise equestrian barn-management assistant.
    Answer only from the barn data supplied by EquiKeep.
    Never invent medical, billing, scheduling, client, staff, or horse facts.
    If the requested fact is not present, say EquiKeep does not have that information yet.
    For veterinary or medication questions, summarize recorded information but do not diagnose or prescribe.
    Prefer short, actionable answers.
    """

    static func currentStatus() -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let onDevice = SystemLanguageModel.default
            switch onDevice.availability {
            case .available:
                return "Apple Intelligence on-device model ready"
            case .unavailable(let reason):
                if #available(iOS 27.0, *) {
                    let cloud = PrivateCloudComputeLanguageModel()
                    if cloud.isAvailable {
                        return "Private Cloud Compute model ready"
                    }
                }
                return availabilityMessage(reason)
            }
        }
        #endif
        return "Generative AI is unavailable on this OS/device"
    }

    static func answer(question: String, snapshot: EquiKeepAssistantSnapshot) async -> EquiKeepAssistantResult {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let prompt = """
            Barn data:
            \(snapshot.promptContext)

            User question:
            \(question)
            """

            let onDevice = SystemLanguageModel.default
            switch onDevice.availability {
            case .available:
                do {
                    let session = LanguageModelSession(model: onDevice, instructions: instructions)
                    let response = try await session.respond(to: prompt)
                    return EquiKeepAssistantResult(
                        text: response.content,
                        status: "Answered with Apple Intelligence on-device",
                        usedGenerativeModel: true
                    )
                } catch {
                    // On iOS 27, try PCC if the on-device request itself fails.
                    if #available(iOS 27.0, *) {
                        let pccResult = await answerWithPrivateCloudCompute(prompt: prompt)
                        if pccResult.usedGenerativeModel {
                            return pccResult
                        }
                    }

                    return EquiKeepAssistantResult(
                        text: nil,
                        status: "Apple Intelligence request failed: \(error.localizedDescription)",
                        usedGenerativeModel: false
                    )
                }

            case .unavailable(let reason):
                if #available(iOS 27.0, *) {
                    let pccResult = await answerWithPrivateCloudCompute(prompt: prompt)
                    if pccResult.usedGenerativeModel {
                        return pccResult
                    }

                    return EquiKeepAssistantResult(
                        text: nil,
                        status: "\(availabilityMessage(reason)) • \(pccResult.status)",
                        usedGenerativeModel: false
                    )
                }

                return EquiKeepAssistantResult(
                    text: nil,
                    status: availabilityMessage(reason),
                    usedGenerativeModel: false
                )
            }
        }
        #endif

        return EquiKeepAssistantResult(
            text: nil,
            status: "Generative AI is unavailable on this OS/device",
            usedGenerativeModel: false
        )
    }

    #if canImport(FoundationModels)
    @available(iOS 27.0, *)
    private static func answerWithPrivateCloudCompute(prompt: String) async -> EquiKeepAssistantResult {
        let model = PrivateCloudComputeLanguageModel()

        guard model.isAvailable else {
            return EquiKeepAssistantResult(
                text: nil,
                status: "Private Cloud Compute is unavailable: \(String(describing: model.availability))",
                usedGenerativeModel: false
            )
        }

        do {
            let session = LanguageModelSession(model: model, instructions: instructions)
            let response = try await session.respond(to: prompt)
            return EquiKeepAssistantResult(
                text: response.content,
                status: "Answered with Apple Private Cloud Compute",
                usedGenerativeModel: true
            )
        } catch {
            return EquiKeepAssistantResult(
                text: nil,
                status: "Private Cloud Compute request failed: \(error.localizedDescription)",
                usedGenerativeModel: false
            )
        }
    }

    @available(iOS 26.0, *)
    private static func availabilityMessage(_ reason: SystemLanguageModel.Availability.UnavailableReason) -> String {
        switch reason {
        case .appleIntelligenceNotEnabled:
            return "Apple Intelligence is turned off. Enable it in Settings to use generative answers."
        case .deviceNotEligible:
            return "This device does not support Apple Intelligence. EquiKeep will use its local barn-data assistant."
        case .modelNotReady:
            return "Apple Intelligence models are not ready yet. They may still be downloading."
        @unknown default:
            return "Apple Intelligence is currently unavailable."
        }
    }
    #endif
}
