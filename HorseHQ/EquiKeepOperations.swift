import SwiftUI
import SwiftData

@Model
final class ClientProfile {
    var id: UUID
    var name: String
    var email: String
    var phone: String
    var notes: String

    init(id: UUID = UUID(), name: String, email: String = "", phone: String = "", notes: String = "") {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.notes = notes
    }
}

@Model
final class StaffMember {
    var id: UUID
    var name: String
    var role: String
    var phone: String
    var preferredLanguage: String
    var isActive: Bool

    init(id: UUID = UUID(), name: String, role: String = "Staff", phone: String = "", preferredLanguage: String = "English", isActive: Bool = true) {
        self.id = id
        self.name = name
        self.role = role
        self.phone = phone
        self.preferredLanguage = preferredLanguage
        self.isActive = isActive
    }
}

@Model
final class InvoiceRecord {
    var id: UUID
    var clientName: String
    var horseName: String
    var title: String
    var amount: Double
    var issuedDate: Date
    var dueDate: Date
    var isPaid: Bool
    var notes: String

    init(id: UUID = UUID(), clientName: String, horseName: String = "", title: String, amount: Double, issuedDate: Date = .now, dueDate: Date = .now, isPaid: Bool = false, notes: String = "") {
        self.id = id
        self.clientName = clientName
        self.horseName = horseName
        self.title = title
        self.amount = amount
        self.issuedDate = issuedDate
        self.dueDate = dueDate
        self.isPaid = isPaid
        self.notes = notes
    }
}

@Model
final class BarnTask {
    var id: UUID
    var title: String
    var horseName: String
    var assignee: String
    var dueDate: Date
    var notes: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, horseName: String = "", assignee: String = "", dueDate: Date = .now, notes: String = "", isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.horseName = horseName
        self.assignee = assignee
        self.dueDate = dueDate
        self.notes = notes
        self.isCompleted = isCompleted
    }
}

struct EquiKeepOperationsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var clients: [ClientProfile]
    @Query private var staff: [StaffMember]
    @Query private var invoices: [InvoiceRecord]
    @Query private var tasks: [BarnTask]

    @State private var showAddClient = false
    @State private var showAddStaff = false
    @State private var showAddInvoice = false
    @State private var showAddTask = false

    var body: some View {
        NavigationStack {
            List {
                Section("Business tools") {
                    NavigationLink {
                        EquiKeepBusinessHubView()
                    } label: {
                        Label("Barn management", systemImage: "building.2.crop.circle")
                    }
                }

                Section("Clients") {
                    if clients.isEmpty { ContentUnavailableView("No clients yet", systemImage: "person.2") }
                    ForEach(clients) { client in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(client.name).font(.headline)
                            if !client.email.isEmpty { Text(client.email).font(.caption).foregroundStyle(.secondary) }
                        }
                    }
                    .onDelete { offsets in offsets.map { clients[$0] }.forEach(modelContext.delete) }
                }

                Section("Staff") {
                    if staff.isEmpty { ContentUnavailableView("No staff yet", systemImage: "person.badge.key") }
                    ForEach(staff) { member in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(member.name).font(.headline)
                                Text(member.role).font(.caption).foregroundStyle(.secondary)
                                Text(member.permissionSummary)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                            }
                            Spacer()
                            Text(member.preferredLanguage).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    .onDelete { offsets in offsets.map { staff[$0] }.forEach(modelContext.delete) }
                }

                Section("Invoices") {
                    if invoices.isEmpty { ContentUnavailableView("No invoices yet", systemImage: "doc.text") }
                    ForEach(invoices) { invoice in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(invoice.title).font(.headline)
                                Text(invoice.clientName + (invoice.horseName.isEmpty ? "" : " • " + invoice.horseName))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text(invoice.amount, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                                Button(invoice.isPaid ? "Paid" : "Mark Paid") { invoice.isPaid.toggle() }
                                    .buttonStyle(.borderless)
                                    .font(.caption)
                            }
                        }
                    }
                    .onDelete { offsets in offsets.map { invoices[$0] }.forEach(modelContext.delete) }
                }

                Section("Tasks & collaboration") {
                    if tasks.isEmpty { ContentUnavailableView("No tasks yet", systemImage: "checklist") }
                    ForEach(tasks) { task in
                        HStack {
                            Button { task.isCompleted.toggle() } label: {
                                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                            }
                            .buttonStyle(.plain)
                            VStack(alignment: .leading) {
                                Text(task.title).strikethrough(task.isCompleted)
                                if !task.assignee.isEmpty { Text(task.assignee).font(.caption).foregroundStyle(.secondary) }
                            }
                        }
                    }
                    .onDelete { offsets in offsets.map { tasks[$0] }.forEach(modelContext.delete) }
                }
            }
            .navigationTitle("Operations")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Client", systemImage: "person.badge.plus") { showAddClient = true }
                        Button("Staff member", systemImage: "person.crop.circle.badge.plus") { showAddStaff = true }
                        Button("Invoice", systemImage: "doc.badge.plus") { showAddInvoice = true }
                        Button("Task", systemImage: "checklist") { showAddTask = true }
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddClient) { AddClientSheet() }
            .sheet(isPresented: $showAddStaff) { AddStaffSheet() }
            .sheet(isPresented: $showAddInvoice) { AddInvoiceSheet() }
            .sheet(isPresented: $showAddTask) { AddTaskSheet() }
        }
    }
}

