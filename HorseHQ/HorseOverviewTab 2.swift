//
//  HorseOverviewTab.swift
//  HorseHQ
//
//  Swift 6 • iOS 17+
//
//  FIXES + POLISH
//  - Removes illegal `private extension URL: Identifiable` (caused your compile error)
//  - Avoids "Ambiguous use of Query(...)" by using plain @Query and filtering/sorting in memory
//  - Adds "Quick actions" launcher on Overview
//  - Better empty states, clearer status pills for due/expiry
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers
import QuickLook
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Overview

struct HorseOverviewTab: View {
    @Environment(\.modelContext) private var modelContext

    @Query private var allEvents: [EventItem]
    @Query private var allCare: [CareItem]
    @Query private var allHealth: [HealthRecord]
    @Query private var allRides: [RideLog]
    @Query private var allExpenses: [Expense]
    @Query private var allDocs: [DocumentItem]

    let horse: Horse

    private var currencyCode: String { Locale.current.currency?.identifier ?? "USD" }

    private var now: Date { .now }
    private var soon14: Date { Calendar.current.date(byAdding: .day, value: 14, to: now) ?? now }
    private var soon30: Date { Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now }

    private var horseEventsUpcoming: [EventItem] {
        allEvents
            .filter { $0.horse?.id == horse.id && $0.startDate >= now }
            .sorted { $0.startDate < $1.startDate }
    }

    private var horseCare: [CareItem] {
        allCare
            .filter { $0.horse?.id == horse.id }
            .sorted { ($0.nextDue ?? .distantFuture) < ($1.nextDue ?? .distantFuture) }
    }

