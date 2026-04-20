//
//  Horse.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import Foundation
import SwiftData

@Model
final class Horse {
    var id: UUID
    var name: String
    var barnName: String
    var breed: String
    var sexRaw: String
    var isFavorite: Bool
    var dob: Date?
    var notes: String
    var photoData: Data?

    @Relationship(deleteRule: .cascade) var events: [EventItem] = []
    @Relationship(deleteRule: .cascade) var care: [CareItem] = []
    @Relationship(deleteRule: .cascade) var health: [HealthRecord] = []
    @Relationship(deleteRule: .cascade) var rides: [RideLog] = []
    @Relationship(deleteRule: .cascade) var expenses: [Expense] = []
    @Relationship(deleteRule: .cascade) var documents: [DocumentItem] = []
    @Relationship(deleteRule: .cascade) var contacts: [Contact] = []

    init(
        id: UUID = UUID(),
        name: String,
        barnName: String = "",
        breed: String = "",
        sex: HorseSex = .unknown,
        isFavorite: Bool = false,
        dob: Date? = nil,
        notes: String = "",
        photoData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.barnName = barnName
        self.breed = breed
        self.sexRaw = sex.rawValue
        self.isFavorite = isFavorite
        self.dob = dob
        self.notes = notes
        self.photoData = photoData
    }

    var sex: HorseSex {
        get { HorseSex(rawValue: sexRaw) ?? .unknown }
        set { sexRaw = newValue.rawValue }
    }
}

@Model
final class EventItem {
    var id: UUID
    var title: String
    var typeRaw: String
    var startDate: Date
    var endDate: Date
    var location: String
    var notes: String

    var reminderEnabled: Bool
    var reminderOffsetMinutes: Int

    var horse: Horse?

    init(
        id: UUID = UUID(),
        title: String,
        type: EventType = .other,
        startDate: Date,
        endDate: Date? = nil,
        location: String = "",
        notes: String = "",
        reminderEnabled: Bool = false,
        reminderOffsetMinutes: Int = 60,
        horse: Horse? = nil
    ) {
        self.id = id
        self.title = title
        self.typeRaw = type.rawValue
        self.startDate = startDate
        self.endDate = endDate ?? startDate
        self.location = location
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderOffsetMinutes = max(0, reminderOffsetMinutes)
        self.horse = horse
    }

    var type: EventType {
        get { EventType(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }
}

@Model
final class CareItem {
    var id: UUID
    var title: String
    var categoryRaw: String
    var instructions: String
    var scheduleLabel: String

    var nextDue: Date?
    var lastCompleted: Date?

    var repeats: Bool
    var recurrenceInterval: Int
    var recurrenceUnitRaw: String

    var reminderEnabled: Bool
    var reminderOffsetMinutes: Int

    var horse: Horse?

    init(
        id: UUID = UUID(),
        title: String,
        category: CareCategory = .other,
        instructions: String = "",
        nextDue: Date? = nil,
        scheduleLabel: String = "",
        repeats: Bool = false,
        recurrenceInterval: Int = 1,
        recurrenceUnit: RecurrenceUnit = .week,
        reminderEnabled: Bool = false,
        reminderOffsetMinutes: Int = 0,
        horse: Horse? = nil
    ) {
        self.id = id
        self.title = title
        self.categoryRaw = category.rawValue
        self.instructions = instructions
        self.nextDue = nextDue
        self.scheduleLabel = scheduleLabel

        self.repeats = repeats
        self.recurrenceInterval = max(1, recurrenceInterval)
        self.recurrenceUnitRaw = recurrenceUnit.rawValue

        self.reminderEnabled = reminderEnabled
        self.reminderOffsetMinutes = max(0, reminderOffsetMinutes)

        self.horse = horse
    }

    var category: CareCategory {
        get { CareCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var recurrenceUnit: RecurrenceUnit {
        get { RecurrenceUnit(rawValue: recurrenceUnitRaw) ?? .week }
        set { recurrenceUnitRaw = newValue.rawValue }
    }

    func computeNextDue(from base: Date) -> Date? {
        guard repeats else { return nil }
        return Calendar.current.date(byAdding: recurrenceUnit.calendarComponent,
                                     value: max(1, recurrenceInterval),
                                     to: base)
    }
}

@Model
final class HealthRecord {
    var id: UUID
    var kindRaw: String
    var date: Date
    var title: String
    var details: String
    var provider: String
    var horse: Horse?

    init(
        id: UUID = UUID(),
        kind: HealthKind = .note,
        date: Date = .now,
        title: String,
        details: String = "",
        provider: String = "",
        horse: Horse? = nil
    ) {
        self.id = id
        self.kindRaw = kind.rawValue
        self.date = date
        self.title = title
        self.details = details
        self.provider = provider
        self.horse = horse
    }

    var kind: HealthKind {
        get { HealthKind(rawValue: kindRaw) ?? .note }
        set { kindRaw = newValue.rawValue }
    }
}

@Model
final class RideLog {
    var id: UUID
    var date: Date
    var discipline: String
    var durationMinutes: Int
    var intensity: Int
    var notes: String
    var horse: Horse?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        discipline: String = "Ride",
        durationMinutes: Int = 30,
        intensity: Int = 5,
        notes: String = "",
        horse: Horse? = nil
    ) {
        self.id = id
        self.date = date
        self.discipline = discipline
        self.durationMinutes = durationMinutes
        self.intensity = max(1, min(10, intensity))
        self.notes = notes
        self.horse = horse
    }
}

@Model
final class Expense {
    var id: UUID
    var date: Date
    var categoryRaw: String
    var vendor: String
    var amount: Double
    var notes: String
    var horse: Horse?

    init(
        id: UUID = UUID(),
        date: Date = .now,
        category: ExpenseCategory = .other,
        vendor: String = "",
        amount: Double,
        notes: String = "",
        horse: Horse? = nil
    ) {
        self.id = id
        self.date = date
        self.categoryRaw = category.rawValue
        self.vendor = vendor
        self.amount = amount
        self.notes = notes
        self.horse = horse
    }

    var category: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}

@Model
final class DocumentItem {
    var id: UUID
    var title: String
    var type: String
    var issueDate: Date?
    var expiryDate: Date?
    var storedFilename: String
    var notes: String

    var reminderEnabled: Bool
    var reminderLeadDays: Int

    var horse: Horse?

    init(
        id: UUID = UUID(),
        title: String,
        type: String = "Document",
        issueDate: Date? = nil,
        expiryDate: Date? = nil,
        storedFilename: String,
        notes: String = "",
        reminderEnabled: Bool = true,
        reminderLeadDays: Int = 7,
        horse: Horse? = nil
    ) {
        self.id = id
        self.title = title
        self.type = type
        self.issueDate = issueDate
        self.expiryDate = expiryDate
        self.storedFilename = storedFilename
        self.notes = notes
        self.reminderEnabled = reminderEnabled
        self.reminderLeadDays = max(0, reminderLeadDays)
        self.horse = horse
    }
}

@Model
final class Contact {
    var id: UUID
    var name: String
    var role: String
    var phone: String
    var email: String
    var notes: String
    var horse: Horse?

    init(
        id: UUID = UUID(),
        name: String,
        role: String = "",
        phone: String = "",
        email: String = "",
        notes: String = "",
        horse: Horse? = nil
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.phone = phone
        self.email = email
        self.notes = notes
        self.horse = horse
    }
}
