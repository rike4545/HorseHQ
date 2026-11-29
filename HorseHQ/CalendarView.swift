//
//  CalendarView.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @AppStorage("calendar.filter") private var filterStorage = CalendarFilter.upcoming.rawValue

    @State private var showAdd = false
    @State private var searchText = ""
    @State private var filter: CalendarFilter = .upcoming
    @State private var editingEvent: EventItem?

    enum CalendarFilter: String, CaseIterable, Identifiable {
        case upcoming = "Upcoming"
        case past = "Past"
        case all = "All"
        var id: String { rawValue }
    }

    private var filteredEvents: [EventItem] {
        let now = Date()
        let byFilter: [EventItem] = events.filter { ev in
            switch filter {
            case .upcoming: return ev.startDate >= now
            case .past: return ev.startDate < now
            case .all: return true
            }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let bySearch = query.isEmpty ? byFilter : byFilter.filter { ev in
            let haystack = [
                ev.title,
                ev.horse?.name ?? "",
                ev.type.displayName,
                ev.location,
                ev.notes
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query)
        }

        if filter == .past {
            return bySearch.sorted { $0.startDate > $1.startDate }
        }
        return bySearch.sorted { $0.startDate < $1.startDate }
    }

    private var sections: [(date: Date, items: [EventItem])] {
        let grouped = Dictionary(grouping: filteredEvents) { Calendar.current.startOfDay(for: $0.startDate) }
        let rowSort: (EventItem, EventItem) -> Bool = filter == .past
            ? { $0.startDate > $1.startDate }
            : { $0.startDate < $1.startDate }

        let days: [Date]
        if filter == .past {
            days = grouped.keys.sorted(by: >)
        } else {
            days = grouped.keys.sorted()
        }
        return days.map { day in
            let items = grouped[day]?.sorted(by: rowSort) ?? []
            return (day, items)
        }
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                List {
                    Section {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Filter events", systemImage: "line.3.horizontal.decrease.circle")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.secondary)

                                Picker("Filter", selection: $filter) {
                                    ForEach(CalendarFilter.allCases) { f in
                                        Text(f.rawValue).tag(f)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section {
                        GlassCard {
                            HorseSuppliesAffiliateRow()
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    if events.isEmpty {
                        Section {
                            GlassCard {
                                ContentUnavailableView(
                                    "No events yet",
                                    systemImage: "calendar.badge.plus",
                                    description: Text("Add lessons, horse shows, care appointments, and travel dates in one place.")
                                )
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    } else if filteredEvents.isEmpty {
                        Section {
                            GlassCard {
                                ContentUnavailableView(
                                    "No matching events",
                                    systemImage: "calendar.badge.exclamationmark",
                                    description: Text("Try a different search or filter.")
                                )
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    } else {
                        ForEach(sections, id: \.date) { section in
                            Section(header: Text(section.date, style: .date)) {
                                ForEach(section.items) { ev in
                                    CalendarRow {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(ev.title).font(.headline)
                                            Text("\(ev.horse?.name ?? "—") • \(ev.type.displayName)")
                                                .foregroundStyle(.secondary)
                                            Text(eventTimeRange(ev))
                                                .foregroundStyle(.secondary)
                                            if !ev.location.isEmpty {
                                                Text(ev.location).foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button {
                                            editingEvent = ev
                                        } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        .tint(.blue)

                                        Button(role: .destructive) {
                                            deleteEvent(ev)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .magicalListStyle()
                .navigationTitle("Calendar")
                .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search events")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showAdd = true } label: {
                            Image(systemName: "plus")
                                .font(.headline.weight(.bold))
                                .frame(width: 38, height: 38)
                                .background(.ultraThinMaterial, in: Circle())
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                                )
                        }
                    }
                }
                .sheet(isPresented: $showAdd) {
                    AddEventView()
                }
                .sheet(item: $editingEvent) { ev in
                    AddEventView(event: ev)
                }
            }
        }
        .onAppear {
            filter = CalendarFilter(rawValue: filterStorage) ?? .upcoming
        }
        .onChange(of: filter) { _, newValue in
            filterStorage = newValue.rawValue
        }
    }

    private func deleteEvent(_ ev: EventItem) {
        Task { await NotificationManager.shared.cancel(id: "event-\(ev.id.uuidString)") }
        modelContext.delete(ev)
    }

    private func eventTimeRange(_ ev: EventItem) -> String {
        if ev.endDate > ev.startDate {
            return "\(ev.startDate.formatted(date: .abbreviated, time: .shortened)) – \(ev.endDate.formatted(date: .omitted, time: .shortened))"
        }
        return ev.startDate.formatted(date: .abbreviated, time: .shortened)
    }
}

struct AddEventView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("notif.default.event.enabled") private var defaultReminderEnabled: Bool = true
    @AppStorage("notif.default.event.offset") private var defaultReminderOffsetMinutes: Int = 60

    private let eventToEdit: EventItem?
    private let presetType: EventType?

    @State private var selectedHorseID: UUID?
    @State private var title: String = ""
    @State private var type: EventType = .other
    @State private var start: Date = .now
    @State private var hasEnd: Bool = false
    @State private var end: Date = .now
    @State private var location: String = ""
    @State private var notes: String = ""
    @State private var reminderEnabled: Bool = false
    @State private var reminderOffsetMinutes: Int = 60
    @State private var didLoad: Bool = false

    init(event: EventItem? = nil, presetType: EventType? = nil) {
        self.eventToEdit = event
        self.presetType = presetType
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Basics") {
                        Picker("Horse", selection: $selectedHorseID) {
                            Text("Select…").tag(UUID?.none)
                            ForEach(horses) { h in
                                Text(h.name).tag(Optional(h.id))
                            }
                        }
                        TextField("Title", text: $title)
                        Picker("Type", selection: $type) {
                            ForEach(EventType.allCases) { t in
                                Text(t.displayName).tag(t)
                            }
                        }
                    }

                    Section("When / Where") {
                        DatePicker("Start", selection: $start, displayedComponents: [.date, .hourAndMinute])
                        Toggle("Has end time", isOn: $hasEnd)
                        if hasEnd {
                            DatePicker("End", selection: $end, displayedComponents: [.date, .hourAndMinute])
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
                .navigationTitle(navTitle)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(selectedHorseID == nil || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { loadIfEditing() }
                .onChange(of: start) { _, _ in adjustEndIfNeeded() }
                .onChange(of: end) { _, _ in adjustEndIfNeeded() }
                .onChange(of: hasEnd) { _, newValue in
                    if !newValue { end = start }
                }
                .onChange(of: type) { _, newValue in
                    guard eventToEdit == nil else { return }
                    if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        title = newValue.suggestedTitle
                    }
                }
            }
        }
    }

    private func save() {
        guard let id = selectedHorseID,
              let horse = horses.first(where: { $0.id == id }) else { return }

        let finalEnd = hasEnd ? max(end, start) : start
        let finalTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)

        if let ev = eventToEdit {
            ev.title = finalTitle
            ev.type = type
            ev.startDate = start
            ev.endDate = finalEnd
            ev.location = finalLocation
            ev.notes = notes
            ev.reminderEnabled = reminderEnabled
            ev.reminderOffsetMinutes = reminderOffsetMinutes
            ev.horse = horse
            Task {
                await NotificationManager.shared.requestAuthorizationIfNeeded()
                if ev.reminderEnabled {
                    await NotificationManager.shared.upsertEvent(ev)
                } else {
                    await NotificationManager.shared.cancel(id: "event-\(ev.id.uuidString)")
                }
            }
        } else {
            let ev = EventItem(
                title: finalTitle,
                type: type,
                startDate: start,
                endDate: finalEnd,
                location: finalLocation,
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
        }

        dismiss()
    }

    private func loadIfEditing() {
        guard !didLoad else { return }
        didLoad = true
        guard let ev = eventToEdit else {
            reminderEnabled = defaultReminderEnabled
            reminderOffsetMinutes = max(0, defaultReminderOffsetMinutes)
            if let presetType {
                type = presetType
                title = presetType.suggestedTitle
            }
            return
        }
        selectedHorseID = ev.horse?.id
        title = ev.title
        type = ev.type
        start = ev.startDate
        if ev.endDate > ev.startDate {
            hasEnd = true
            end = ev.endDate
        } else {
            hasEnd = false
            end = ev.startDate
        }
        location = ev.location
        notes = ev.notes
        reminderEnabled = ev.reminderEnabled
        reminderOffsetMinutes = ev.reminderOffsetMinutes
    }

    private func adjustEndIfNeeded() {
        guard hasEnd else { return }
        if end < start {
            end = start
        }
    }

    private var navTitle: String {
        if eventToEdit != nil { return NSLocalizedString("Edit Event", comment: "Edit event screen title") }
        if let presetType {
            return String(format: NSLocalizedString("Add %@", comment: "Add item screen title"), presetType.displayName)
        }
        return NSLocalizedString("Add Event", comment: "Add event screen title")
    }
}

private struct CalendarRow<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        GlassCard { content }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}
