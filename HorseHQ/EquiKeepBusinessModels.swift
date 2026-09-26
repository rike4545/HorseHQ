import Foundation
import SwiftData

enum CareHistoryCategory: String, CaseIterable, Identifiable, Codable {
    case farrier = "Farrier"
    case vaccine = "Vaccination"
    case coggins = "Coggins"
    case medication = "Medication"
    case injection = "Injection"
    case dental = "Dental"
    case feed = "Feed"
    case veterinary = "Veterinary"
    case other = "Other"

    var id: String { rawValue }
}

enum BillingCadence: String, CaseIterable, Identifiable, Codable {
    case weekly = "Weekly"
    case monthly = "Monthly"
    case quarterly = "Quarterly"
    case yearly = "Yearly"

    var id: String { rawValue }

    func nextDate(after date: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date) ?? date
        case .yearly:
            return calendar.date(byAdding: .year, value: 1, to: date) ?? date
        }
    }
}

@Model
final class CareHistoryEntry {
    var id: UUID
    var horseName: String
    var categoryRaw: String
    var performedDate: Date
    var nextDueDate: Date?
    var provider: String
    var details: String
    var lotOrReference: String
    var attachmentName: String

    init(
        id: UUID = UUID(),
        horseName: String,
        category: CareHistoryCategory,
        performedDate: Date = .now,
        nextDueDate: Date? = nil,
        provider: String = "",
        details: String = "",
        lotOrReference: String = "",
        attachmentName: String = ""
    ) {
        self.id = id
        self.horseName = horseName
        self.categoryRaw = category.rawValue
        self.performedDate = performedDate
        self.nextDueDate = nextDueDate
        self.provider = provider
        self.details = details
        self.lotOrReference = lotOrReference
        self.attachmentName = attachmentName
    }

    var category: CareHistoryCategory {
        get { CareHistoryCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}

@Model
final class BillingRule {
    var id: UUID
    var clientName: String
    var horseName: String
    var title: String
    var amount: Double
    var cadenceRaw: String
    var nextRunDate: Date
    var isActive: Bool
    var locationName: String
    var notes: String

    init(
        id: UUID = UUID(),
        clientName: String,
        horseName: String = "",
        title: String,
        amount: Double,
        cadence: BillingCadence = .monthly,
        nextRunDate: Date = .now,
        isActive: Bool = true,
        locationName: String = "",
        notes: String = ""
    ) {
        self.id = id
        self.clientName = clientName
        self.horseName = horseName
        self.title = title
        self.amount = amount
        self.cadenceRaw = cadence.rawValue
        self.nextRunDate = nextRunDate
        self.isActive = isActive
        self.locationName = locationName
        self.notes = notes
    }

    var cadence: BillingCadence {
        get { BillingCadence(rawValue: cadenceRaw) ?? .monthly }
        set { cadenceRaw = newValue.rawValue }
    }
}

@Model
final class BarnLocation {
    var id: UUID
    var name: String
    var address: String
    var notes: String
    var isPrimary: Bool

    init(id: UUID = UUID(), name: String, address: String = "", notes: String = "", isPrimary: Bool = false) {
        self.id = id
        self.name = name
        self.address = address
        self.notes = notes
        self.isPrimary = isPrimary
    }
}

@Model
final class CollaborationNote {
    var id: UUID
    var title: String
    var body: String
    var relatedType: String
    var relatedName: String
    var author: String
    var createdAt: Date
    var isPinned: Bool

    init(
        id: UUID = UUID(),
        title: String,
        body: String = "",
        relatedType: String = "Barn",
        relatedName: String = "",
        author: String = "",
        createdAt: Date = .now,
        isPinned: Bool = false
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.relatedType = relatedType
        self.relatedName = relatedName
        self.author = author
        self.createdAt = createdAt
        self.isPinned = isPinned
    }
}

@MainActor
enum EquiKeepBillingEngine {
    static func runDueRules(
        rules: [BillingRule],
        in context: ModelContext,
        now: Date = .now
    ) -> Int {
        var generated = 0

        for rule in rules where rule.isActive && rule.nextRunDate <= now {
            let invoice = InvoiceRecord(
                clientName: rule.clientName,
                horseName: rule.horseName,
                title: rule.title,
                amount: rule.amount,
                issuedDate: now,
                dueDate: Calendar.current.date(byAdding: .day, value: 15, to: now) ?? now,
                notes: rule.notes
            )
            context.insert(invoice)
            generated += 1

            repeat {
                rule.nextRunDate = rule.cadence.nextDate(after: rule.nextRunDate)
            } while rule.nextRunDate <= now
        }

        if context.hasChanges {
            try? context.save()
        }
        return generated
    }
}


@Model
final class HorseClientLink {
    var id: UUID
    var horseName: String
    var clientName: String

    init(id: UUID = UUID(), horseName: String, clientName: String) {
        self.id = id
        self.horseName = horseName
        self.clientName = clientName
    }
}

@Model
final class ServiceRate {
    var id: UUID
    var eventTypeRaw: String
    var title: String
    var amount: Double
    var isActive: Bool

    init(id: UUID = UUID(), eventTypeRaw: String, title: String, amount: Double, isActive: Bool = true) {
        self.id = id
        self.eventTypeRaw = eventTypeRaw
        self.title = title
        self.amount = amount
        self.isActive = isActive
    }
}

@Model
final class BilledEventMarker {
    var id: UUID
    var eventID: UUID
    var invoiceID: UUID
    var billedAt: Date

    init(id: UUID = UUID(), eventID: UUID, invoiceID: UUID, billedAt: Date = .now) {
        self.id = id
        self.eventID = eventID
        self.invoiceID = invoiceID
        self.billedAt = billedAt
    }
}

@MainActor
enum EquiKeepCalendarBillingEngine {
    static func generateInvoices(
        events: [EventItem],
        links: [HorseClientLink],
        rates: [ServiceRate],
        billedMarkers: [BilledEventMarker],
        in context: ModelContext,
        through now: Date = .now
    ) -> Int {
        let alreadyBilled = Set(billedMarkers.map(\.eventID))
        var generated = 0

        for event in events where event.startDate <= now && !alreadyBilled.contains(event.id) {
            guard let horseName = event.horse?.name, !horseName.isEmpty else { continue }
            guard let link = links.first(where: { $0.horseName.caseInsensitiveCompare(horseName) == .orderedSame }) else { continue }
            guard let rate = rates.first(where: {
                $0.isActive && $0.eventTypeRaw.caseInsensitiveCompare(event.typeRaw) == .orderedSame
            }) else { continue }

            let invoice = InvoiceRecord(
                clientName: link.clientName,
                horseName: horseName,
                title: rate.title.isEmpty ? event.title : rate.title,
                amount: rate.amount,
                issuedDate: now,
                dueDate: Calendar.current.date(byAdding: .day, value: 15, to: now) ?? now,
                notes: "Generated from scheduled event: \(event.title)"
            )
            context.insert(invoice)
            context.insert(BilledEventMarker(eventID: event.id, invoiceID: invoice.id, billedAt: now))
            generated += 1
        }

        if context.hasChanges {
            try? context.save()
        }
        return generated
    }
}
