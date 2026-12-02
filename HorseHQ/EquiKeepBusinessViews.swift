import SwiftUI
import SwiftData

struct EquiKeepBusinessHubView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Barn operations") {
                    NavigationLink {
                        CareHistoryView()
                    } label: {
                        Label("Care histories", systemImage: "cross.case")
                    }

                    NavigationLink {
                        RecurringBillingView()
                    } label: {
                        Label("Recurring billing", systemImage: "arrow.triangle.2.circlepath")
                    }

                    NavigationLink {
                        BarnLocationsView()
                    } label: {
                        Label("Barn locations", systemImage: "mappin.and.ellipse")
                    }

                    NavigationLink {
                        CollaborationNotesView()
                    } label: {
                        Label("Notes & collaboration", systemImage: "note.text")
                    }
                }

                Section("Payment readiness") {
                    Label("Invoice tracking is local and ready for a payment-provider integration.", systemImage: "creditcard")
                    Text("Card, bank and Apple Pay collection require a merchant backend and credentials before they can be enabled safely.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Barn Management")
        }
    }
}

struct CareHistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CareHistoryEntry.performedDate, order: .reverse) private var entries: [CareHistoryEntry]
    @State private var showAdd = false

    var body: some View {
        List {
            if entries.isEmpty {
                ContentUnavailableView(
                    "No care history yet",
                    systemImage: "cross.case",
                    description: Text("Track farrier, vaccines, Coggins, medications, injections, dental, feed and veterinary care.")
                )
            }

            ForEach(entries) { entry in
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(entry.horseName).font(.headline)
                        Spacer()
                        Text(entry.category.rawValue)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Text(entry.performedDate, format: .dateTime.month().day().year())

                    if !entry.provider.isEmpty {
                        Text(entry.provider)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if let due = entry.nextDueDate {
                        Label("Next due \(due.formatted(date: .abbreviated, time: .omitted))", systemImage: "calendar.badge.clock")
                            .font(.caption)
                    }

                    if !entry.details.isEmpty {
                        Text(entry.details)
                            .font(.callout)
                    }
                }
                .padding(.vertical, 3)
            }
            .onDelete { offsets in
                offsets.map { entries[$0] }.forEach(modelContext.delete)
            }
        }
        .navigationTitle("Care History")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddCareHistorySheet()
        }
    }
}

private struct AddCareHistorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var horseName = ""
    @State private var category = CareHistoryCategory.veterinary
    @State private var performedDate = Date.now
    @State private var hasNextDue = false
    @State private var nextDueDate = Date.now
    @State private var provider = ""
    @State private var details = ""
    @State private var reference = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Horse") {
                    TextField("Horse name", text: $horseName)
                    Picker("Care type", selection: $category) {
                        ForEach(CareHistoryCategory.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                }

                Section("Care") {
                    DatePicker("Performed", selection: $performedDate, displayedComponents: .date)
                    TextField("Provider", text: $provider)
                    TextField("Lot / reference", text: $reference)
                    TextField("Notes", text: $details, axis: .vertical)
                        .lineLimit(2...5)
                }

                Section("Follow-up") {
                    Toggle("Has next due date", isOn: $hasNextDue)
                    if hasNextDue {
                        DatePicker("Next due", selection: $nextDueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("New Care Record")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(
                            CareHistoryEntry(
                                horseName: horseName,
                                category: category,
                                performedDate: performedDate,
                                nextDueDate: hasNextDue ? nextDueDate : nil,
                                provider: provider,
                                details: details,
                                lotOrReference: reference
                            )
                        )
                        dismiss()
                    }
                    .disabled(horseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct RecurringBillingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BillingRule.nextRunDate) private var rules: [BillingRule]
    @State private var showAdd = false
    @State private var generatedCount: Int?

    var body: some View {
        List {
            Section {
                NavigationLink {
                    CalendarBillingView()
                } label: {
                    Label("Calendar-based charges", systemImage: "calendar.badge.plus")
                }

                Button("Run due billing", systemImage: "play.circle") {
                    generatedCount = EquiKeepBillingEngine.runDueRules(rules: rules, in: modelContext)
                }
                .disabled(rules.allSatisfy { !$0.isActive || $0.nextRunDate > .now })

                if let generatedCount {
                    Text(generatedCount == 0 ? "No invoices were due." : "Generated \(generatedCount) invoice(s).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Recurring charges") {
                if rules.isEmpty {
                    ContentUnavailableView(
                        "No billing rules",
                        systemImage: "arrow.triangle.2.circlepath",
                        description: Text("Create recurring board, training or service charges.")
                    )
                }

                ForEach(rules) { rule in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(rule.title).font(.headline)
                            Spacer()
                            Text(rule.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                        }
                        Text(rule.clientName + (rule.horseName.isEmpty ? "" : " • " + rule.horseName))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Text(rule.cadence.rawValue)
                            Spacer()
                            Text("Next: \(rule.nextRunDate.formatted(date: .abbreviated, time: .omitted))")
                        }
                        .font(.caption)
                    }
                    .opacity(rule.isActive ? 1 : 0.55)
                    .swipeActions {
                        Button(rule.isActive ? "Pause" : "Resume") {
                            rule.isActive.toggle()
                        }
                        .tint(rule.isActive ? .orange : .green)
                    }
                }
                .onDelete { offsets in
                    offsets.map { rules[$0] }.forEach(modelContext.delete)
                }
            }
        }
        .navigationTitle("Recurring Billing")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddBillingRuleSheet()
        }
    }
}

private struct AddBillingRuleSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var clientName = ""
    @State private var horseName = ""
    @State private var title = "Monthly board"
    @State private var amount = 0.0
    @State private var cadence = BillingCadence.monthly
    @State private var nextRunDate = Date.now
    @State private var locationName = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Charge") {
                    TextField("Client", text: $clientName)
                    TextField("Horse", text: $horseName)
                    TextField("Description", text: $title)
                    TextField("Amount", value: $amount, format: .number)
                        .keyboardType(.decimalPad)
                }

                Section("Schedule") {
                    Picker("Cadence", selection: $cadence) {
                        ForEach(BillingCadence.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    DatePicker("First run", selection: $nextRunDate, displayedComponents: .date)
                    TextField("Location", text: $locationName)
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("New Billing Rule")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(
                            BillingRule(
                                clientName: clientName,
                                horseName: horseName,
                                title: title,
                                amount: amount,
                                cadence: cadence,
                                nextRunDate: nextRunDate,
                                locationName: locationName,
                                notes: notes
                            )
                        )
                        dismiss()
                    }
                    .disabled(clientName.isEmpty || title.isEmpty || amount <= 0)
                }
            }
        }
    }
}