    private var horseHealth: [HealthRecord] {
        allHealth
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }
    }

    private var horseRides: [RideLog] {
        allRides
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }
    }

    private var horseExpenses: [Expense] {
        allExpenses
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }
    }

    private var horseDocs: [DocumentItem] {
        allDocs
            .filter { $0.horse?.id == horse.id }
            .sorted { ($0.expiryDate ?? .distantFuture) < ($1.expiryDate ?? .distantFuture) }
    }

    private var nextEvents3: [EventItem] { Array(horseEventsUpcoming.prefix(3)) }

    private var dueCareSoon3: [CareItem] {
        horseCare
            .filter { ($0.nextDue ?? .distantFuture) <= soon14 }
            .prefix(3)
            .map { $0 }
    }

    private var docsExpiringSoon3: [DocumentItem] {
        horseDocs
            .filter { ($0.expiryDate ?? .distantFuture) <= soon30 }
            .prefix(3)
            .map { $0 }
    }

    private var monthSpend: Double {
        let startOfMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: now)) ?? now
        return horseExpenses
            .filter { $0.date >= startOfMonth }
            .reduce(0) { $0 + $1.amount }
    }

    private var lastRideDate: Date? { horseRides.first?.date }

    private var daysSinceLastRide: Int? {
        guard let d = lastRideDate else { return nil }
        return Calendar.current.dateComponents([.day], from: d, to: now).day
    }

    @State private var sheet: OverviewSheet?
    @State private var showAddCareFromOverview = false // (kept for clarity if you later want direct binding)

    enum OverviewSheet: Identifiable {
        case addCare, addHealth, addRide, addExpense, addDoc, addEvent
        var id: Int {
            switch self {
            case .addCare: return 1
            case .addHealth: return 2
            case .addRide: return 3
            case .addExpense: return 4
            case .addDoc: return 5
            case .addEvent: return 6
            }
        }
    }

    var body: some View {
        List {
            Section {
                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Overview").font(.headline)

                        HStack(spacing: 12) {
                            _StatChip(
                                title: "This month",
                                value: Text(monthSpend, format: .currency(code: currencyCode)),
                                systemImage: "creditcard"
                            )
                            _StatChip(
                                title: "Upcoming",
                                value: Text("\(horseEventsUpcoming.count)"),
                                systemImage: "calendar"
                            )
                        }

                        HStack(spacing: 12) {
                            _StatChip(
                                title: "Care items",
                                value: Text("\(horseCare.count)"),
                                systemImage: "cross.case"
                            )
                            _StatChip(
                                title: "Last ride",
                                value: Text(daysSinceLastRide.map { "\($0)d" } ?? "—"),
                                systemImage: "figure.equestrian.sports"
                            )
                        }

                        Divider().opacity(0.35)

                        Text("Quick actions")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            _QuickActionButton(title: "Add Care", systemImage: "cross.case.fill") { sheet = .addCare }
                            _QuickActionButton(title: "Add Event", systemImage: "calendar.badge.plus") { sheet = .addEvent }
                            _QuickActionButton(title: "Add Expense", systemImage: "dollarsign.circle.fill") { sheet = .addExpense }
                            _QuickActionButton(title: "Add Ride", systemImage: "figure.equestrian.sports") { sheet = .addRide }
                            _QuickActionButton(title: "Add Health", systemImage: "heart.text.square.fill") { sheet = .addHealth }
                            _QuickActionButton(title: "Add Doc", systemImage: "doc.badge.plus") { sheet = .addDoc }
                        }
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if !nextEvents3.isEmpty {
                Section("Next up") {
                    ForEach(nextEvents3) { ev in
                        GlassCardRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(ev.title).font(.headline)
                                Text("\(ev.type.displayName) • \(ev.startDate, style: .date)")
                                    .foregroundStyle(.secondary)
                                if !ev.location.isEmpty {
                                    Text(ev.location).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            } else {
                Section {
                    GlassCardRow {
                        ContentUnavailableView("No upcoming events",
                                               systemImage: "calendar.badge.exclamationmark",
                                               description: Text("Add lessons, horse shows, vet visits, farrier dates, and more."))
                    }
                }
            }

            if !dueCareSoon3.isEmpty {
                Section("Care due soon") {
                    ForEach(dueCareSoon3) { item in
                        GlassCardRow {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.title).font(.headline)
                                    Text(item.category.displayName).foregroundStyle(.secondary)

                                    if let d = item.nextDue {
                                        HStack(spacing: 10) {
                                            Text("Due \(d, style: .date)")
                                                .foregroundStyle(.secondary)
                                            _DuePill(due: d)
                                        }
                                    } else {
                                        StatusPill(text: "No schedule", style: .normal)
                                    }
                                }
                                Spacer()
                            }
                        }
                    }
                }
            }

            if !docsExpiringSoon3.isEmpty {
                Section("Docs expiring soon") {
                    ForEach(docsExpiringSoon3) { doc in
                        GlassCardRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(doc.title).font(.headline)
                                Text(doc.type).foregroundStyle(.secondary)

                                if let exp = doc.expiryDate {
                                    HStack(spacing: 10) {
                                        Text("Expires \(exp, style: .date)").foregroundStyle(.secondary)
                                        _ExpiryPill(expiry: exp)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .sheet(item: $sheet) { which in
            switch which {
            case .addCare: AddCareItemView(horse: horse)
            case .addEvent: AddHorseEventView(horse: horse)
            case .addExpense: AddExpenseView(horse: horse)
            case .addRide: AddRideView(horse: horse)
            case .addHealth: AddHealthRecordView(horse: horse)
            case .addDoc: AddDocumentView(horse: horse)
            }
        }
    }
}

// MARK: - Care

struct HorseCareTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query private var items: [CareItem]

    let horse: Horse
    @State private var showAdd = false
    @State private var filter: CareFilter = .all
    @State private var editingItem: CareItem?
    @State private var searchText = ""
    @State private var selection = Set<PersistentIdentifier>()

    private var filteredBase: [CareItem] {
        items
            .filter { $0.horse?.id == horse.id }
            .sorted { ($0.nextDue ?? .distantFuture) < ($1.nextDue ?? .distantFuture) }
    }

    private var filtered: [CareItem] {
        switch filter {
        case .all:
            return filteredBase
        case .overdue:
            return filteredBase.filter { ($0.nextDue ?? .distantFuture) < .now }
        case .dueSoon:
            let soon = Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now
            return filteredBase.filter { ($0.nextDue ?? .distantFuture) >= .now && ($0.nextDue ?? .distantFuture) <= soon }
        }
    }

    enum CareFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case overdue = "Overdue"
        case dueSoon = "Soon"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(CareFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filteredFiltered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No care items",
                            systemImage: "cross.case",
                            description: Text("Add recurring care like feed, supplements, farrier, and vet schedules.")
                        )
                    }
                }
            } else {
                Section("Care") {
                    ForEach(filteredFiltered) { item in
                        GlassCardRow {
                            CareItemRow(item: item, onDone: { markDone(item) })
                        }
                        .tag(item.persistentModelID)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button {
                                markDone(item)
                            } label: {
                                Label("Done", systemImage: "checkmark.circle.fill")
                            }
                            .tint(.green)

                            Button {
                                editingItem = item
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)

                            Button(role: .destructive) {
                                Task { await NotificationManager.shared.cancel(id: "care-\(item.id.uuidString)") }
                                modelContext.delete(item)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(.red)
                        }
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            let item = filteredFiltered[idx]
                            Task { await NotificationManager.shared.cancel(id: "care-\(item.id.uuidString)") }
                            modelContext.delete(item)
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search care")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Mark Done") { bulkMarkDone() }
                        .disabled(selection.isEmpty)
                    Spacer()
                    Button("Delete") { bulkDeleteCare() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddCareItemView(horse: horse) }
        .sheet(item: $editingItem) { item in
            AddCareItemView(horse: horse, item: item)
        }
    }

    private func markDone(_ item: CareItem) {
        let base = Date()
        item.lastCompleted = base
        item.nextDue = item.computeNextDue(from: base)

        Task { await NotificationManager.shared.upsertCare(item) }

        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }

    private var filteredFiltered: [CareItem] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return filtered }
        return filtered.filter { item in
            let haystack = [
                item.title,
                item.category.displayName,
                item.horse?.name ?? "",
                item.instructions,
                item.scheduleLabel
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    private func bulkMarkDone() {
        let itemsToMark = filteredFiltered.filter { selection.contains($0.persistentModelID) }
        for item in itemsToMark {
            markDone(item)
        }
        selection.removeAll()
    }

    private func bulkDeleteCare() {
        let itemsToDelete = filteredFiltered.filter { selection.contains($0.persistentModelID) }
        Task {
            for item in itemsToDelete {
                await NotificationManager.shared.cancel(id: "care-\(item.id.uuidString)")
                modelContext.delete(item)
            }
            await MainActor.run { selection.removeAll() }
        }
    }
}

private struct CareItemRow: View {
    let item: CareItem
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title).font(.headline)
                    Text(item.category.displayName)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button(action: onDone) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Mark done")
            }

            if let due = item.nextDue {
                HStack(spacing: 10) {
                    Text("Next: \(due, style: .date)")
                        .foregroundStyle(.secondary)
                    _DuePill(due: due)
                }
            } else {
                StatusPill(text: "No schedule", style: .normal)
            }

            if item.repeats {
                Text("Repeats every \(item.recurrenceInterval) \(item.recurrenceUnit.rawValue)\(item.recurrenceInterval == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !item.instructions.isEmpty {
                Text(item.instructions)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct AddCareItemView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @AppStorage("notif.default.care.enabled") private var defaultReminderEnabled: Bool = true
    @AppStorage("notif.default.care.offset") private var defaultReminderOffsetMinutes: Int = 30

    let horse: Horse
    private let itemToEdit: CareItem?

    @State private var title = ""
    @State private var category: CareCategory = .other
    @State private var instructions = ""
    @State private var hasDue = true
    @State private var nextDue = Date()
    @State private var scheduleLabel = ""

    // Recurrence
    @State private var repeats = true
    @State private var interval = 1
    @State private var unit: RecurrenceUnit = .week

    // Reminder
    @State private var reminderEnabled = false
    @State private var reminderOffsetMinutes = 0
    @State private var didLoad = false

    init(horse: Horse, item: CareItem? = nil) {
        self.horse = horse
        self.itemToEdit = item
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Care item") {
                        TextField("Title", text: $title)

                        Picker("Category", selection: $category) {
                            ForEach(CareCategory.allCases) { c in
                                Text(c.displayName).tag(c)
                            }
                        }

                        TextField("Schedule label (AM/PM/6pm)", text: $scheduleLabel)

                        Toggle("Has next due date", isOn: $hasDue)
                        if hasDue {
                            DatePicker("Next due", selection: $nextDue, displayedComponents: [.date, .hourAndMinute])
                        }
                    }

                    Section("Repeats") {
                        Toggle("Repeats", isOn: $repeats)
                        if repeats {
                            Stepper("Every \(interval) \(unit.rawValue)\(interval == 1 ? "" : "s")", value: $interval, in: 1...365)
                            Picker("Unit", selection: $unit) {
                                ForEach(RecurrenceUnit.allCases) { u in
                                    Text(u.rawValue.capitalized).tag(u)
                                }
                            }
                        }
                    }

                    Section("Reminder") {
                        Toggle("Notification reminder", isOn: $reminderEnabled)
                        if reminderEnabled {
                            Stepper("Minutes before: \(reminderOffsetMinutes)", value: $reminderOffsetMinutes, in: 0...1440, step: 5)
                        }
                    }

                    Section("Instructions") {
                        TextEditor(text: $instructions).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(itemToEdit == nil ? "Add Care" : "Edit Care")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { loadIfEditing() }
            }
        }
    }

    private func save() {
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalScheduleLabel = scheduleLabel.trimmingCharacters(in: .whitespacesAndNewlines)

        if let item = itemToEdit {
            item.title = finalTitle
            item.category = category
            item.instructions = instructions
            item.nextDue = hasDue ? nextDue : nil
            item.scheduleLabel = finalScheduleLabel
            item.repeats = repeats
            item.recurrenceInterval = interval
            item.recurrenceUnit = unit
            item.reminderEnabled = reminderEnabled
            item.reminderOffsetMinutes = reminderOffsetMinutes

            Task {
                await NotificationManager.shared.requestAuthorizationIfNeeded()
                if item.reminderEnabled, item.nextDue != nil {
                    await NotificationManager.shared.upsertCare(item)
                } else {
                    await NotificationManager.shared.cancel(id: "care-\(item.id.uuidString)")
                }
            }
        } else {
            let item = CareItem(
                title: finalTitle,
                category: category,
                instructions: instructions,
                nextDue: hasDue ? nextDue : nil,
                scheduleLabel: finalScheduleLabel,
                repeats: repeats,
                recurrenceInterval: interval,
                recurrenceUnit: unit,
                reminderEnabled: reminderEnabled,
                reminderOffsetMinutes: reminderOffsetMinutes,
                horse: horse
            )

            modelContext.insert(item)

            Task {
                await NotificationManager.shared.requestAuthorizationIfNeeded()
                await NotificationManager.shared.upsertCare(item)
            }
        }

        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let item = itemToEdit else {
            reminderEnabled = defaultReminderEnabled
            reminderOffsetMinutes = max(0, defaultReminderOffsetMinutes)
            return
        }
        title = item.title
        category = item.category
        instructions = item.instructions
        hasDue = item.nextDue != nil
        nextDue = item.nextDue ?? Date()
        scheduleLabel = item.scheduleLabel
        repeats = item.repeats
        interval = item.recurrenceInterval
        unit = item.recurrenceUnit
        reminderEnabled = item.reminderEnabled
        reminderOffsetMinutes = item.reminderOffsetMinutes
    }
}

// MARK: - Health

struct HorseHealthTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query private var items: [HealthRecord]

    let horse: Horse
    @State private var showAdd = false
    @State private var editingRecord: HealthRecord?
    @State private var searchText = ""
    @State private var filter: HealthFilter = .all
    @State private var selection = Set<PersistentIdentifier>()

    private var filtered: [HealthRecord] {
        let base = items
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }

        let byFilter: [HealthRecord]
        switch filter {
        case .all:
            byFilter = base
        case .last30:
            let start = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
            byFilter = base.filter { $0.date >= start }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return byFilter }
        return byFilter.filter { r in
            let haystack = [
                r.title,
                r.kind.rawValue,
                r.provider,
                r.details
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    enum HealthFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case last30 = "Last 30 days"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(HealthFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No health records",
                            systemImage: "heart.text.square",
                            description: Text("Track vet visits, vaccines, injuries, and notes.")
                        )
                    }
                }
            } else {
                ForEach(filtered) { r in
                    GlassCardRow {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(r.title).font(.headline)
                            Text("\(r.kind.rawValue.capitalized) • \(r.date, style: .date)")
                                .foregroundStyle(.secondary)
                            if !r.provider.isEmpty {
                                Text("Provider: \(r.provider)")
                                    .foregroundStyle(.secondary)
                            }
                            if !r.details.isEmpty {
                                Text(r.details)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .tag(r.persistentModelID)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            editingRecord = r
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)

                        Button(role: .destructive) {
                            modelContext.delete(r)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .onDelete { offsets in
                    for idx in offsets { modelContext.delete(filtered[idx]) }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search health")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Delete", systemImage: "trash") { bulkDeleteHealth() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddHealthRecordView(horse: horse) }
        .sheet(item: $editingRecord) { rec in
            AddHealthRecordView(horse: horse, record: rec)
        }
    }

    private func bulkDeleteHealth() {
        let toDelete = filtered.filter { selection.contains($0.persistentModelID) }
        for item in toDelete {
            modelContext.delete(item)
        }
        selection.removeAll()
    }
}

struct AddHealthRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let horse: Horse
    private let recordToEdit: HealthRecord?

    @State private var kind: HealthKind = .note
    @State private var date = Date()
    @State private var title = ""
    @State private var provider = ""
    @State private var details = ""
    @State private var didLoad = false

    init(horse: Horse, record: HealthRecord? = nil) {
        self.horse = horse
        self.recordToEdit = record
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Record") {
                        Picker("Kind", selection: $kind) {
                            ForEach(HealthKind.allCases) { k in
                                Text(k.rawValue.capitalized).tag(k)
                            }
                        }
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                        TextField("Title", text: $title)
                        TextField("Provider (optional)", text: $provider)
                    }
                    Section("Details") {
                        TextEditor(text: $details).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(recordToEdit == nil ? "Add Health" : "Edit Health")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { loadIfEditing() }
            }
        }
    }

    private func save() {
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalProvider = provider.trimmingCharacters(in: .whitespacesAndNewlines)

        if let rec = recordToEdit {
            rec.kind = kind
            rec.date = date
            rec.title = finalTitle
            rec.details = details
            rec.provider = finalProvider
        } else {
            let rec = HealthRecord(
                kind: kind,
                date: date,
                title: finalTitle,
                details: details,
                provider: finalProvider,
                horse: horse
            )
            modelContext.insert(rec)
        }
        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let rec = recordToEdit else { return }
        kind = rec.kind
        date = rec.date
        title = rec.title
        provider = rec.provider
        details = rec.details
    }
}