private struct AddClientSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                TextField("Email", text: $email).textContentType(.emailAddress)
                TextField("Phone", text: $phone).textContentType(.telephoneNumber)
            }
            .navigationTitle("New Client")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { modelContext.insert(ClientProfile(name: name, email: email, phone: phone)); dismiss() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct AddStaffSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var role = EquiKeepStaffRole.groom
    @State private var language = "English"

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                Picker("Role", selection: $role) {
                    ForEach(EquiKeepStaffRole.allCases) { item in
                        Text(item.rawValue).tag(item)
                    }
                }
                Text(role.permissionSummary)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Picker("Language", selection: $language) {
                    Text("English").tag("English")
                    Text("Spanish").tag("Spanish")
                }
            }
            .navigationTitle("New Staff Member")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { modelContext.insert(StaffMember(name: name, role: role.rawValue, preferredLanguage: language)); dismiss() }
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

private struct AddInvoiceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var client = ""
    @State private var horse = ""
    @State private var title = ""
    @State private var amount = 0.0
    @State private var dueDate = Date.now

    var body: some View {
        NavigationStack {
            Form {
                TextField("Client", text: $client)
                TextField("Horse", text: $horse)
                TextField("Description", text: $title)
                TextField("Amount", value: $amount, format: .number).keyboardType(.decimalPad)
                DatePicker("Due", selection: $dueDate, displayedComponents: .date)
            }
            .navigationTitle("New Invoice")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        modelContext.insert(InvoiceRecord(clientName: client, horseName: horse, title: title, amount: amount, dueDate: dueDate))
                        dismiss()
                    }
                    .disabled(client.isEmpty || title.isEmpty || amount <= 0)
                }
            }
        }
    }
}

