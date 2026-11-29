import SwiftUI
import SwiftData
import Foundation
import PhotosUI
#if canImport(Vision)
import Vision
#endif
#if canImport(UIKit)
import UIKit
#endif

struct BarnWhiteboardView: View {
    @AppStorage("owner.whiteboard.tasks.v1") private var tasksStorage = "[]"
    @State private var tasks: [BarnWhiteboardTask] = []
    @State private var showAdd = false

    private var completedCount: Int {
        tasks.filter(\.isDone).count
    }

    var body: some View {
        List {
            Section("Progress") {
                Text("\(completedCount)/\(tasks.count) complete")
                    .font(.headline)
                Text("Drag tasks to reprioritize your daily and weekly barn board.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Priority board") {
                if tasks.isEmpty {
                    ContentUnavailableView(
                        "No whiteboard tasks yet",
                        systemImage: "square.text.square",
                        description: Text("Add daily and weekly tasks, then drag them into priority order.")
                    )
                } else {
                    ForEach($tasks) { $task in
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle(isOn: $task.isDone) {
                                Text(task.title)
                                    .font(.headline)
                            }
                            .toggleStyle(.switch)

                            HStack {
                                StatusPill(
                                    text: task.scope.title,
                                    style: task.scope == .daily ? .dueSoon : .normal
                                )
                                if !task.note.isEmpty {
                                    Text(task.note)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onMove { source, destination in
                        tasks.move(fromOffsets: source, toOffset: destination)
                    }
                    .onDelete { offsets in
                        tasks.remove(atOffsets: offsets)
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Barn Whiteboard")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                EditButton()
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            BarnWhiteboardEditor { newTask in
                tasks.insert(newTask, at: 0)
            }
        }
        .onAppear {
            tasks = decodeStorage(tasksStorage, as: [BarnWhiteboardTask].self, fallback: [])
        }
        .onChange(of: tasks) { _, newValue in
            tasksStorage = encodeStorage(newValue) ?? "[]"
        }
    }
}

private enum BarnWhiteboardScope: String, CaseIterable, Identifiable, Codable {
    case daily
    case weekly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        }
    }
}

private struct BarnWhiteboardTask: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var scopeRaw: String
    var note: String = ""
    var isDone: Bool = false

    var scope: BarnWhiteboardScope {
        get { BarnWhiteboardScope(rawValue: scopeRaw) ?? .daily }
        set { scopeRaw = newValue.rawValue }
    }
}

private struct BarnWhiteboardEditor: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (BarnWhiteboardTask) -> Void

    @State private var title = ""
    @State private var scope: BarnWhiteboardScope = .daily
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("Task title", text: $title)
                    Picker("Scope", selection: $scope) {
                        ForEach(BarnWhiteboardScope.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    TextField("Note (optional)", text: $note)
                }
            }
            .navigationTitle("Add Whiteboard Task")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") {
                        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        let task = BarnWhiteboardTask(
                            title: cleanedTitle,
                            scopeRaw: scope.rawValue,
                            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(task)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct MedicationWithdrawalTimerView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @AppStorage("owner.medication.withdrawal.v1") private var storage = "[]"

    @State private var entries: [MedicationWithdrawalEntry] = []
    @State private var showAdd = false

    private var readyCount: Int {
        entries.filter(isShowReady).count
    }

    private var holdCount: Int {
        entries.count - readyCount
    }

    var body: some View {
        List {
            Section("Snapshot") {
                HStack {
                    Label("Show-ready", systemImage: "checkmark.circle")
                    Spacer()
                    Text("\(readyCount)")
                        .font(.headline)
                }
                HStack {
                    Label("Hold / watch", systemImage: "hourglass")
                    Spacer()
                    Text("\(holdCount)")
                        .font(.headline)
                }
            }

            Section("Entries") {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No medication timers yet",
                        systemImage: "hourglass.badge.plus",
                        description: Text("Add a dose date and withdrawal window to calculate show-safe timing.")
                    )
                } else {
                    ForEach(entries.sorted(by: { $0.lastDoseDate > $1.lastDoseDate })) { entry in
                        medicationRow(entry)
                    }
                    .onDelete { offsets in
                        let sorted = entries.sorted(by: { $0.lastDoseDate > $1.lastDoseDate })
                        let ids = offsets.map { sorted[$0].id }
                        entries.removeAll { ids.contains($0.id) }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Medication + Withdrawal")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            MedicationWithdrawalEditor(horses: horses) { entry in
                entries.insert(entry, at: 0)
            }
        }
        .onAppear {
            entries = decodeStorage(storage, as: [MedicationWithdrawalEntry].self, fallback: [])
        }
        .onChange(of: entries) { _, newValue in
            storage = encodeStorage(newValue) ?? "[]"
        }
    }

    private func medicationRow(_ entry: MedicationWithdrawalEntry) -> some View {
        let safeDate = clearDate(for: entry)
        let showDate = nextShowDate(for: entry.horseID)
        let isReady = isShowReady(entry)

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.name)
                    .font(.headline)
                Spacer()
                StatusPill(
                    text: isReady ? "Clear" : "Hold",
                    style: isReady ? .done : .overdue
                )
            }

            Text(horseName(for: entry.horseID))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Last dose: \(entry.lastDoseDate.formatted(date: .abbreviated, time: .shortened))")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Withdrawal: \(entry.withdrawalDays) day(s)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Show-safe on: \(safeDate.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(.secondary)

            if let showDate {
                Text("Next show: \(showDate.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("No upcoming show found for this horse.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !entry.notes.isEmpty {
                Text(entry.notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func clearDate(for entry: MedicationWithdrawalEntry) -> Date {
        Calendar.current.date(byAdding: .day, value: max(0, entry.withdrawalDays), to: entry.lastDoseDate) ?? entry.lastDoseDate
    }

    private func nextShowDate(for horseID: UUID?) -> Date? {
        events
            .filter { item in
                guard item.type == .show, item.startDate >= .now else { return false }
                if let horseID {
                    return item.horse?.id == horseID
                }
                return true
            }
            .sorted { $0.startDate < $1.startDate }
            .first?
            .startDate
    }

    private func isShowReady(_ entry: MedicationWithdrawalEntry) -> Bool {
        guard let showDate = nextShowDate(for: entry.horseID) else {
            return true
        }
        return clearDate(for: entry) <= showDate
    }

    private func horseName(for horseID: UUID?) -> String {
        guard let horseID,
              let horse = horses.first(where: { $0.id == horseID }) else {
            return "All horses"
        }
        return horse.name
    }
}

private struct MedicationWithdrawalEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var horseID: UUID?
    var name: String
    var lastDoseDate: Date
    var withdrawalDays: Int
    var notes: String = ""
}

private struct MedicationWithdrawalEditor: View {
    @Environment(\.dismiss) private var dismiss
    let horses: [Horse]
    let onSave: (MedicationWithdrawalEntry) -> Void

    @State private var selectedHorseID: UUID?
    @State private var name = ""
    @State private var lastDoseDate = Date()
    @State private var withdrawalDays = 3
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Medication") {
                    Picker("Horse", selection: $selectedHorseID) {
                        Text("All horses").tag(UUID?.none)
                        ForEach(horses) { horse in
                            Text(horse.name).tag(Optional(horse.id))
                        }
                    }
                    TextField("Medication / treatment", text: $name)
                    DatePicker("Last dose", selection: $lastDoseDate, displayedComponents: [.date, .hourAndMinute])
                    Stepper("Withdrawal days: \(withdrawalDays)", value: $withdrawalDays, in: 0...90)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Add Medication Timer")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") {
                        let entry = MedicationWithdrawalEntry(
                            horseID: selectedHorseID,
                            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                            lastDoseDate: lastDoseDate,
                            withdrawalDays: withdrawalDays,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(entry)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct FarrierCycleAssistantView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("owner.farrier.cycles.v1") private var storage = "{}"
    @State private var plans: [String: FarrierCyclePlan] = [:]

    private var dueSoonCount: Int {
        horses.filter { horse in
            guard let due = nextDue(for: horse) else { return false }
            let soon = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
            return due >= .now && due <= soon
        }.count
    }

    private var overdueCount: Int {
        horses.filter { horse in
            guard let due = nextDue(for: horse) else { return false }
            return due < .now
        }.count
    }

    var body: some View {
        List {
            Section("Cycle snapshot") {
                HStack {
                    Label("Due in 14 days", systemImage: "calendar.badge.exclamationmark")
                    Spacer()
                    Text("\(dueSoonCount)")
                        .font(.headline)
                }
                HStack {
                    Label("Overdue", systemImage: "xmark.circle")
                    Spacer()
                    Text("\(overdueCount)")
                        .font(.headline)
                }
            }

            if horses.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No horses yet",
                        systemImage: "hammer",
                        description: Text("Add a horse first, then set farrier cycle plans here.")
                    )
                }
            } else {
                Section("Horse cycles") {
                    ForEach(horses) { horse in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(horse.name)
                                    .font(.headline)
                                Spacer()
                                StatusPill(text: statusText(for: horse), style: statusStyle(for: horse))
                            }

                            Toggle("Track farrier cycle", isOn: trackedBinding(for: horse))

                            if plan(for: horse).tracked {
                                Stepper(
                                    "Cycle: \(plan(for: horse).cycleWeeks) weeks",
                                    value: cycleBinding(for: horse),
                                    in: 2...12
                                )
                                DatePicker(
                                    "Last service",
                                    selection: lastServiceBinding(for: horse),
                                    displayedComponents: .date
                                )
                                if let due = nextDue(for: horse) {
                                    Text("Next due: \(due.formatted(date: .abbreviated, time: .omitted))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                TextField("Notes (optional)", text: notesBinding(for: horse))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Farrier Cycle")
        .onAppear {
            plans = decodeStorage(storage, as: [String: FarrierCyclePlan].self, fallback: [:])
        }
        .onChange(of: plans) { _, newValue in
            storage = encodeStorage(newValue) ?? "{}"
        }
    }

    private func plan(for horse: Horse) -> FarrierCyclePlan {
        plans[horse.id.uuidString] ?? FarrierCyclePlan()
    }

    private func nextDue(for horse: Horse) -> Date? {
        let value = plan(for: horse)
        guard value.tracked else { return nil }
        return Calendar.current.date(byAdding: .weekOfYear, value: max(1, value.cycleWeeks), to: value.lastServiceDate)
    }

    private func statusText(for horse: Horse) -> String {
        guard let due = nextDue(for: horse) else { return "Not tracked" }
        if due < .now { return "Overdue" }
        let soon = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
        if due <= soon { return "Due soon" }
        return "On cycle"
    }

    private func statusStyle(for horse: Horse) -> StatusPill.Style {
        guard let due = nextDue(for: horse) else { return .normal }
        if due < .now { return .overdue }
        let soon = Calendar.current.date(byAdding: .day, value: 14, to: .now) ?? .now
        if due <= soon { return .dueSoon }
        return .done
    }

    private func trackedBinding(for horse: Horse) -> Binding<Bool> {
        Binding(
            get: { plan(for: horse).tracked },
            set: { newValue in
                var next = plan(for: horse)
                next.tracked = newValue
                plans[horse.id.uuidString] = next
            }
        )
    }

    private func cycleBinding(for horse: Horse) -> Binding<Int> {
        Binding(
            get: { plan(for: horse).cycleWeeks },
            set: { newValue in
                var next = plan(for: horse)
                next.cycleWeeks = newValue
                plans[horse.id.uuidString] = next
            }
        )
    }

    private func lastServiceBinding(for horse: Horse) -> Binding<Date> {
        Binding(
            get: { plan(for: horse).lastServiceDate },
            set: { newValue in
                var next = plan(for: horse)
                next.lastServiceDate = newValue
                plans[horse.id.uuidString] = next
            }
        )
    }

    private func notesBinding(for horse: Horse) -> Binding<String> {
        Binding(
            get: { plan(for: horse).notes },
            set: { newValue in
                var next = plan(for: horse)
                next.notes = newValue
                plans[horse.id.uuidString] = next
            }
        )
    }
}

private struct FarrierCyclePlan: Codable, Equatable {
    var tracked: Bool = false
    var cycleWeeks: Int = 6
    var lastServiceDate: Date = .now
    var notes: String = ""
}

struct BodyConditionWeightTrackerView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("owner.bodyweight.entries.v1") private var storage = "[]"

    @State private var entries: [BodyConditionWeightEntry] = []
    @State private var selectedHorseID: UUID?
    @State private var showAdd = false

    private var filteredEntries: [BodyConditionWeightEntry] {
        entries
            .filter { entry in
                selectedHorseID == nil || entry.horseID == selectedHorseID
            }
            .sorted { $0.date > $1.date }
    }

    private var latest: BodyConditionWeightEntry? {
        filteredEntries.first
    }

    private var previous: BodyConditionWeightEntry? {
        filteredEntries.dropFirst().first
    }

    var body: some View {
        List {
            Section("Horse filter") {
                Picker("Horse", selection: $selectedHorseID) {
                    Text("All horses").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }
                .pickerStyle(.menu)
            }

            Section("Trend") {
                if let latest {
                    Text("Latest: BCS \(latest.bcs, specifier: "%.1f") • \(latest.weightLbs) lb")
                        .font(.headline)
                    if let previous {
                        let deltaWeight = latest.weightLbs - previous.weightLbs
                        let deltaBCS = latest.bcs - previous.bcs
                        Text("Change: \(deltaWeight >= 0 ? "+" : "")\(deltaWeight) lb, \(deltaBCS >= 0 ? "+" : "")\(deltaBCS, specifier: "%.1f") BCS")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Add one more entry to see trend change.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("No entries yet.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Entries") {
                if filteredEntries.isEmpty {
                    ContentUnavailableView(
                        "No BCS/weight entries",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Track body condition score and weight tape estimates over time.")
                    )
                } else {
                    ForEach(filteredEntries) { entry in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(horseName(for: entry.horseID))
                                .font(.headline)
                            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("BCS \(entry.bcs, specifier: "%.1f") • \(entry.weightLbs) lb")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            if !entry.notes.isEmpty {
                                Text(entry.notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { offsets in
                        let ids = offsets.map { filteredEntries[$0].id }
                        entries.removeAll { ids.contains($0.id) }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Body Condition & Weight")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if selectedHorseID == nil {
                        selectedHorseID = horses.first?.id
                    }
                    showAdd = !horses.isEmpty
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(horses.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) {
            BodyConditionWeightEditor(horses: horses, preselectedHorseID: selectedHorseID) { entry in
                entries.insert(entry, at: 0)
            }
        }
        .onAppear {
            entries = decodeStorage(storage, as: [BodyConditionWeightEntry].self, fallback: [])
        }
        .onChange(of: entries) { _, newValue in
            storage = encodeStorage(newValue) ?? "[]"
        }
    }

    private func horseName(for id: UUID) -> String {
        horses.first(where: { $0.id == id })?.name ?? "Unknown horse"
    }
}

private struct BodyConditionWeightEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var horseID: UUID
    var date: Date
    var bcs: Double
    var weightLbs: Int
    var notes: String = ""
}

private struct BodyConditionWeightEditor: View {
    @Environment(\.dismiss) private var dismiss
    let horses: [Horse]
    let preselectedHorseID: UUID?
    let onSave: (BodyConditionWeightEntry) -> Void

    @State private var selectedHorseID: UUID?
    @State private var date = Date()
    @State private var bcs = 5.0
    @State private var weightLbs = 1000
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry") {
                    Picker("Horse", selection: $selectedHorseID) {
                        Text("Select…").tag(UUID?.none)
                        ForEach(horses) { horse in
                            Text(horse.name).tag(Optional(horse.id))
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Body condition score: \(bcs, specifier: "%.1f")")
                        Slider(value: $bcs, in: 1...9, step: 0.5)
                    }
                    Stepper("Weight tape estimate: \(weightLbs) lb", value: $weightLbs, in: 400...2200, step: 5)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Add BCS/Weight")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") {
                        guard let selectedHorseID else { return }
                        let entry = BodyConditionWeightEntry(
                            horseID: selectedHorseID,
                            date: date,
                            bcs: bcs,
                            weightLbs: weightLbs,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        onSave(entry)
                        dismiss()
                    }
                    .disabled(selectedHorseID == nil)
                }
            }
            .onAppear {
                if selectedHorseID == nil {
                    selectedHorseID = preselectedHorseID ?? horses.first?.id
                }
            }
        }
    }
}

struct FeedHayPlannerView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("owner.feedhayplanner.v1") private var storage = "{}"
    @State private var state = FeedHayPlannerState()

    private var totalHayOnHand: Double {
        state.hayBalesOnHand * state.lbsPerHayBale
    }

    private var totalFeedOnHand: Double {
        state.feedBagsOnHand * state.lbsPerFeedBag
    }

    private var totalHayPerDay: Double {
        horses.reduce(0) { partial, horse in
            partial + plan(for: horse.id).hayLbsPerDay
        }
    }

    private var totalFeedPerDay: Double {
        horses.reduce(0) { partial, horse in
            partial + plan(for: horse.id).grainLbsPerDay
        }
    }

    private var hayDaysRemaining: Double? {
        guard totalHayPerDay > 0 else { return nil }
        return totalHayOnHand / totalHayPerDay
    }

    private var feedDaysRemaining: Double? {
        guard totalFeedPerDay > 0 else { return nil }
        return totalFeedOnHand / totalFeedPerDay
    }

    var body: some View {
        List {
            Section("Inventory runway") {
                HStack {
                    Label("Hay days remaining", systemImage: "leaf")
                    Spacer()
                    Text(hayDaysRemainingText)
                        .font(.headline)
                }
                HStack {
                    Label("Feed days remaining", systemImage: "shippingbox")
                    Spacer()
                    Text(feedDaysRemainingText)
                        .font(.headline)
                }
            }

            Section("Inventory setup") {
                Stepper("Hay bales on hand: \(state.hayBalesOnHand, specifier: "%.1f")", value: $state.hayBalesOnHand, in: 0...500, step: 0.5)
                Stepper("Lb per hay bale: \(state.lbsPerHayBale, specifier: "%.1f")", value: $state.lbsPerHayBale, in: 10...120, step: 1)
                Stepper("Feed bags on hand: \(state.feedBagsOnHand, specifier: "%.1f")", value: $state.feedBagsOnHand, in: 0...300, step: 0.5)
                Stepper("Lb per feed bag: \(state.lbsPerFeedBag, specifier: "%.1f")", value: $state.lbsPerFeedBag, in: 5...80, step: 1)
            }

            if horses.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No horses yet",
                        systemImage: "leaf",
                        description: Text("Add horses to build individual feed and hay plans.")
                    )
                }
            } else {
                Section("Horse plans") {
                    ForEach(horses) { horse in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(horse.name)
                                .font(.headline)

                            Stepper(
                                "Hay: \(plan(for: horse.id).hayLbsPerDay, specifier: "%.1f") lb/day",
                                value: hayBinding(for: horse.id),
                                in: 0...80,
                                step: 0.5
                            )
                            Stepper(
                                "Grain/feed: \(plan(for: horse.id).grainLbsPerDay, specifier: "%.1f") lb/day",
                                value: grainBinding(for: horse.id),
                                in: 0...40,
                                step: 0.5
                            )
                            Stepper(
                                "Supplements: \(plan(for: horse.id).supplementScoopsPerDay, specifier: "%.1f") scoop/day",
                                value: supplementBinding(for: horse.id),
                                in: 0...12,
                                step: 0.5
                            )
                            TextField("Notes", text: notesBinding(for: horse.id))
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Feed & Hay Planner")
        .onAppear {
            state = decodeStorage(storage, as: FeedHayPlannerState.self, fallback: FeedHayPlannerState())
        }
        .onChange(of: state) { _, newValue in
            storage = encodeStorage(newValue) ?? "{}"
        }
    }

    private var hayDaysRemainingText: String {
        guard let days = hayDaysRemaining else { return "N/A" }
        return String(format: "%.1f", days)
    }

    private var feedDaysRemainingText: String {
        guard let days = feedDaysRemaining else { return "N/A" }
        return String(format: "%.1f", days)
    }

    private func plan(for horseID: UUID) -> HorseFeedPlan {
        state.horsePlans[horseID.uuidString] ?? HorseFeedPlan()
    }

    private func hayBinding(for horseID: UUID) -> Binding<Double> {
        Binding(
            get: { plan(for: horseID).hayLbsPerDay },
            set: { newValue in
                var plan = plan(for: horseID)
                plan.hayLbsPerDay = newValue
                state.horsePlans[horseID.uuidString] = plan
            }
        )
    }

    private func grainBinding(for horseID: UUID) -> Binding<Double> {
        Binding(
            get: { plan(for: horseID).grainLbsPerDay },
            set: { newValue in
                var plan = plan(for: horseID)
                plan.grainLbsPerDay = newValue
                state.horsePlans[horseID.uuidString] = plan
            }
        )
    }

    private func supplementBinding(for horseID: UUID) -> Binding<Double> {
        Binding(
            get: { plan(for: horseID).supplementScoopsPerDay },
            set: { newValue in
                var plan = plan(for: horseID)
                plan.supplementScoopsPerDay = newValue
                state.horsePlans[horseID.uuidString] = plan
            }
        )
    }

    private func notesBinding(for horseID: UUID) -> Binding<String> {
        Binding(
            get: { plan(for: horseID).notes },
            set: { newValue in
                var plan = plan(for: horseID)
                plan.notes = newValue
                state.horsePlans[horseID.uuidString] = plan
            }
        )
    }
}

private struct FeedHayPlannerState: Codable, Equatable {
    var hayBalesOnHand: Double = 0
    var lbsPerHayBale: Double = 50
    var feedBagsOnHand: Double = 0
    var lbsPerFeedBag: Double = 50
    var horsePlans: [String: HorseFeedPlan] = [:]
}

private struct HorseFeedPlan: Codable, Equatable {
    var hayLbsPerDay: Double = 0
    var grainLbsPerDay: Double = 0
    var supplementScoopsPerDay: Double = 0
    var notes: String = ""
}

private enum BoardingType: String, CaseIterable, Identifiable, Codable {
    case pasture
    case partial
    case full
    case training

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pasture: return "Pasture board"
        case .partial: return "Partial / semi-board"
        case .full: return "Full board"
        case .training: return "Training / luxury board"
        }
    }

    var typicalRange: ClosedRange<Double> {
        switch self {
        case .pasture: return 150...400
        case .partial: return 400...700
        case .full: return 700...1200
        case .training: return 1500...2500
        }
    }

    var rangeLabel: String {
        let low = Int(typicalRange.lowerBound)
        let high = Int(typicalRange.upperBound)
        return "$\(low)-$\(high)+ / month"
    }
}

private enum BoardingLocationClass: String, CaseIterable, Identifiable, Codable {
    case rural
    case suburban
    case urban

    var id: String { rawValue }

    var title: String {
        switch self {
        case .rural: return "Rural (usually lower)"
        case .suburban: return "Suburban (mid-range)"
        case .urban: return "Urban/high-demand (usually higher)"
        }
    }
}

private struct BoardingPlannerState: Codable, Equatable {
    var typeRaw: String = BoardingType.full.rawValue
    var locationRaw: String = BoardingLocationClass.suburban.rawValue
    var monthlyBaseBoard: Double = 0

    var blanketingFee: Double = 0
    var holdForFarrierVetFee: Double = 0
    var specializedFeedingFee: Double = 0
    var facilityAmenityFee: Double = 0
    var selfCareDiscount: Double = 0

    var notes: String = ""
}

struct BoardingCostPlannerView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("owner.boardingplanner.v1") private var storage = "{}"

    @State private var state = BoardingPlannerState()
    @State private var selectedHorseID: UUID?
    @State private var showAddExpense = false

    private var selectedType: BoardingType {
        BoardingType(rawValue: state.typeRaw) ?? .full
    }

    private var selectedLocation: BoardingLocationClass {
        BoardingLocationClass(rawValue: state.locationRaw) ?? .suburban
    }

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var extrasTotal: Double {
        state.blanketingFee + state.holdForFarrierVetFee + state.specializedFeedingFee + state.facilityAmenityFee
    }

    private var estimatedMonthly: Double {
        max(0, state.monthlyBaseBoard + extrasTotal - state.selfCareDiscount)
    }

    private var estimatedAnnual: Double {
        estimatedMonthly * 12
    }

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    var body: some View {
        List {
            Section("Boarding profile") {
                Picker("Board type", selection: $state.typeRaw) {
                    ForEach(BoardingType.allCases) { type in
                        Text(type.title).tag(type.rawValue)
                    }
                }

                Picker("Location profile", selection: $state.locationRaw) {
                    ForEach(BoardingLocationClass.allCases) { location in
                        Text(location.title).tag(location.rawValue)
                    }
                }

                TextField(
                    "Base monthly board",
                    value: $state.monthlyBaseBoard,
                    format: .number.precision(.fractionLength(0...2))
                )
                .keyboardType(.decimalPad)

                Button("Use typical midpoint (\(selectedType.rangeLabel))") {
                    let range = selectedType.typicalRange
                    state.monthlyBaseBoard = ((range.lowerBound + range.upperBound) / 2.0)
                }
            }

            Section("Common monthly boarding ranges") {
                ForEach(BoardingType.allCases) { type in
                    HStack {
                        Text(type.title)
                        Spacer()
                        Text(type.rangeLabel)
                            .foregroundStyle(.secondary)
                    }
                }
                Text("Rates are location and service dependent. Urban and high-amenity barns are typically higher.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Services & adjustments") {
                TextField("Blanketing fee", value: $state.blanketingFee, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                TextField("Hold for farrier/vet fee", value: $state.holdForFarrierVetFee, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                TextField("Specialized feeding fee", value: $state.specializedFeedingFee, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                TextField("Facility/amenity surcharge", value: $state.facilityAmenityFee, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
                TextField("Self-care discount", value: $state.selfCareDiscount, format: .number.precision(.fractionLength(0...2)))
                    .keyboardType(.decimalPad)
            }

            Section("Estimate") {
                HStack {
                    Text("Monthly estimate")
                    Spacer()
                    Text(estimatedMonthly.formatted(.currency(code: currencyCode)))
                        .font(.headline)
                }
                HStack {
                    Text("Annual estimate")
                    Spacer()
                    Text(estimatedAnnual.formatted(.currency(code: currencyCode)))
                        .font(.headline)
                }
                Text("Type: \(selectedType.title) • Location: \(selectedLocation.title)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Notes") {
                TextEditor(text: $state.notes)
                    .frame(minHeight: 120)
            }

            Section("Log as expense") {
                Picker("Horse", selection: $selectedHorseID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }

                Button {
                    showAddExpense = selectedHorse != nil
                } label: {
                    Label("Create boarding expense entry", systemImage: "plus")
                }
                .disabled(selectedHorse == nil)
            }
        }
        .magicalListStyle()
        .navigationTitle("Boarding Cost Planner")
        .sheet(isPresented: $showAddExpense) {
            if let selectedHorse {
                AddExpenseView(
                    horse: selectedHorse,
                    presetCategory: .board,
                    presetVendor: selectedType.title,
                    presetAmount: estimatedMonthly,
                    presetNotes: boardingPresetNotes
                )
            }
        }
        .onAppear {
            state = decodeStorage(storage, as: BoardingPlannerState.self, fallback: BoardingPlannerState())
            if selectedHorseID == nil {
                selectedHorseID = horses.first?.id
            }
        }
        .onChange(of: state) { _, newValue in
            storage = encodeStorage(newValue) ?? "{}"
        }
    }

    private var boardingPresetNotes: String {
        let location = selectedLocation.title
        let type = selectedType.title
        return "Boarding estimate from planner. Type: \(type). Location profile: \(location). Extras: \(extrasTotal.formatted(.currency(code: currencyCode))). Self-care discount: \(state.selfCareDiscount.formatted(.currency(code: currencyCode)))."
    }
}

struct TrailerReadinessLogView: View {
    @AppStorage("owner.trailer.readiness.v1") private var storage = "{}"
    @State private var state = TrailerReadinessState()

    private var readyToHaul: Bool {
        state.tiresChecked &&
        state.lightsChecked &&
        state.floorChecked &&
        state.brakesChecked &&
        state.breakawayChecked &&
        state.registrationExpiry >= .now &&
        state.insuranceExpiry >= .now
    }

    private var shareSummary: String {
        [
            "Trailer Readiness",
            "Ready to haul: \(readyToHaul ? "YES" : "NO")",
            "",
            "Checks",
            "• Tires: \(state.tiresChecked ? "Done" : "Pending")",
            "• Lights: \(state.lightsChecked ? "Done" : "Pending")",
            "• Floor: \(state.floorChecked ? "Done" : "Pending")",
            "• Brakes: \(state.brakesChecked ? "Done" : "Pending")",
            "• Breakaway battery: \(state.breakawayChecked ? "Done" : "Pending")",
            "",
            "Dates",
            "• Last service: \(state.lastServiceDate.formatted(date: .abbreviated, time: .omitted))",
            "• Next service due: \(state.nextServiceDate.formatted(date: .abbreviated, time: .omitted))",
            "• Registration expiry: \(state.registrationExpiry.formatted(date: .abbreviated, time: .omitted))",
            "• Insurance expiry: \(state.insuranceExpiry.formatted(date: .abbreviated, time: .omitted))",
            state.notes.isEmpty ? "" : "",
            state.notes.isEmpty ? "" : "Notes: \(state.notes)"
        ]
        .filter { !$0.isEmpty }
        .joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("Haul status") {
                HStack {
                    Text("Safe to haul")
                    Spacer()
                    StatusPill(text: readyToHaul ? "Ready" : "Fix needed", style: readyToHaul ? .done : .overdue)
                }
            }

            Section("Pre-trip checks") {
                Toggle("Tires pressure/tread checked", isOn: $state.tiresChecked)
                Toggle("Lights and signals checked", isOn: $state.lightsChecked)
                Toggle("Floor and ramp checked", isOn: $state.floorChecked)
                Toggle("Brakes checked", isOn: $state.brakesChecked)
                Toggle("Breakaway battery checked", isOn: $state.breakawayChecked)
            }

            Section("Service & legal dates") {
                DatePicker("Last service", selection: $state.lastServiceDate, displayedComponents: .date)
                DatePicker("Next service due", selection: $state.nextServiceDate, displayedComponents: .date)
                DatePicker("Registration expiry", selection: $state.registrationExpiry, displayedComponents: .date)
                DatePicker("Insurance expiry", selection: $state.insuranceExpiry, displayedComponents: .date)
            }

            Section("Notes") {
                TextEditor(text: $state.notes)
                    .frame(minHeight: 120)
            }

            Section("Share") {
                ShareLink(item: shareSummary) {
                    Label("Share readiness report", systemImage: "square.and.arrow.up")
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Trailer Readiness")
        .onAppear {
            state = decodeStorage(storage, as: TrailerReadinessState.self, fallback: TrailerReadinessState())
        }
        .onChange(of: state) { _, newValue in
            storage = encodeStorage(newValue) ?? "{}"
        }
    }
}

private struct TrailerReadinessState: Codable, Equatable {
    var tiresChecked: Bool = false
    var lightsChecked: Bool = false
    var floorChecked: Bool = false
    var brakesChecked: Bool = false
    var breakawayChecked: Bool = false
    var lastServiceDate: Date = .now
    var nextServiceDate: Date = Calendar.current.date(byAdding: .month, value: 6, to: .now) ?? .now
    var registrationExpiry: Date = Calendar.current.date(byAdding: .month, value: 12, to: .now) ?? .now
    var insuranceExpiry: Date = Calendar.current.date(byAdding: .month, value: 12, to: .now) ?? .now
    var notes: String = ""
}

struct EmergencyDrillModeView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]

    @AppStorage("emergency.ownerName") private var ownerName = ""
    @AppStorage("emergency.ownerPhone") private var ownerPhone = ""
    @AppStorage("emergency.barnAddress") private var barnAddress = ""
    @AppStorage("emergency.vetName") private var vetName = ""
    @AppStorage("emergency.vetPhone") private var vetPhone = ""
    @AppStorage("emergency.farrierName") private var farrierName = ""
    @AppStorage("emergency.farrierPhone") private var farrierPhone = ""

    @AppStorage("owner.emergency.drills.v1") private var storage = "[]"
    @State private var drills: [EmergencyDrillEntry] = []
    @State private var showAdd = false

    private var emergencyPacket: String {
        [
            "Emergency Packet",
            "Owner: \(ownerName) • \(ownerPhone)",
            "Barn: \(barnAddress)",
            "Vet: \(vetName) • \(vetPhone)",
            "Farrier: \(farrierName) • \(farrierPhone)"
        ]
        .joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("Quick emergency packet") {
                ShareLink(item: emergencyPacket) {
                    Label("Share packet", systemImage: "square.and.arrow.up")
                }
                Button {
                    copyToClipboard(emergencyPacket)
                } label: {
                    Label("Copy packet", systemImage: "doc.on.doc")
                }
                Text(emergencyPacket)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }

            Section("Drill log") {
                if drills.isEmpty {
                    Text("No drills logged yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(drills) { drill in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(drill.scenario.title)
                                .font(.headline)
                            Text(drill.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if !drill.horseName.isEmpty {
                                Text("Horse: \(drill.horseName)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text("Response time: \(drill.responseMinutes) min")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if !drill.notes.isEmpty {
                                Text(drill.notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { offsets in
                        drills.remove(atOffsets: offsets)
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Emergency Drill Mode")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            EmergencyDrillEditor(horses: horses) { entry in
                drills.insert(entry, at: 0)
            }
        }
        .onAppear {
            drills = decodeStorage(storage, as: [EmergencyDrillEntry].self, fallback: [])
        }
        .onChange(of: drills) { _, newValue in
            storage = encodeStorage(newValue) ?? "[]"
        }
    }

    private func copyToClipboard(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #endif
    }
}

private struct EmergencyDrillEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var scenarioRaw: String
    var horseName: String
    var responseMinutes: Int
    var notes: String
    var date: Date

    var scenario: EmergencyScenario {
        get { EmergencyScenario(rawValue: scenarioRaw) ?? .medical }
        set { scenarioRaw = newValue.rawValue }
    }
}

private enum EmergencyScenario: String, CaseIterable, Identifiable, Codable {
    case medical
    case trailerBreakdown
    case looseHorse
    case weatherShelter
    case facilityEvacuation

    var id: String { rawValue }

    var title: String {
        switch self {
        case .medical: return "Medical emergency"
        case .trailerBreakdown: return "Trailer breakdown"
        case .looseHorse: return "Loose horse"
        case .weatherShelter: return "Weather shelter"
        case .facilityEvacuation: return "Facility evacuation"
        }
    }
}

private struct EmergencyDrillEditor: View {
    @Environment(\.dismiss) private var dismiss
    let horses: [Horse]
    let onSave: (EmergencyDrillEntry) -> Void

    @State private var scenario: EmergencyScenario = .medical
    @State private var selectedHorseID: UUID?
    @State private var responseMinutes = 5
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Drill") {
                    Picker("Scenario", selection: $scenario) {
                        ForEach(EmergencyScenario.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    Picker("Horse", selection: $selectedHorseID) {
                        Text("Not horse-specific").tag(UUID?.none)
                        ForEach(horses) { horse in
                            Text(horse.name).tag(Optional(horse.id))
                        }
                    }
                    Stepper("Response time: \(responseMinutes) min", value: $responseMinutes, in: 1...120)
                }
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Log Drill")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") {
                        let horseName = horses.first(where: { $0.id == selectedHorseID })?.name ?? ""
                        let entry = EmergencyDrillEntry(
                            scenarioRaw: scenario.rawValue,
                            horseName: horseName,
                            responseMinutes: responseMinutes,
                            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                            date: .now
                        )
                        onSave(entry)
                        dismiss()
                    }
                }
            }
        }
    }
}

struct RulesMembershipReadinessView: View {
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @AppStorage("owner.rules.readiness.v1") private var storage = "{}"
    @State private var checklists: [String: ShowReadinessChecklist] = [:]

    private var upcomingShows: [EventItem] {
        events
            .filter { $0.type == .show && $0.startDate >= .now }
            .sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        List {
            if upcomingShows.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No upcoming shows",
                        systemImage: "checklist.checked",
                        description: Text("Add show events to track rule and membership readiness.")
                    )
                }
            } else {
                ForEach(upcomingShows.prefix(12)) { show in
                    Section(show.title) {
                        Text(show.startDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let horseName = show.horse?.name {
                            Text("Horse: \(horseName)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Toggle("Rider membership active", isOn: binding(for: show.id, \.riderMembershipActive))
                        Toggle("Horse registration current", isOn: binding(for: show.id, \.horseRegistrationCurrent))
                        Toggle("Coggins current", isOn: binding(for: show.id, \.cogginsCurrent))
                        Toggle("Health certificate current", isOn: binding(for: show.id, \.healthCertCurrent))
                        Toggle("Entry submitted", isOn: binding(for: show.id, \.entrySubmitted))
                        Toggle("Division/class rules reviewed", isOn: binding(for: show.id, \.rulesReviewed))
                        Toggle("Travel docs packed", isOn: binding(for: show.id, \.travelDocsPacked))

                        HStack {
                            Text("Ready score")
                            Spacer()
                            Text("\(readinessScore(for: show.id))/7")
                                .font(.headline)
                        }
                    }
                }
            }

            Section("Association resources") {
                ForEach(ReadinessAssociationResource.allCases) { resource in
                    Link(destination: resource.url) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(resource.title)
                                .font(.headline)
                            Text(resource.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Rules & Membership")
        .onAppear {
            checklists = decodeStorage(storage, as: [String: ShowReadinessChecklist].self, fallback: [:])
        }
        .onChange(of: checklists) { _, newValue in
            storage = encodeStorage(newValue) ?? "{}"
        }
    }

    private func checklist(for id: UUID) -> ShowReadinessChecklist {
        checklists[id.uuidString] ?? ShowReadinessChecklist()
    }

    private func readinessScore(for id: UUID) -> Int {
        checklist(for: id).doneCount
    }

    private func binding(
        for eventID: UUID,
        _ keyPath: WritableKeyPath<ShowReadinessChecklist, Bool>
    ) -> Binding<Bool> {
        Binding(
            get: { checklist(for: eventID)[keyPath: keyPath] },
            set: { value in
                var next = checklist(for: eventID)
                next[keyPath: keyPath] = value
                checklists[eventID.uuidString] = next
            }
        )
    }
}

private struct ShowReadinessChecklist: Codable, Equatable {
    var riderMembershipActive = false
    var horseRegistrationCurrent = false
    var cogginsCurrent = false
    var healthCertCurrent = false
    var entrySubmitted = false
    var rulesReviewed = false
    var travelDocsPacked = false

    var doneCount: Int {
        [
            riderMembershipActive,
            horseRegistrationCurrent,
            cogginsCurrent,
            healthCertCurrent,
            entrySubmitted,
            rulesReviewed,
            travelDocsPacked
        ]
        .filter { $0 }
        .count
    }
}

private enum ReadinessAssociationResource: String, CaseIterable, Identifiable {
    case nrha
    case nbha
    case usefAffiliates
    case ushja

    var id: String { rawValue }

    var title: String {
        switch self {
        case .nrha: return "NRHA"
        case .nbha: return "NBHA"
        case .usefAffiliates: return "USEF Affiliate Associations"
        case .ushja: return "USHJA"
        }
    }

    var subtitle: String {
        switch self {
        case .nrha: return "National Reining Horse Association"
        case .nbha: return "National Barrel Horse Association"
        case .usefAffiliates: return "US Equestrian affiliate associations"
        case .ushja: return "US Hunter Jumper Association"
        }
    }

    var url: URL {
        switch self {
        case .nrha: return URL(string: "https://nrha.com/")!
        case .nbha: return URL(string: "https://nbha.com/")!
        case .usefAffiliates: return URL(string: "https://www.usef.org/about-us/affiliate-associations")!
        case .ushja: return URL(string: "https://www.ushja.org/")!
        }
    }
}

struct CaregiverHandoffPassView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \CareItem.nextDue) private var careItems: [CareItem]
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @Query(sort: \DocumentItem.expiryDate) private var documents: [DocumentItem]

    @AppStorage("emergency.ownerName") private var ownerName = ""
    @AppStorage("emergency.ownerPhone") private var ownerPhone = ""
    @AppStorage("emergency.vetName") private var vetName = ""
    @AppStorage("emergency.vetPhone") private var vetPhone = ""

    @State private var selectedHorseID: UUID?
    @State private var caregiverName = ""
    @State private var validHours = 24

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var expiryDate: Date {
        Calendar.current.date(byAdding: .hour, value: validHours, to: .now) ?? .now
    }

    private var handoffText: String {
        guard let horse = selectedHorse else {
            return "Select a horse to generate a caregiver handoff pass."
        }

        let dueCare = careItems.filter { item in
            item.horse?.id == horse.id && (resolvedDate(item.nextDue) <= expiryDate)
        }
        let upcomingEvents = events.filter { event in
            event.horse?.id == horse.id && event.startDate >= .now && event.startDate <= expiryDate
        }
        let expiringDocs = documents.filter { doc in
            doc.horse?.id == horse.id && (resolvedDate(doc.expiryDate) <= expiryDate)
        }

        var lines: [String] = []
        lines.append("Caregiver Handoff Pass")
        if !caregiverName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            lines.append("Caregiver: \(caregiverName)")
        }
        lines.append("Horse: \(horse.name)")
        lines.append("Valid until: \(expiryDate.formatted(date: .abbreviated, time: .shortened))")
        lines.append("")
        lines.append("Emergency")
        lines.append("• Owner: \(ownerName) • \(ownerPhone)")
        lines.append("• Vet: \(vetName) • \(vetPhone)")
        lines.append("")
        lines.append("Care due in pass window: \(dueCare.count)")
        for item in dueCare.prefix(8) {
            let due = item.nextDue?.formatted(date: .abbreviated, time: .shortened) ?? "No due date"
            lines.append("• \(item.title) — \(due)")
        }
        lines.append("")
        lines.append("Upcoming events: \(upcomingEvents.count)")
        for event in upcomingEvents.prefix(8) {
            lines.append("• \(event.title) — \(event.startDate.formatted(date: .abbreviated, time: .shortened))")
        }
        lines.append("")
        lines.append("Documents expiring in pass window: \(expiringDocs.count)")
        for doc in expiringDocs.prefix(8) {
            let date = doc.expiryDate?.formatted(date: .abbreviated, time: .omitted) ?? "No expiry date"
            lines.append("• \(doc.title) — \(date)")
        }
        lines.append("")
        lines.append("Generated by HorseHQ")

        return lines.joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("Pass setup") {
                Picker("Horse", selection: $selectedHorseID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }
                TextField("Caregiver name (optional)", text: $caregiverName)
                Stepper("Valid window: \(validHours) hours", value: $validHours, in: 6...72, step: 6)
            }

            Section("Share pass") {
                if selectedHorse != nil {
                    ShareLink(item: handoffText) {
                        Label("Share caregiver handoff pass", systemImage: "square.and.arrow.up")
                    }
                    Button {
                        copyToClipboard(handoffText)
                    } label: {
                        Label("Copy pass text", systemImage: "doc.on.doc")
                    }
                } else {
                    Text("Select a horse to enable sharing.")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Preview") {
                Text(handoffText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
        .magicalListStyle()
        .navigationTitle("Caregiver Handoff")
        .onAppear {
            if selectedHorseID == nil {
                selectedHorseID = horses.first?.id
            }
        }
    }

    private func copyToClipboard(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #endif
    }

    private func resolvedDate(_ value: Date?) -> Date {
        value ?? .distantFuture
    }
}

struct BarnWeatherRideRiskView: View {
    @Query(sort: \EventItem.startDate) private var events: [EventItem]

    @AppStorage("owner.weather.zip") private var zipCode = ""
    @AppStorage("owner.weather.tempF") private var temperatureF = 72.0
    @AppStorage("owner.weather.windMph") private var windMph = 6.0
    @AppStorage("owner.weather.precipPct") private var precipitationChance = 10.0
    @AppStorage("owner.weather.uvIndex") private var uvIndex = 4
    @AppStorage("owner.weather.lightningNearby") private var lightningNearby = false

    private var next24Hours: Date {
        Calendar.current.date(byAdding: .hour, value: 24, to: .now) ?? .now
    }

    private var upcomingRideEvents: [EventItem] {
        events
            .filter { event in
                guard event.startDate >= .now, event.startDate <= next24Hours else { return false }
                return event.type == .lesson || event.type == .training || event.type == .show
            }
            .sorted { $0.startDate < $1.startDate }
    }

    private var riskScore: Int {
        var score = 0
        if lightningNearby { score += 4 }
        if temperatureF >= 95 { score += 2 }
        else if temperatureF >= 88 { score += 1 }
        if windMph >= 22 { score += 2 }
        else if windMph >= 15 { score += 1 }
        if precipitationChance >= 70 { score += 1 }
        if uvIndex >= 8 { score += 1 }
        return score
    }

    private var riskLevel: RideRiskLevel {
        if riskScore >= 4 { return .high }
        if riskScore >= 2 { return .moderate }
        return .low
    }

    private var forecastURL: URL? {
        let trimmed = zipCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let encoded = trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed
        return URL(string: "https://forecast.weather.gov/zipcity.php?inputstring=\(encoded)")
    }

    var body: some View {
        List {
            Section("Risk status") {
                HStack {
                    Text("Ride risk level")
                    Spacer()
                    StatusPill(text: riskLevel.title, style: riskLevel.style)
                }
                Text(riskLevel.guidance)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Upcoming ride windows (24h)") {
                if upcomingRideEvents.isEmpty {
                    Text("No lesson/training/show events in the next 24 hours.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(upcomingRideEvents.prefix(6)) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title)
                                .font(.headline)
                            Text("\(event.horse?.name ?? "—") • \(event.startDate.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("Barn conditions") {
                TextField("Barn ZIP/postal code", text: $zipCode)
                    .keyboardType(.numbersAndPunctuation)
                Stepper("Temperature: \(Int(temperatureF))°F", value: $temperatureF, in: -10...120, step: 1)
                Stepper("Wind: \(Int(windMph)) mph", value: $windMph, in: 0...60, step: 1)
                Stepper("Precip chance: \(Int(precipitationChance))%", value: $precipitationChance, in: 0...100, step: 5)
                Stepper("UV Index: \(uvIndex)", value: $uvIndex, in: 0...12, step: 1)
                Toggle("Lightning nearby", isOn: $lightningNearby)
            }

            Section("Live forecast links") {
                if let forecastURL {
                    Link("NOAA forecast for your ZIP", destination: forecastURL)
                } else {
                    Text("Enter ZIP/postal code to enable forecast link.")
                        .foregroundStyle(.secondary)
                }
                Link("NOAA radar", destination: URL(string: "https://radar.weather.gov/")!)
                Link("Lightning maps", destination: URL(string: "https://www.lightningmaps.org/")!)
            }
        }
        .magicalListStyle()
        .navigationTitle("Barn Weather & Risk")
    }
}

private enum RideRiskLevel {
    case low
    case moderate
    case high

    var title: String {
        switch self {
        case .low: return "Low"
        case .moderate: return "Moderate"
        case .high: return "High"
        }
    }

    var style: StatusPill.Style {
        switch self {
        case .low: return .done
        case .moderate: return .dueSoon
        case .high: return .overdue
        }
    }

    var guidance: String {
        switch self {
        case .low:
            return "Conditions look manageable. Hydrate and monitor changes."
        case .moderate:
            return "Use caution and shorten sessions if needed."
        case .high:
            return "Delay or adjust ride plans and prioritize safety."
        }
    }
}

struct ReceiptScanExpenseView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]

    @State private var selectedHorseID: UUID?
    @State private var selectedReceiptItem: PhotosPickerItem?
    @State private var vendor = ""
    @State private var amountText = ""
    @State private var category: ExpenseCategory = .other
    @State private var notes = ""
    @State private var recognizedText = ""
    @State private var isScanning = false
    @State private var scanError = ""
    @State private var showAddExpense = false

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var parsedAmount: Double? {
        let cleaned = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: "")
        return Double(cleaned)
    }

    var body: some View {
        List {
            Section("Receipt image") {
                PhotosPicker(selection: $selectedReceiptItem, matching: .images) {
                    Label("Select receipt photo", systemImage: "photo")
                }
                if isScanning {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Scanning receipt...")
                            .foregroundStyle(.secondary)
                    }
                }
                if !scanError.isEmpty {
                    Text(scanError)
                        .foregroundStyle(.red)
                }
            }

            Section("Expense draft") {
                Picker("Horse", selection: $selectedHorseID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }

                Picker("Category", selection: $category) {
                    ForEach(ExpenseCategory.allCases) { option in
                        Text(option.displayName).tag(option)
                    }
                }

                TextField("Vendor", text: $vendor)
                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)
                TextEditor(text: $notes)
                    .frame(minHeight: 120)
            }

            Section("Actions") {
                Button {
                    showAddExpense = true
                } label: {
                    Label("Create expense draft", systemImage: "plus")
                }
                .disabled(selectedHorse == nil || parsedAmount == nil || (parsedAmount ?? 0) <= 0)
            }

            if !recognizedText.isEmpty {
                Section("OCR preview") {
                    Text(recognizedText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Receipt Scan Expense")
        .onAppear {
            if selectedHorseID == nil {
                selectedHorseID = horses.first?.id
            }
        }
        .onChange(of: selectedReceiptItem) { _, newItem in
            guard let newItem else { return }
            Task {
                await scanReceipt(item: newItem)
            }
        }
        .sheet(isPresented: $showAddExpense) {
            if let selectedHorse, let amount = parsedAmount {
                AddExpenseView(
                    horse: selectedHorse,
                    presetCategory: category,
                    presetVendor: vendor,
                    presetAmount: amount,
                    presetNotes: notes
                )
            }
        }
    }

    private func scanReceipt(item: PhotosPickerItem) async {
        isScanning = true
        scanError = ""
        defer { isScanning = false }

        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                throw ReceiptOCRError.unreadable
            }

            let text = try ReceiptOCR.recognizeText(from: data)

            recognizedText = text

            let parsed = ReceiptOCR.parse(text: text)
            if !parsed.vendor.isEmpty {
                vendor = parsed.vendor
            }
            if let amount = parsed.amount {
                amountText = String(format: "%.2f", amount)
            }
            category = parsed.category
            notes = ReceiptOCR.notesSnippet(from: text)
        } catch {
            scanError = "Could not read receipt text. Try a clearer image."
        }
    }
}

private enum ReceiptOCRError: Error {
    case unreadable
    case unsupported
}

private enum ReceiptOCR {
    struct Parsed {
        var vendor: String
        var amount: Double?
        var category: ExpenseCategory
    }

    static func recognizeText(from data: Data) throws -> String {
        #if canImport(Vision)
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["en_US"]

        let handler = VNImageRequestHandler(data: data, options: [:])
        try handler.perform([request])

        let lines = request.results?
            .compactMap { $0.topCandidates(1).first?.string }
            ?? []
        return lines.joined(separator: "\n")
        #else
        throw ReceiptOCRError.unsupported
        #endif
    }

    static func parse(text: String) -> Parsed {
        Parsed(
            vendor: parseVendor(from: text),
            amount: parseAmount(from: text),
            category: inferCategory(from: text)
        )
    }

    static func notesSnippet(from text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(900))
    }

    private static func parseAmount(from text: String) -> Double? {
        let pattern = #"(?:\$?\s*)(\d{1,3}(?:,\d{3})*(?:\.\d{2})|\d+\.\d{2})"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)
        let matches = regex.matches(in: text, options: [], range: range)

        var amounts: [Double] = []
        for match in matches {
            guard match.numberOfRanges > 1 else { continue }
            let raw = nsText.substring(with: match.range(at: 1))
            let normalized = raw.replacingOccurrences(of: ",", with: "")
            if let value = Double(normalized), value > 0 {
                amounts.append(value)
            }
        }
        return amounts.max()
    }

    private static func parseVendor(from text: String) -> String {
        let lines = text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        for line in lines.prefix(8) {
            let lower = line.lowercased()
            if lower.contains("receipt") || lower.contains("invoice") || lower.contains("total") {
                continue
            }
            let letters = line.filter { $0.isLetter }.count
            if letters >= 3 {
                return String(line.prefix(48))
            }
        }
        return ""
    }

    private static func inferCategory(from text: String) -> ExpenseCategory {
        let lower = text.lowercased()
        if lower.contains("board") || lower.contains("boarding") { return .board }
        if lower.contains("farrier") || lower.contains("shoe") || lower.contains("trim") { return .farrier }
        if lower.contains("vet") || lower.contains("veterinary") || lower.contains("clinic") { return .vet }
        if lower.contains("feed") || lower.contains("hay") || lower.contains("grain") || lower.contains("supplement") { return .feed }
        if lower.contains("tack") || lower.contains("saddle") || lower.contains("bridle") { return .tack }
        if lower.contains("insurance") { return .insurance }
        if lower.contains("travel") || lower.contains("fuel") || lower.contains("hotel") { return .travel }
        return .other
    }
}

struct EmergencyIncidentReportView: View {
    @AppStorage("owner.incident.reports.v1") private var storage = "[]"
    @State private var reports: [IncidentReportEntry] = []
    @State private var showAdd = false

    private var sortedReports: [IncidentReportEntry] {
        reports.sorted { $0.incidentDate > $1.incidentDate }
    }

    var body: some View {
        List {
            Section("Incident reports") {
                if sortedReports.isEmpty {
                    ContentUnavailableView(
                        "No incidents reported",
                        systemImage: "exclamationmark.bubble",
                        description: Text("Log incidents with actions and follow-up, then export a report.")
                    )
                } else {
                    ForEach(sortedReports) { report in
                        NavigationLink {
                            EmergencyIncidentReportDetailView(report: report)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(report.type.title)
                                    .font(.headline)
                                Text(report.incidentDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !report.horseName.isEmpty {
                                    Text("Horse: \(report.horseName)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                if !report.location.isEmpty {
                                    Text(report.location)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete { offsets in
                        let ids = offsets.map { sortedReports[$0].id }
                        reports.removeAll { ids.contains($0.id) }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Incident Reports")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAdd) {
            EmergencyIncidentReportEditor { report in
                reports.insert(report, at: 0)
            }
        }
        .onAppear {
            reports = decodeStorage(storage, as: [IncidentReportEntry].self, fallback: [])
        }
        .onChange(of: reports) { _, newValue in
            storage = encodeStorage(newValue) ?? "[]"
        }
    }
}

private enum IncidentType: String, CaseIterable, Identifiable, Codable {
    case riderFall
    case horseInjury
    case trailerIssue
    case barnSafety
    case medical
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .riderFall: return "Rider fall"
        case .horseInjury: return "Horse injury/illness"
        case .trailerIssue: return "Trailer/transport issue"
        case .barnSafety: return "Barn safety incident"
        case .medical: return "Medical emergency"
        case .other: return "Other"
        }
    }
}

private struct IncidentReportEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var incidentDate: Date
    var typeRaw: String
    var horseName: String
    var location: String
    var reportedBy: String
    var summary: String
    var actionsTaken: String
    var witnesses: String
    var followUp: String
    var vetContacted: Bool
    var emergencyServicesContacted: Bool

    var type: IncidentType {
        get { IncidentType(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }
}

private struct EmergencyIncidentReportEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Horse.name) private var horses: [Horse]
    let onSave: (IncidentReportEntry) -> Void

    @State private var type: IncidentType = .other
    @State private var incidentDate = Date()
    @State private var selectedHorseID: UUID?
    @State private var location = ""
    @State private var reportedBy = ""
    @State private var summary = ""
    @State private var actionsTaken = ""
    @State private var witnesses = ""
    @State private var followUp = ""
    @State private var vetContacted = false
    @State private var emergencyServicesContacted = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Incident details") {
                    Picker("Type", selection: $type) {
                        ForEach(IncidentType.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    DatePicker("Date and time", selection: $incidentDate)
                    Picker("Horse", selection: $selectedHorseID) {
                        Text("Not horse-specific").tag(UUID?.none)
                        ForEach(horses) { horse in
                            Text(horse.name).tag(Optional(horse.id))
                        }
                    }
                    TextField("Location", text: $location)
                    TextField("Reported by", text: $reportedBy)
                }

                Section("Response") {
                    Toggle("Vet contacted", isOn: $vetContacted)
                    Toggle("Emergency services contacted", isOn: $emergencyServicesContacted)
                }

                Section("Summary") {
                    TextEditor(text: $summary)
                        .frame(minHeight: 120)
                }

                Section("Actions taken") {
                    TextEditor(text: $actionsTaken)
                        .frame(minHeight: 100)
                }

                Section("Witnesses") {
                    TextEditor(text: $witnesses)
                        .frame(minHeight: 80)
                }

                Section("Follow-up") {
                    TextEditor(text: $followUp)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("New Incident")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") {
                        let horseName = horses.first(where: { $0.id == selectedHorseID })?.name ?? ""
                        onSave(
                            IncidentReportEntry(
                                incidentDate: incidentDate,
                                typeRaw: type.rawValue,
                                horseName: horseName,
                                location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                                reportedBy: reportedBy.trimmingCharacters(in: .whitespacesAndNewlines),
                                summary: summary.trimmingCharacters(in: .whitespacesAndNewlines),
                                actionsTaken: actionsTaken.trimmingCharacters(in: .whitespacesAndNewlines),
                                witnesses: witnesses.trimmingCharacters(in: .whitespacesAndNewlines),
                                followUp: followUp.trimmingCharacters(in: .whitespacesAndNewlines),
                                vetContacted: vetContacted,
                                emergencyServicesContacted: emergencyServicesContacted
                            )
                        )
                        dismiss()
                    }
                    .disabled(summary.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct EmergencyIncidentReportDetailView: View {
    let report: IncidentReportEntry
    @State private var pdfURL: URL?

    private var reportText: String {
        var lines: [String] = []
        lines.append("Emergency Incident Report")
        lines.append("Type: \(report.type.title)")
        lines.append("Date: \(report.incidentDate.formatted(date: .abbreviated, time: .shortened))")
        if !report.horseName.isEmpty { lines.append("Horse: \(report.horseName)") }
        if !report.location.isEmpty { lines.append("Location: \(report.location)") }
        if !report.reportedBy.isEmpty { lines.append("Reported by: \(report.reportedBy)") }
        lines.append("Vet contacted: \(report.vetContacted ? "Yes" : "No")")
        lines.append("Emergency services contacted: \(report.emergencyServicesContacted ? "Yes" : "No")")
        lines.append("")
        lines.append("Summary")
        lines.append(report.summary)
        if !report.actionsTaken.isEmpty {
            lines.append("")
            lines.append("Actions taken")
            lines.append(report.actionsTaken)
        }
        if !report.witnesses.isEmpty {
            lines.append("")
            lines.append("Witnesses")
            lines.append(report.witnesses)
        }
        if !report.followUp.isEmpty {
            lines.append("")
            lines.append("Follow-up")
            lines.append(report.followUp)
        }
        return lines.joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("Report text") {
                Text(reportText)
                    .font(.caption)
                    .textSelection(.enabled)
            }

            Section("Share") {
                ShareLink(item: reportText) {
                    Label("Share text report", systemImage: "square.and.arrow.up")
                }

                Button {
                    do {
                        pdfURL = try IncidentReportPDF.makePDF(reportText: reportText)
                    } catch {
                        pdfURL = nil
                    }
                } label: {
                    Label("Generate PDF", systemImage: "doc.richtext")
                }

                if let pdfURL {
                    ShareLink(item: pdfURL) {
                        Label("Share PDF report", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Incident Detail")
    }
}

private enum IncidentReportPDF {
    static func makePDF(reportText: String) throws -> URL {
        #if canImport(UIKit)
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let margin: CGFloat = 36
        let contentRect = pageRect.insetBy(dx: margin, dy: margin)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { context in
            context.beginPage()

            let titleFont = UIFont.systemFont(ofSize: 20, weight: .semibold)
            let bodyFont = UIFont.systemFont(ofSize: 12, weight: .regular)
            let paragraph = NSMutableParagraphStyle()
            paragraph.lineBreakMode = .byWordWrapping

            var y = contentRect.minY

            let title = NSAttributedString(string: "Emergency Incident Report", attributes: [.font: titleFont])
            let titleRect = title.boundingRect(
                with: CGSize(width: contentRect.width, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            )
            title.draw(in: CGRect(x: contentRect.minX, y: y, width: contentRect.width, height: titleRect.height))
            y += titleRect.height + 12

            let body = NSAttributedString(
                string: reportText,
                attributes: [.font: bodyFont, .paragraphStyle: paragraph]
            )
            let bodyRect = body.boundingRect(
                with: CGSize(width: contentRect.width, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            )

            if y + bodyRect.height > contentRect.maxY {
                context.beginPage()
                y = contentRect.minY
            }

            body.draw(in: CGRect(x: contentRect.minX, y: y, width: contentRect.width, height: bodyRect.height))
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("HorseHQ-Incident-\(Int(Date().timeIntervalSince1970)).pdf")
        try data.write(to: url, options: Data.WritingOptions.atomic)
        return url
        #else
        throw NSError(domain: "IncidentReportPDF", code: -1, userInfo: [NSLocalizedDescriptionKey: "PDF export requires UIKit."])
        #endif
    }
}

private func decodeStorage<T: Decodable>(_ storage: String, as type: T.Type, fallback: T) -> T {
    guard let data = storage.data(using: .utf8) else { return fallback }
    return (try? JSONDecoder().decode(T.self, from: data)) ?? fallback
}

private func encodeStorage<T: Encodable>(_ value: T) -> String? {
    guard let data = try? JSONEncoder().encode(value) else { return nil }
    return String(data: data, encoding: .utf8)
}