// MARK: - Rides

struct HorseRidesTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query private var items: [RideLog]

    let horse: Horse
    @State private var showAdd = false
    @State private var editingRide: RideLog?
    @State private var searchText = ""
    @State private var filter: RideFilter = .all
    @State private var selection = Set<PersistentIdentifier>()

    private var filtered: [RideLog] {
        let base = items
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }

        let byFilter: [RideLog]
        switch filter {
        case .all:
            byFilter = base
        case .last30:
            let start = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
            byFilter = base.filter { $0.date >= start }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return byFilter }
        return byFilter.filter { ride in
            let haystack = [
                ride.discipline,
                ride.notes
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    enum RideFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case last30 = "Last 30 days"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(RideFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No rides logged",
                            systemImage: "figure.equestrian.sports",
                            description: Text("Log rides, duration, intensity, and notes.")
                        )
                    }
                }
            } else {
                ForEach(filtered) { ride in
                    GlassCardRow {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(ride.discipline).font(.headline)
                            Text("\(ride.date, style: .date) • \(ride.durationMinutes) min • Intensity \(ride.intensity)/10")
                                .foregroundStyle(.secondary)
                            if !ride.notes.isEmpty {
                                Text(ride.notes).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .tag(ride.persistentModelID)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            editingRide = ride
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)

                        Button(role: .destructive) {
                            modelContext.delete(ride)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .onDelete { offsets in
                    for idx in offsets { modelContext.delete(filtered[idx]) }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search rides")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Delete", systemImage: "trash") { bulkDeleteRides() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddRideView(horse: horse) }
        .sheet(item: $editingRide) { ride in
            AddRideView(horse: horse, ride: ride)
        }
    }

    private func bulkDeleteRides() {
        let toDelete = filtered.filter { selection.contains($0.persistentModelID) }
        for item in toDelete {
            modelContext.delete(item)
        }
        selection.removeAll()
    }
}

struct AddRideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let horse: Horse
    private let rideToEdit: RideLog?

    @State private var date = Date()
    @State private var discipline = "Ride"
    @State private var duration = 30
    @State private var intensity = 5
    @State private var notes = ""
    @State private var didLoad = false

    init(horse: Horse, ride: RideLog? = nil) {
        self.horse = horse
        self.rideToEdit = ride
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Ride") {
                        DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        TextField("Discipline", text: $discipline)
                        Stepper("Duration: \(duration) min", value: $duration, in: 0...240, step: 5)
                        Stepper("Intensity: \(intensity)/10", value: $intensity, in: 1...10)
                    }
                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(rideToEdit == nil ? "Add Ride" : "Edit Ride")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(discipline.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { loadIfEditing() }
            }
        }
    }

    private func save() {
        let finalDiscipline = discipline.trimmingCharacters(in: .whitespacesAndNewlines)
        if let r = rideToEdit {
            r.date = date
            r.discipline = finalDiscipline
            r.durationMinutes = duration
            r.intensity = intensity
            r.notes = notes
        } else {
            let r = RideLog(
                date: date,
                discipline: finalDiscipline,
                durationMinutes: duration,
                intensity: intensity,
                notes: notes,
                horse: horse
            )
            modelContext.insert(r)
        }
        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let r = rideToEdit else { return }
        date = r.date
        discipline = r.discipline
        duration = r.durationMinutes
        intensity = r.intensity
        notes = r.notes
    }
}

