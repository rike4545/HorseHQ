import Foundation

// Keep ALL enums here to avoid duplicates across files.

enum HorseSex: String, CaseIterable, Codable, Identifiable {
    case gelding, mare, stallion, unknown
    var id: String { rawValue }
}

enum EventType: String, CaseIterable, Codable, Identifiable {
    case vet, farrier, training, lesson, show, travel, other
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .vet: return NSLocalizedString("Vet", comment: "Event type")
        case .farrier: return NSLocalizedString("Farrier", comment: "Event type")
        case .training: return NSLocalizedString("Training", comment: "Event type")
        case .lesson: return NSLocalizedString("Lesson", comment: "Event type")
        case .show: return NSLocalizedString("Horse Show", comment: "Event type")
        case .travel: return NSLocalizedString("Travel", comment: "Event type")
        case .other: return NSLocalizedString("Other", comment: "Event type")
        }
    }

    var suggestedTitle: String {
        switch self {
        case .lesson: return NSLocalizedString("Lesson", comment: "Default event title")
        case .show: return NSLocalizedString("Horse Show", comment: "Default event title")
        case .vet: return NSLocalizedString("Vet Visit", comment: "Default event title")
        case .farrier: return NSLocalizedString("Farrier Visit", comment: "Default event title")
        case .training: return NSLocalizedString("Training Session", comment: "Default event title")
        case .travel: return NSLocalizedString("Travel", comment: "Default event title")
        case .other: return NSLocalizedString("Event", comment: "Default event title")
        }
    }
}

enum CareCategory: String, CaseIterable, Codable, Identifiable {
    case feed, supplement, medication, turnout, blanketing, lessonPrep, checklist, other
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .feed: return NSLocalizedString("Feed", comment: "Care category")
        case .supplement: return NSLocalizedString("Supplement", comment: "Care category")
        case .medication: return NSLocalizedString("Medication", comment: "Care category")
        case .turnout: return NSLocalizedString("Turnout", comment: "Care category")
        case .blanketing: return NSLocalizedString("Blanketing", comment: "Care category")
        case .lessonPrep: return NSLocalizedString("Lesson Prep", comment: "Care category")
        case .checklist: return NSLocalizedString("Checklist", comment: "Care category")
        case .other: return NSLocalizedString("Other", comment: "Care category")
        }
    }
}

enum HealthKind: String, CaseIterable, Codable, Identifiable {
    case vaccine, deworming, dental, injury, vitals, lab, note
    var id: String { rawValue }
}

enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case board, vet, farrier, feed, tack, insurance, travel, other
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .board: return NSLocalizedString("Boarding", comment: "Expense category")
        case .vet: return NSLocalizedString("Vet", comment: "Expense category")
        case .farrier: return NSLocalizedString("Farrier", comment: "Expense category")
        case .feed: return NSLocalizedString("Feed", comment: "Expense category")
        case .tack: return NSLocalizedString("Tack", comment: "Expense category")
        case .insurance: return NSLocalizedString("Insurance", comment: "Expense category")
        case .travel: return NSLocalizedString("Travel", comment: "Expense category")
        case .other: return NSLocalizedString("Other", comment: "Expense category")
        }
    }
}

enum RecurrenceUnit: String, CaseIterable, Codable, Identifiable {
    case day, week, month, year
    var id: String { rawValue }

    var calendarComponent: Calendar.Component {
        switch self {
        case .day: return .day
        case .week: return .weekOfYear
        case .month: return .month
        case .year: return .year
        }
    }
}