struct BarnLocationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var locations: [BarnLocation]
    @State private var showAdd = false

    var body: some View {
        List {
            if locations.isEmpty {
                ContentUnavailableView(
                    "No locations",
                    systemImage: "mappin.and.ellipse",
                    description: Text("Add barns, show grounds and other operating locations.")
                )
            }

            ForEach(locations) { location in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(location.name).font(.headline)
                        if location.isPrimary {
                            Text("Primary")
                                .font(.caption2)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(.thinMaterial, in: Capsule())
                        }
                    }
                    if !location.address.isEmpty {
                        Text(location.address)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { offsets in
                offsets.map { locations[$0] }.forEach(modelContext.delete)
            }
        }
        .navigationTitle("Barn Locations")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddBarnLocationSheet()
        }
    }
}

private struct AddBarnLocationSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var address = ""
    @State private var notes = ""
    @State private var isPrimary = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Location name", text: $name)
                TextField("Address", text: $address)
                TextField("Notes", text: $notes, axis: .vertical)
                Toggle("Primary location", isOn: $isPrimary)
            }
            .navigationTitle("New Location")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(BarnLocation(name: name, address: address, notes: notes, isPrimary: isPrimary))
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct CollaborationNotesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CollaborationNote.createdAt, order: .reverse) private var notes: [CollaborationNote]
    @State private var showAdd = false

    var body: some View {
        List {
            if notes.isEmpty {
                ContentUnavailableView(
                    "No shared notes",
                    systemImage: "note.text",
                    description: Text("Connect notes to horses, clients, staff, events or the barn.")
                )
            }

            ForEach(notes) { note in
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        if note.isPinned {
                            Image(systemName: "pin.fill")
                        }
                        Text(note.title).font(.headline)
                        Spacer()
                        Text(note.createdAt, format: .dateTime.month().day())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if !note.body.isEmpty {
                        Text(note.body)
                    }

                    if !note.relatedName.isEmpty {
                        Text("\(note.relatedType): \(note.relatedName)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .swipeActions {
                    Button(note.isPinned ? "Unpin" : "Pin") {
                        note.isPinned.toggle()
                    }
                }
            }
            .onDelete { offsets in
                offsets.map { notes[$0] }.forEach(modelContext.delete)
            }
        }
        .navigationTitle("Collaboration")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add", systemImage: "plus") { showAdd = true }
            }
        }
        .sheet(isPresented: $showAdd) {
            AddCollaborationNoteSheet()
        }
    }
}