// MARK: - Expenses

struct HorseExpensesTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query private var items: [Expense]

    let horse: Horse
    @State private var showAdd = false
    @State private var editingExpense: Expense?
    @State private var searchText = ""
    @State private var filter: ExpenseFilter = .last90
    @State private var selection = Set<PersistentIdentifier>()

    private var currencyCode: String { Locale.current.currency?.identifier ?? "USD" }

    private var filtered: [Expense] {
        let base = items
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }

        let byFilter: [Expense]
        switch filter {
        case .all:
            byFilter = base
        case .last90:
            let start = Calendar.current.date(byAdding: .day, value: -90, to: .now) ?? .now
            byFilter = base.filter { $0.date >= start }
        case .yearToDate:
            let start = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: .now)) ?? .now
            byFilter = base.filter { $0.date >= start }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return byFilter }
        return byFilter.filter { e in
            let haystack = [
                e.category.rawValue,
                e.vendor,
                e.notes
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    private var total30d: Double {
        let start = Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
        return filtered.filter { $0.date >= start }.reduce(0) { $0 + $1.amount }
    }

    private var totalYTD: Double {
        let start = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: .now)) ?? .now
        return filtered.filter { $0.date >= start }.reduce(0) { $0 + $1.amount }
    }

    enum ExpenseFilter: String, CaseIterable, Identifiable {
        case last90 = "Last 90 days"
        case yearToDate = "Year to date"
        case all = "All"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Spending").font(.headline)
                        LabeledContent("Last 30 days", value: total30d, format: .currency(code: currencyCode))
                        LabeledContent("Year to date", value: totalYTD, format: .currency(code: currencyCode))
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(ExpenseFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No expenses yet",
                            systemImage: "dollarsign.circle",
                            description: Text("Track board, feed, farrier, vet, tack, lessons, and travel.")
                        )
                    }
                }
            } else {
                Section("Entries") {
                    ForEach(filtered) { e in
                        GlassCardRow {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(e.category.rawValue.capitalized).font(.headline)
                                    Text(e.vendor.isEmpty ? "—" : e.vendor)
                                        .foregroundStyle(.secondary)
                                    Text(e.date, style: .date)
                                        .foregroundStyle(.secondary)
                                    if !e.notes.isEmpty {
                                        Text(e.notes).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text(e.amount, format: .currency(code: currencyCode))
                                    .font(.headline)
                            }
                        }
                        .tag(e.persistentModelID)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                editingExpense = e
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)

                            Button(role: .destructive) {
                                modelContext.delete(e)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    .onDelete { offsets in
                        for idx in offsets { modelContext.delete(filtered[idx]) }
                    }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search expenses")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Delete", systemImage: "trash") { bulkDeleteExpenses() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddExpenseView(horse: horse) }
        .sheet(item: $editingExpense) { expense in
            AddExpenseView(horse: horse, expense: expense)
        }
    }

    private func bulkDeleteExpenses() {
        let toDelete = filtered.filter { selection.contains($0.persistentModelID) }
        for item in toDelete {
            modelContext.delete(item)
        }
        selection.removeAll()
    }
}

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let horse: Horse
    private let expenseToEdit: Expense?
    private let presetCategory: ExpenseCategory?
    private let presetVendor: String?
    private let presetAmount: Double?
    private let presetNotes: String?

    @State private var date = Date()
    @State private var category: ExpenseCategory = .other
    @State private var vendor = ""
    @State private var amountText = ""
    @State private var notes = ""
    @State private var didLoad = false

    init(
        horse: Horse,
        expense: Expense? = nil,
        presetCategory: ExpenseCategory? = nil,
        presetVendor: String? = nil,
        presetAmount: Double? = nil,
        presetNotes: String? = nil
    ) {
        self.horse = horse
        self.expenseToEdit = expense
        self.presetCategory = presetCategory
        self.presetVendor = presetVendor
        self.presetAmount = presetAmount
        self.presetNotes = presetNotes
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Expense") {
                        DatePicker("Date", selection: $date, displayedComponents: .date)

                        Picker("Category", selection: $category) {
                            ForEach(ExpenseCategory.allCases) { c in
                                Text(c.displayName).tag(c)
                            }
                        }

                        TextField("Vendor", text: $vendor)
                        TextField("Amount", text: $amountText)
                            .keyboardType(.decimalPad)
                    }

                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(expenseToEdit == nil ? "Add Expense" : "Edit Expense")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(parsedAmount <= 0)
                    }
                }
                .onAppear { loadIfEditing() }
            }
        }
    }

    private var parsedAmount: Double {
        let raw = amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        if raw.isEmpty { return 0 }
        let normalized = raw.replacingOccurrences(of: ",", with: ".")
        return Double(normalized) ?? 0
    }

    private func save() {
        let finalVendor = vendor.trimmingCharacters(in: .whitespacesAndNewlines)
        if let e = expenseToEdit {
            e.date = date
            e.category = category
            e.vendor = finalVendor
            e.amount = parsedAmount
            e.notes = notes
        } else {
            let e = Expense(
                date: date,
                category: category,
                vendor: finalVendor,
                amount: parsedAmount,
                notes: notes,
                horse: horse
            )
            modelContext.insert(e)
        }
        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        if let e = expenseToEdit {
            date = e.date
            category = e.category
            vendor = e.vendor
            amountText = String(format: "%.2f", e.amount)
            notes = e.notes
            return
        }

        if let presetCategory {
            category = presetCategory
        }
        if let presetVendor {
            vendor = presetVendor
        }
        if let presetAmount {
            amountText = String(format: "%.2f", presetAmount)
        }
        if let presetNotes {
            notes = presetNotes
        }
    }
}