private struct AddTaskSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var title = ""
    @State private var horse = ""
    @State private var assignee = ""
    @State private var dueDate = Date.now

    var body: some View {
        NavigationStack {
            Form {
                TextField("Task", text: $title)
                TextField("Horse", text: $horse)
                TextField("Assignee", text: $assignee)
                DatePicker("Due", selection: $dueDate)
            }
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { modelContext.insert(BarnTask(title: title, horseName: horse, assignee: assignee, dueDate: dueDate)); dismiss() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct EquiKeepAssistantView: View {
    @Query private var horses: [Horse]
    @Query private var careItems: [CareItem]
    @Query private var events: [EventItem]
    @Query private var invoices: [InvoiceRecord]
    @Query private var careHistory: [CareHistoryEntry]
    @Query private var billingRules: [BillingRule]
    @Query private var collaborationNotes: [CollaborationNote]

    @State private var question = ""
    @State private var answer = "Ask about horses, care, today's schedule, invoices, billing, or barn notes."
    @State private var isThinking = false
    @State private var aiStatus = EquiKeepFoundationAssistant.currentStatus()

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(
                            isThinking ? "EquiKeep is thinking…" : "Barn-aware assistant",
                            systemImage: isThinking ? "sparkles" : "checkmark.shield"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)

                        Text(aiStatus)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text(answer)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }

                HStack {
                    TextField("Ask EquiKeep…", text: $question)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.send)
                        .onSubmit(submitQuestion)

                    Button(action: submitQuestion) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.title2)
                    }
                    .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isThinking)
                }
            }
            .padding()
            .navigationTitle("EquiKeep Assistant")
        }
    }

    private func submitQuestion() {
        let submitted = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !submitted.isEmpty, !isThinking else { return }

        question = ""
        isThinking = true

        let snapshot = makeSnapshot()
        Task {
            let result = await EquiKeepFoundationAssistant.answer(
                question: submitted,
                snapshot: snapshot
            )

            aiStatus = result.status
            answer = result.text ?? localAnswer(for: submitted)
            isThinking = false
        }
    }

    private func makeSnapshot() -> EquiKeepAssistantSnapshot {
        let now = Date.now
        let calendar = Calendar.current
        let horizon = calendar.date(byAdding: .day, value: 30, to: now) ?? now

        let todayEvents = events
            .filter { calendar.isDate($0.startDate, inSameDayAs: now) }
            .map { "\($0.title) at \($0.startDate.formatted(date: .omitted, time: .shortened)); location: \($0.location)" }

        let upcomingCare = careItems
            .filter { item in
                guard let due = item.nextDue else { return false }
                return due >= calendar.startOfDay(for: now) && due <= horizon
            }
            .map { "\($0.title); due \($0.nextDue?.formatted(date: .abbreviated, time: .omitted) ?? "unknown")" }

        let careHistoryLines = careHistory.map {
            "\($0.horseName): \($0.category.rawValue) on \($0.performedDate.formatted(date: .abbreviated, time: .omitted)); next due \($0.nextDueDate?.formatted(date: .abbreviated, time: .omitted) ?? "none"); provider \($0.provider)"
        }

        let unpaid = invoices.filter { !$0.isPaid }.map {
            "\($0.clientName): \($0.title) \($0.amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))); due \($0.dueDate.formatted(date: .abbreviated, time: .omitted))"
        }

        let recurring = billingRules.filter(\.isActive).map {
            "\($0.clientName): \($0.title) \($0.amount.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD"))) \($0.cadence.rawValue); next \($0.nextRunDate.formatted(date: .abbreviated, time: .omitted))"
        }

        let notes = collaborationNotes.map {
            "\($0.title); \($0.relatedType) \($0.relatedName); \($0.body)"
        }

        return EquiKeepAssistantSnapshot(
            horses: horses.map { "\($0.name); breed \($0.breed); barn name \($0.barnName)" },
            todayEvents: todayEvents,
            upcomingCare: upcomingCare,
            careHistory: careHistoryLines,
            unpaidInvoices: unpaid,
            recurringBilling: recurring,
            collaborationNotes: notes
        )
    }

    private func localAnswer(for question: String) -> String {
        let q = question.lowercased()
        let now = Date.now
        let calendar = Calendar.current

        if q.contains("unpaid") || q.contains("invoice") {
            let open = invoices.filter { !$0.isPaid }
            let total = open.reduce(0) { $0 + $1.amount }
            return open.isEmpty
                ? "There are no unpaid invoices."
                : "\(open.count) unpaid invoice(s), totaling \(total.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))."
        }

        if q.contains("billing") || q.contains("recurring") {
            let active = billingRules.filter(\.isActive)
            return active.isEmpty
                ? "There are no active recurring billing rules."
                : "\(active.count) recurring billing rule(s) are active."
        }

        if q.contains("today") || q.contains("schedule") {
            let today = events.filter { calendar.isDate($0.startDate, inSameDayAs: now) }
            return today.isEmpty
                ? "Nothing is scheduled for today."
                : today.map { "• \($0.title) — \($0.startDate.formatted(date: .omitted, time: .shortened))" }.joined(separator: "\n")
        }

        if q.contains("due") || q.contains("care") {
            let upcoming = careItems.filter { item in
                guard let due = item.nextDue else { return false }
                return due <= calendar.date(byAdding: .day, value: 14, to: now) ?? now
            }
            return upcoming.isEmpty
                ? "No care items are due in the next 14 days."
                : upcoming.map { "• \($0.title): \($0.nextDue?.formatted(date: .abbreviated, time: .omitted) ?? "No date")" }.joined(separator: "\n")
        }

        if q.contains("horse") {
            return horses.isEmpty
                ? "No horses have been added yet."
                : "You have \(horses.count) horse(s): " + horses.map(\.name).sorted().joined(separator: ", ") + "."
        }

        if q.contains("note") {
            return collaborationNotes.isEmpty
                ? "There are no collaboration notes yet."
                : "\(collaborationNotes.count) collaboration note(s) are stored."
        }

        return "Apple Intelligence isn't available for this request right now. I can still answer direct questions about horses, upcoming care, today's schedule, invoices, recurring billing, and barn notes."
    }
}