private struct AddCollaborationNoteSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var title = ""
    @State private var noteBody = ""
    @State private var relatedType = "Horse"
    @State private var relatedName = ""
    @State private var author = ""
    @State private var isPinned = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                TextField("Note", text: $noteBody, axis: .vertical)
                    .lineLimit(3...8)
                Picker("Related to", selection: $relatedType) {
                    Text("Horse").tag("Horse")
                    Text("Client").tag("Client")
                    Text("Staff").tag("Staff")
                    Text("Event").tag("Event")
                    Text("Barn").tag("Barn")
                }
                TextField("Name / event", text: $relatedName)
                TextField("Author", text: $author)
                Toggle("Pin note", isOn: $isPinned)
            }
            .navigationTitle("New Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(
                            CollaborationNote(
                                title: title,
                                body: noteBody,
                                relatedType: relatedType,
                                relatedName: relatedName,
                                author: author,
                                isPinned: isPinned
                            )
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}


struct CalendarBillingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var events: [EventItem]
    @Query private var links: [HorseClientLink]
    @Query private var rates: [ServiceRate]
    @Query private var markers: [BilledEventMarker]

    @State private var showLink = false
    @State private var showRate = false
    @State private var generatedCount: Int?

    var body: some View {
        List {
            Section {
                Button("Generate invoices from schedule", systemImage: "doc.badge.plus") {
                    generatedCount = EquiKeepCalendarBillingEngine.generateInvoices(
                        events: events,
                        links: links,
                        rates: rates,
                        billedMarkers: markers,
                        in: modelContext
                    )
                }
                .disabled(events.isEmpty || links.isEmpty || rates.isEmpty)

                if let generatedCount {
                    Text(generatedCount == 0 ? "No unbilled matching events were found." : "Generated \(generatedCount) invoice(s) from the schedule.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section("Horse to client") {
                ForEach(links) { link in
                    HStack {
                        Text(link.horseName)
                        Spacer()
                        Text(link.clientName)
                            .foregroundStyle(.secondary)
                    }
                }
                .onDelete { offsets in
                    offsets.map { links[$0] }.forEach(modelContext.delete)
                }

                Button("Link horse to client", systemImage: "link") {
                    showLink = true
                }
            }

            Section("Service rates") {
                ForEach(rates) { rate in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(rate.title).font(.headline)
                            Spacer()
                            Text(rate.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                        }
                        Text("Event type: \(rate.eventTypeRaw)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .opacity(rate.isActive ? 1 : 0.55)
                    .swipeActions {
                        Button(rate.isActive ? "Pause" : "Resume") {
                            rate.isActive.toggle()
                        }
                    }
                }
                .onDelete { offsets in
                    offsets.map { rates[$0] }.forEach(modelContext.delete)
                }

                Button("Add service rate", systemImage: "plus") {
                    showRate = true
                }
            }

            Section("Protection") {
                Text("\(markers.count) scheduled event(s) have billing ledger entries, preventing duplicate invoicing.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Calendar Billing")
        .sheet(isPresented: $showLink) {
            AddHorseClientLinkSheet()
        }
        .sheet(isPresented: $showRate) {
            AddServiceRateSheet()
        }
    }
}

private struct AddHorseClientLinkSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \ClientProfile.name) private var clients: [ClientProfile]

    @State private var horseName = ""
    @State private var clientName = ""

    var body: some View {
        NavigationStack {
            Form {
                if horses.isEmpty {
                    Text("Add a horse first.")
                } else {
                    Picker("Horse", selection: $horseName) {
                        Text("Select…").tag("")
                        ForEach(horses) { horse in
                            Text(horse.name).tag(horse.name)
                        }
                    }
                }

                if clients.isEmpty {
                    Text("Add a client first.")
                } else {
                    Picker("Client", selection: $clientName) {
                        Text("Select…").tag("")
                        ForEach(clients) { client in
                            Text(client.name).tag(client.name)
                        }
                    }
                }
            }
            .navigationTitle("Horse & Client")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(HorseClientLink(horseName: horseName, clientName: clientName))
                        dismiss()
                    }
                    .disabled(horseName.isEmpty || clientName.isEmpty)
                }
            }
        }
    }
}

private struct AddServiceRateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var events: [EventItem]

    @State private var eventTypeRaw = ""
    @State private var title = ""
    @State private var amount = 0.0

    private var eventTypes: [String] {
        Array(Set(events.map(\.typeRaw))).sorted()
    }

    var body: some View {
        NavigationStack {
            Form {
                if eventTypes.isEmpty {
                    TextField("Event type", text: $eventTypeRaw)
                } else {
                    Picker("Event type", selection: $eventTypeRaw) {
                        Text("Select…").tag("")
                        ForEach(eventTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                }
                TextField("Invoice description", text: $title)
                TextField("Amount", value: $amount, format: .number)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle("Service Rate")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(ServiceRate(eventTypeRaw: eventTypeRaw, title: title, amount: amount))
                        dismiss()
                    }
                    .disabled(eventTypeRaw.isEmpty || title.isEmpty || amount <= 0)
                }
            }
        }
    }
}