// MARK: - Docs (Viewer + Share + Expiry reminders)

struct HorseDocsTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.editMode) private var editMode
    @Query private var items: [DocumentItem]

    let horse: Horse
    @State private var showAdd = false
    @State private var editingDoc: DocumentItem?
    @State private var searchText = ""
    @State private var filter: DocsFilter = .expiringSoon
    @State private var selection = Set<PersistentIdentifier>()

    @State private var previewItem: _SheetURL?
    @State private var shareItem: _SheetURL?

    private var filtered: [DocumentItem] {
        let base = items
            .filter { $0.horse?.id == horse.id }
            .sorted { ($0.expiryDate ?? .distantFuture) < ($1.expiryDate ?? .distantFuture) }

        let byFilter: [DocumentItem]
        switch filter {
        case .all:
            byFilter = base
        case .expiringSoon:
            let soon = Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now
            byFilter = base.filter { ($0.expiryDate ?? .distantFuture) <= soon }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return byFilter }
        return byFilter.filter { doc in
            let haystack = [
                doc.title,
                doc.type,
                doc.notes
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    enum DocsFilter: String, CaseIterable, Identifiable {
        case expiringSoon = "Expiring soon"
        case all = "All"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(DocsFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No documents",
                            systemImage: "doc.text",
                            description: Text("Store Coggins, insurance, registration, vaccination records, and more.")
                        )
                    }
                }
            } else {
                ForEach(filtered) { doc in
                    GlassCardRow {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(doc.title).font(.headline)
                                    Text(doc.type).foregroundStyle(.secondary)

                                    if let exp = doc.expiryDate {
                                        HStack(spacing: 10) {
                                            Text("Expires \(exp, style: .date)")
                                                .foregroundStyle(.secondary)
                                            _ExpiryPill(expiry: exp)
                                        }
                                    }
                                }

                                Spacer()

                                HStack(spacing: 12) {
                                    Button { open(doc) } label: {
                                        Image(systemName: "eye")
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("View document")

                                    Button { share(doc) } label: {
                                        Image(systemName: "square.and.arrow.up")
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Share document")
                                }
                                .foregroundStyle(.secondary)
                            }

                            if !doc.notes.isEmpty {
                                Text(doc.notes).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .tag(doc.persistentModelID)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            editingDoc = doc
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)

                        Button(role: .destructive) {
                            Task { await NotificationManager.shared.cancel(id: "doc-\(doc.id.uuidString)") }
                            modelContext.delete(doc)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .onDelete { offsets in
                    for idx in offsets {
                        let doc = filtered[idx]
                        Task { await NotificationManager.shared.cancel(id: "doc-\(doc.id.uuidString)") }
                        modelContext.delete(doc)
                    }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search docs")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Delete", systemImage: "trash") { bulkDeleteDocs() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddDocumentView(horse: horse) }
        .sheet(item: $editingDoc) { doc in
            AddDocumentView(horse: horse, document: doc)
        }
        .sheet(item: $previewItem) { item in
            QuickLookPreview(url: item.url)
        }
        .sheet(item: $shareItem) { item in
            ShareSheet(items: [item.url])
        }
    }

    private func bulkDeleteDocs() {
        let toDelete = filtered.filter { selection.contains($0.persistentModelID) }
        Task {
            for doc in toDelete {
                await NotificationManager.shared.cancel(id: "doc-\(doc.id.uuidString)")
                modelContext.delete(doc)
            }
            await MainActor.run { selection.removeAll() }
        }
    }

    private func open(_ doc: DocumentItem) {
        do {
            let url = try FileStore.urlForStoredFilename(doc.storedFilename)
            previewItem = _SheetURL(url: url)
        } catch { /* ignore */ }
    }

    private func share(_ doc: DocumentItem) {
        do {
            let url = try FileStore.urlForStoredFilename(doc.storedFilename)
            shareItem = _SheetURL(url: url)
        } catch { /* ignore */ }
    }
}

struct AddDocumentView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let horse: Horse
    private let documentToEdit: DocumentItem?

    @State private var title = ""
    @State private var type = "Document"
    @State private var hasIssue = false
    @State private var issueDate = Date()
    @State private var hasExpiry = false
    @State private var expiryDate = Date()
    @State private var notes = ""
    @State private var existingFilename: String?
    @State private var didLoad = false

    // Doc reminder
    @State private var reminderEnabled = true
    @State private var leadDays = 7

    @State private var pickedURL: URL?
    @State private var showPicker = false
    @State private var pickerError: String?

    init(horse: Horse, document: DocumentItem? = nil) {
        self.horse = horse
        self.documentToEdit = document
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("File") {
                        if let existingFilename {
                            HStack {
                                Text("Current file")
                                Spacer()
                                Text(existingFilename)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }

                        Button { showPicker = true } label: {
                            HStack {
                                Text(existingFilename == nil ? "Select file" : "Replace file")
                                Spacer()
                                Text(pickedURL?.lastPathComponent ?? "None")
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }

                        if let pickerError {
                            Text(pickerError).foregroundStyle(.red)
                        }
                    }

                    Section("Metadata") {
                        TextField("Title", text: $title)
                        TextField("Type (Coggins, Insurance, Registration...)", text: $type)

                        Toggle("Has issue date", isOn: $hasIssue)
                        if hasIssue {
                            DatePicker("Issue", selection: $issueDate, displayedComponents: .date)
                        }

                        Toggle("Has expiry date", isOn: $hasExpiry)
                        if hasExpiry {
                            DatePicker("Expiry", selection: $expiryDate, displayedComponents: .date)
                        }
                    }

                    Section("Expiry reminder") {
                        Toggle("Notify before expiry", isOn: $reminderEnabled)
                        if reminderEnabled {
                            Stepper("Days before: \(leadDays)", value: $leadDays, in: 0...90)
                        }
                    }

                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(documentToEdit == nil ? "Add Document" : "Edit Document")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || (documentToEdit == nil && pickedURL == nil))
                    }
                }
                .onAppear { loadIfEditing() }
                .fileImporter(
                    isPresented: $showPicker,
                    allowedContentTypes: [.pdf, .image, .data],
                    allowsMultipleSelection: false
                ) { result in
                    do {
                        let urls = try result.get()
                        pickedURL = urls.first
                        pickerError = nil
                    } catch {
                        pickerError = "Could not pick file: \(error.localizedDescription)"
                    }
                }
            }
        }
    }

    private func save() {
        do {
            let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
            let finalType = type.trimmingCharacters(in: .whitespacesAndNewlines)
            let finalNotes = notes

            if let doc = documentToEdit {
                if let url = pickedURL {
                    let newFilename = try FileStore.copyIntoAppDocuments(from: url)
                    if let existing = existingFilename,
                       let oldURL = try? FileStore.urlForStoredFilename(existing),
                       FileManager.default.fileExists(atPath: oldURL.path) {
                        try? FileManager.default.removeItem(at: oldURL)
                    }
                    doc.storedFilename = newFilename
                }

                doc.title = finalTitle
                doc.type = finalType
                doc.issueDate = hasIssue ? issueDate : nil
                doc.expiryDate = hasExpiry ? expiryDate : nil
                doc.notes = finalNotes
                doc.reminderEnabled = reminderEnabled
                doc.reminderLeadDays = leadDays

                Task {
                    await NotificationManager.shared.requestAuthorizationIfNeeded()
                    if doc.reminderEnabled, doc.expiryDate != nil {
                        await NotificationManager.shared.upsertDoc(doc)
                    } else {
                        await NotificationManager.shared.cancel(id: "doc-\(doc.id.uuidString)")
                    }
                }
            } else {
                guard let url = pickedURL else { return }
                let filename = try FileStore.copyIntoAppDocuments(from: url)
                let doc = DocumentItem(
                    title: finalTitle,
                    type: finalType,
                    issueDate: hasIssue ? issueDate : nil,
                    expiryDate: hasExpiry ? expiryDate : nil,
                    storedFilename: filename,
                    notes: finalNotes,
                    reminderEnabled: reminderEnabled,
                    reminderLeadDays: leadDays,
                    horse: horse
                )
                modelContext.insert(doc)

                Task {
                    await NotificationManager.shared.requestAuthorizationIfNeeded()
                    await NotificationManager.shared.upsertDoc(doc)
                }
            }

            dismiss()
        } catch {
            pickerError = "Import failed: \(error.localizedDescription)"
        }
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let doc = documentToEdit else { return }
        title = doc.title
        type = doc.type
        hasIssue = doc.issueDate != nil
        issueDate = doc.issueDate ?? Date()
        hasExpiry = doc.expiryDate != nil
        expiryDate = doc.expiryDate ?? Date()
        notes = doc.notes
        reminderEnabled = doc.reminderEnabled
        leadDays = doc.reminderLeadDays
        existingFilename = doc.storedFilename
    }
}

// MARK: - Contacts

struct HorseContactsTab: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Environment(\.editMode) private var editMode
    @Query private var items: [Contact]

    let horse: Horse
    @State private var showAdd = false
    @State private var editingContact: Contact?
    @State private var searchText = ""
    @State private var filter: ContactFilter = .all
    @State private var selection = Set<PersistentIdentifier>()

    private var filtered: [Contact] {
        let base = items
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        let byFilter: [Contact]
        switch filter {
        case .all:
            byFilter = base
        case .withPhone:
            byFilter = base.filter { !$0.phone.isEmpty }
        case .withEmail:
            byFilter = base.filter { !$0.email.isEmpty }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return byFilter }
        return byFilter.filter { c in
            let haystack = [
                c.name,
                c.role,
                c.phone,
                c.email,
                c.notes
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }
    }

    enum ContactFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case withPhone = "With phone"
        case withEmail = "With email"
        var id: String { rawValue }
    }

    var body: some View {
        List(selection: $selection) {
            Section {
                GlassCard {
                    HStack {
                        Text("Filter").font(.headline)
                        Spacer()
                        Picker("Filter", selection: $filter) {
                            ForEach(ContactFilter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if filtered.isEmpty {
                Section {
                    GlassCardRow {
                        ContentUnavailableView(
                            "No contacts",
                            systemImage: "person.crop.circle.badge.plus",
                            description: Text("Add your vet, farrier, trainer, barn manager, and emergency contacts.")
                        )
                    }
                }
            } else {
                ForEach(filtered) { c in
                    GlassCardRow {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(c.name).font(.headline)

                            let line = [c.role, c.phone, c.email].filter { !$0.isEmpty }.joined(separator: " • ")
                            if !line.isEmpty {
                                Text(line).foregroundStyle(.secondary)
                            }

                            HStack(spacing: 10) {
                                if !c.phone.isEmpty, let tel = URL(string: "tel:\(c.phone.filter { $0.isNumber || $0 == "+" })") {
                                    Button {
                                        openURL(tel)
                                    } label: {
                                        Label("Call", systemImage: "phone.fill")
                                    }
                                    .buttonStyle(.bordered)
                                }

                                if !c.email.isEmpty, let mail = URL(string: "mailto:\(c.email)") {
                                    Button {
                                        openURL(mail)
                                    } label: {
                                        Label("Email", systemImage: "envelope.fill")
                                    }
                                    .buttonStyle(.bordered)
                                }
                            }
                            .font(.subheadline)

                            if !c.notes.isEmpty {
                                Text(c.notes).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .tag(c.persistentModelID)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button {
                            editingContact = c
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.blue)

                        Button(role: .destructive) {
                            modelContext.delete(c)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
                .onDelete { offsets in
                    for idx in offsets { modelContext.delete(filtered[idx]) }
                }
            }
        }
        .magicalListStyle()
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search contacts")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAdd = true } label: { Image(systemName: "plus") }
            }
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItemGroup(placement: .bottomBar) {
                if editMode?.wrappedValue == .active {
                    Button("Delete", systemImage: "trash") { bulkDeleteContacts() }
                        .disabled(selection.isEmpty)
                        .tint(.red)
                }
            }
        }
        .sheet(isPresented: $showAdd) { AddContactView(horse: horse) }
        .sheet(item: $editingContact) { contact in
            AddContactView(horse: horse, contact: contact)
        }
    }

    private func bulkDeleteContacts() {
        let toDelete = filtered.filter { selection.contains($0.persistentModelID) }
        for item in toDelete {
            modelContext.delete(item)
        }
        selection.removeAll()
    }
}

struct AddContactView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let horse: Horse
    private let contactToEdit: Contact?

    @State private var name = ""
    @State private var role = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var notes = ""
    @State private var didLoad = false

    init(horse: Horse, contact: Contact? = nil) {
        self.horse = horse
        self.contactToEdit = contact
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Contact") {
                        TextField("Name", text: $name)
                        TextField("Role (Vet, Farrier, Trainer...)", text: $role)
                        TextField("Phone", text: $phone)
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                    }
                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(contactToEdit == nil ? "Add Contact" : "Edit Contact")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { loadIfEditing() }
            }
        }
    }

    private func save() {
        let finalName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalRole = role.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        if let c = contactToEdit {
            c.name = finalName
            c.role = finalRole
            c.phone = finalPhone
            c.email = finalEmail
            c.notes = notes
        } else {
            let c = Contact(
                name: finalName,
                role: finalRole,
                phone: finalPhone,
                email: finalEmail,
                notes: notes,
                horse: horse
            )
            modelContext.insert(c)
        }
        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let c = contactToEdit else { return }
        name = c.name
        role = c.role
        phone = c.phone
        email = c.email
        notes = c.notes
    }
}

// MARK: - Add Event (Horse-scoped)

private struct AddHorseEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @AppStorage("notif.default.event.enabled") private var defaultReminderEnabled: Bool = true
    @AppStorage("notif.default.event.offset") private var defaultReminderOffsetMinutes: Int = 60

    let horse: Horse

    @State private var title = ""
    @State private var type: EventType = .other
    @State private var startDate = Date()
    @State private var hasEnd = false
    @State private var endDate = Date()
    @State private var location = ""
    @State private var notes = ""

    @State private var reminderEnabled = false
    @State private var reminderOffsetMinutes = 60
    @State private var didApplyDefaults = false

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Event") {
                        TextField("Title", text: $title)
                        Picker("Type", selection: $type) {
                            ForEach(EventType.allCases) { t in
                                Text(t.displayName).tag(t)
                            }
                        }
                        DatePicker("Start", selection: $startDate, displayedComponents: [.date, .hourAndMinute])
                        Toggle("Has end time", isOn: $hasEnd)
                        if hasEnd {
                            DatePicker("End", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
                        }
                        TextField("Location", text: $location)
                    }

                    Section("Reminder") {
                        Toggle("Notification reminder", isOn: $reminderEnabled)
                        if reminderEnabled {
                            Stepper("Minutes before: \(reminderOffsetMinutes)", value: $reminderOffsetMinutes, in: 0...1440, step: 15)
                        }
                    }

                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle("Add Event")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { applyDefaultReminderIfNeeded() }
                .onChange(of: type) { _, newValue in
                    if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        title = newValue.suggestedTitle
                    }
                }
            }
        }
    }

    private func save() {
        let ev = EventItem(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            type: type,
            startDate: startDate,
            endDate: hasEnd ? endDate : nil,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            notes: notes,
            reminderEnabled: reminderEnabled,
            reminderOffsetMinutes: reminderOffsetMinutes,
            horse: horse
        )
        modelContext.insert(ev)

        Task {
            await NotificationManager.shared.requestAuthorizationIfNeeded()
            await NotificationManager.shared.upsertEvent(ev)
        }

        dismiss()
    }

    private func applyDefaultReminderIfNeeded() {
        guard !didApplyDefaults else { return }
        didApplyDefaults = true
        reminderEnabled = defaultReminderEnabled
        reminderOffsetMinutes = max(0, defaultReminderOffsetMinutes)
    }
}

// MARK: - Shared row wrapper

private struct GlassCardRow<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        GlassCard { content }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}

// MARK: - QuickLook + Share (no URL Identifiable conformance needed)

private struct _SheetURL: Identifiable {
    let id = UUID()
    let url: URL
}

private struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let vc = QLPreviewController()
        vc.dataSource = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {
        context.coordinator.url = url
        uiViewController.reloadData()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(url: url)
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        var url: URL
        init(url: URL) { self.url = url }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            url as NSURL
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Small UI helpers

private struct _QuickActionButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.headline)
                Text(title)
                    .font(.subheadline)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
        }
        .buttonStyle(.bordered)
    }
}

private struct _StatChip: View {
    let title: String
    let value: Text
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                Text(title)
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            value
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct _DuePill: View {
    let due: Date

    var body: some View {
        let now = Date()
        let soon = Calendar.current.date(byAdding: .day, value: 2, to: now) ?? now

        if due < now {
            StatusPill(text: "Overdue", style: .overdue)
        } else if due <= soon {
            StatusPill(text: "Soon", style: .dueSoon)
        } else {
            StatusPill(text: "Scheduled", style: .normal)
        }
    }
}

private struct _ExpiryPill: View {
    let expiry: Date

    var body: some View {
        let now = Date()
        let soon = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now

        if expiry < now {
            StatusPill(text: "Expired", style: .overdue)
        } else if expiry <= soon {
            StatusPill(text: "Expiring", style: .dueSoon)
        } else {
            StatusPill(text: "Valid", style: .normal)
        }
    }
}
