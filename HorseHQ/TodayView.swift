import SwiftUI
import SwiftData
#if canImport(Charts)
import Charts
#endif

struct TodayView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext
    @StateObject private var sessionManager = AppSessionManager.shared
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \CareItem.nextDue) private var careItems: [CareItem]
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @Query(sort: \DocumentItem.expiryDate) private var documents: [DocumentItem]
    @Query(sort: \RideLog.date) private var rides: [RideLog]
    @Query(sort: \Expense.date) private var expenses: [Expense]

    @State private var showAddHorse = false
    @State private var addEventPreset: EventType?
    @State private var showAddCare = false
    @AppStorage("today.showInsights") private var showInsights = true
    @AppStorage("today.showSpotlight") private var showSpotlight = true
    @AppStorage("today.showCareDue") private var showCareDue = true
    @AppStorage("today.showEvents") private var showEvents = true
    @AppStorage("today.showDocuments") private var showDocuments = true
    @AppStorage("today.showAffirmations") private var showAffirmations = true
    @AppStorage("today.horizonDays") private var horizonDays = 7
    @State private var affirmationDateKey = HorseAffirmation.dayKey(for: .now)
    @State private var affirmationIndex = HorseAffirmation.dailyIndex(for: .now)

    private var now: Date { .now }
    private var soon: Date { Calendar.current.date(byAdding: .day, value: horizonDays, to: now) ?? now }
    private var last30: Date { Calendar.current.date(byAdding: .day, value: -30, to: now) ?? now }
    private var monthStart: Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: now)) ?? now
    }

    private var dueCare: [CareItem] {
        careItems
            .filter { ($0.nextDue ?? .distantFuture) <= soon }
            .sorted { ($0.nextDue ?? .distantFuture) < ($1.nextDue ?? .distantFuture) }
    }

    private var upcomingEvents: [EventItem] {
        events.filter { $0.startDate >= now && $0.startDate <= soon }
    }

    private var upcomingLessons: [EventItem] {
        upcomingEvents.filter { $0.type == .lesson }
    }

    private var upcomingShows: [EventItem] {
        upcomingEvents.filter { $0.type == .show }
    }

    private var upcomingOtherEvents: [EventItem] {
        upcomingEvents.filter { $0.type != .lesson && $0.type != .show }
    }

    private var expiringDocs: [DocumentItem] {
        documents.filter { ($0.expiryDate ?? .distantFuture) <= soon }
    }

    private var rides30d: [RideLog] {
        rides.filter { $0.date >= last30 }
    }

    private var avgRideMinutes30d: Int {
        guard !rides30d.isEmpty else { return 0 }
        let total = rides30d.reduce(0) { $0 + $1.durationMinutes }
        return Int(round(Double(total) / Double(rides30d.count)))
    }

    private var careCompleted30d: Int {
        careItems.filter { ($0.lastCompleted ?? .distantPast) >= last30 }.count
    }

    private var monthSpend: Double {
        expenses.filter { $0.date >= monthStart }.reduce(0) { $0 + $1.amount }
    }

    private var currentAffirmation: HorseAffirmation {
        HorseAffirmation.all[affirmationIndex]
    }

    private var spotlightHorses: [Horse] {
        horses
            .filter { $0.isFavorite || $0.attentionSummary(referenceDate: now).level != .clear }
            .sorted { lhs, rhs in
                let lhsSummary = lhs.attentionSummary(referenceDate: now)
                let rhsSummary = rhs.attentionSummary(referenceDate: now)

                if lhsSummary.level != rhsSummary.level {
                    return lhsSummary.level.sortPriority < rhsSummary.level.sortPriority
                }
                if lhs.isFavorite != rhs.isFavorite {
                    return lhs.isFavorite && !rhs.isFavorite
                }
                if lhsSummary.score != rhsSummary.score {
                    return lhsSummary.score > rhsSummary.score
                }
                let comparison = lhs.name.localizedCaseInsensitiveCompare(rhs.name)
                if comparison == .orderedSame {
                    return lhs.id.uuidString < rhs.id.uuidString
                }
                return comparison == .orderedAscending
            }
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                List {
                    if !sessionManager.onboardingCompleted {
                        Section {
                            GlassCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    Label("Quick start before ads", systemImage: "sparkles")
                                        .font(.headline)

                                    Text("Set up the planner first. We hold ads until you have a moment to get oriented.")
                                        .foregroundStyle(.secondary)

                                    VStack(alignment: .leading, spacing: 8) {
                                        onboardingRow(
                                            title: "Add your first horse",
                                            isDone: !horses.isEmpty
                                        )
                                        onboardingRow(
                                            title: "Log one care item or event",
                                            isDone: !careItems.isEmpty || !events.isEmpty
                                        )
                                        onboardingRow(
                                            title: "Spend at least 30 seconds in the app",
                                            isDone: sessionManager.sessionDuration >= AdPolicy.bannerDelay
                                        )
                                    }

                                    HStack(spacing: 10) {
                                        if horses.isEmpty {
                                            Button("Add First Horse") {
                                                showAddHorse = true
                                            }
                                            .buttonStyle(.borderedProminent)
                                        }

                                        Button("Finish setup") {
                                            sessionManager.completeOnboarding()
                                        }
                                        .buttonStyle(.bordered)
                                    }
                                }
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }

                    Section {
                        GlassCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Your tack-trunk planner")
                                    .font(.headline)

                                LazyVGrid(
                                    columns: [GridItem(.adaptive(minimum: 92), spacing: 10)],
                                    alignment: .leading,
                                    spacing: 10
                                ) {
                                    metric("Care due", "\(dueCare.count)")
                                    metric("Lessons", "\(upcomingLessons.count)")
                                    metric("Shows", "\(upcomingShows.count)")
                                    metric("Docs", "\(expiringDocs.count)")
                                }

                                Divider().opacity(0.35)

                                Text("Grab-and-go actions")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                    TodayQuickAction(title: "Add Horse", systemImage: "hare.fill") {
                                        showAddHorse = true
                                    }
                                    TodayQuickAction(title: "Log Lesson", systemImage: "figure.equestrian.sports") {
                                        addEventPreset = .lesson
                                    }
                                    TodayQuickAction(title: "Log Show", systemImage: "rosette") {
                                        addEventPreset = .show
                                    }
                                    TodayQuickAction(title: "Log Care", systemImage: "cross.case.fill") {
                                        showAddCare = true
                                    }
                                }
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }

                    if showAffirmations {
                        Section {
                            GlassCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    Label("Daily barn affirmation", systemImage: "sparkles")
                                        .font(.headline)

                                    Text("\"\(currentAffirmation.text)\"")
                                        .font(.title3.weight(.semibold))
                                        .fixedSize(horizontal: false, vertical: true)

                                    Text(currentAffirmation.focus)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)

                                    Button("Another one") {
                                        showAnotherAffirmation()
                                    }
                                    .font(.subheadline.weight(.semibold))
                                }
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }

                    Section {
                        GlassCard {
                            HorseSuppliesAffiliateRow()
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }

                    if showSpotlight && !spotlightHorses.isEmpty {
                        Section("Horse spotlight") {
                            ForEach(Array(spotlightHorses.prefix(4))) { horse in
                                GlassCardRow {
                                    NavigationLink {
                                        HorseDetailView(horse: horse)
                                    } label: {
                                        TodayHorseSpotlightRow(
                                            horse: horse,
                                            summary: horse.attentionSummary(referenceDate: now)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    if showInsights {
                        Section {
                            GlassCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Insights (30 days)")
                                        .font(.headline)

                                    HStack(spacing: 10) {
                                        metric("Rides", "\(rides30d.count)")
                                        metric("Avg mins", "\(avgRideMinutes30d)")
                                        metric("Care done", "\(careCompleted30d)")
                                    }

                                    HStack(spacing: 10) {
                                        metric("Spend (month)", monthSpend, format: .currency(code: Locale.current.currency?.identifier ?? "USD"))
                                    }

                                    Divider().opacity(0.35)

                                    if #available(iOS 16.0, *) {
                                        InsightsCharts(rides: rides, expenses: expenses)
                                    } else {
                                        Text("Charts require iOS 16 or later.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }

                    if showCareDue && !dueCare.isEmpty {
                        Section("Care due (\(horizonDays) days)") {
                            ForEach(dueCare) { item in
                                GlassCardRow {
                                    CareRow(item: item, onDone: { markDone(item) })
                                }
                            }
                        }
                    }

                    if showEvents && !upcomingLessons.isEmpty {
                        Section("Lesson schedule (\(horizonDays) days)") {
                            ForEach(upcomingLessons) { ev in
                                GlassCardRow {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(ev.title).font(.headline)
                                        Text("\(ev.horse?.name ?? "—") • \(ev.type.displayName)")
                                        .foregroundStyle(.secondary)
                                        Text(ev.startDate.formatted(date: .abbreviated, time: .shortened))
                                            .foregroundStyle(.secondary)
                                        if !ev.location.isEmpty {
                                            Text(ev.location).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if showEvents && !upcomingShows.isEmpty {
                        Section("Horse shows (\(horizonDays) days)") {
                            ForEach(upcomingShows) { ev in
                                GlassCardRow {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(ev.title).font(.headline)
                                        Text("\(ev.horse?.name ?? "—") • \(ev.type.displayName)")
                                        .foregroundStyle(.secondary)
                                        Text(ev.startDate.formatted(date: .abbreviated, time: .shortened))
                                            .foregroundStyle(.secondary)
                                        if !ev.location.isEmpty {
                                            Text(ev.location).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if showEvents && !upcomingOtherEvents.isEmpty {
                        Section("Other events (\(horizonDays) days)") {
                            ForEach(upcomingOtherEvents) { ev in
                                GlassCardRow {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(ev.title).font(.headline)
                                        Text("\(ev.horse?.name ?? "—") • \(ev.type.displayName)")
                                        .foregroundStyle(.secondary)
                                        Text(ev.startDate.formatted(date: .abbreviated, time: .shortened))
                                            .foregroundStyle(.secondary)
                                        if !ev.location.isEmpty {
                                            Text(ev.location).foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if showDocuments && !expiringDocs.isEmpty {
                        Section("Documents expiring (\(horizonDays) days)") {
                            ForEach(expiringDocs) { doc in
                                GlassCardRow {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(doc.title).font(.headline)
                                        Text(doc.horse?.name ?? "—").foregroundStyle(.secondary)
                                        if let exp = doc.expiryDate {
                                            Text("Expires \(exp, style: .date)").foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if (!showCareDue || dueCare.isEmpty) &&
                        (!showEvents || upcomingEvents.isEmpty) &&
                        (!showDocuments || expiringDocs.isEmpty) &&
                        !showAffirmations {
                        Section {
                            GlassCard {
                                ContentUnavailableView(
                                    "Trunk is in order",
                                    systemImage: "checkmark.seal",
                                    description: Text("Nothing due in the next \(horizonDays) days.")
                                )
                            }
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .magicalListStyle()
                .navigationTitle("Planner")
                .task {
                    await NotificationManager.shared.requestAuthorizationIfNeeded()
                }
                .onAppear {
                    syncDailyAffirmationIfNeeded()
                    autoCompleteOnboardingIfNeeded()
                }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active else { return }
                    syncDailyAffirmationIfNeeded()
                    autoCompleteOnboardingIfNeeded()
                }
                .sheet(isPresented: $showAddHorse, onDismiss: handlePostActionTransition) {
                    AddEditHorseView()
                }
                .sheet(item: $addEventPreset, onDismiss: handlePostActionTransition) { preset in
                    AddEventView(presetType: preset)
                }
                .sheet(isPresented: $showAddCare, onDismiss: handlePostActionTransition) {
                    AddCareGlobalView()
                }
            }
        }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        GlassCard(padding: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(value).font(.title2.weight(.semibold))
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func metric(_ title: String, _ value: Double, format: FloatingPointFormatStyle<Double>.Currency) -> some View {
        GlassCard(padding: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(value, format: format).font(.title2.weight(.semibold))
                Text(title).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func markDone(_ item: CareItem) {
        let base = Date()
        item.lastCompleted = base
        item.nextDue = item.computeNextDue(from: base)
        Task { await NotificationManager.shared.upsertCare(item) }
        autoCompleteOnboardingIfNeeded()
        // subtle haptic
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }

    private func syncDailyAffirmationIfNeeded() {
        let dayKey = HorseAffirmation.dayKey(for: .now)
        if dayKey != affirmationDateKey {
            affirmationDateKey = dayKey
            affirmationIndex = HorseAffirmation.dailyIndex(for: .now)
        }
    }

    private func showAnotherAffirmation() {
        let total = HorseAffirmation.all.count
        guard total > 1 else { return }
        affirmationIndex = (affirmationIndex + 1) % total
    }

    private func onboardingRow(title: String, isDone: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isDone ? Color.green : .secondary)
            Text(title)
            Spacer()
        }
        .font(.subheadline)
    }

    private var hasMeaningfulSetup: Bool {
        !horses.isEmpty ||
        !careItems.isEmpty ||
        !events.isEmpty ||
        !documents.isEmpty ||
        !rides.isEmpty ||
        !expenses.isEmpty
    }

    private func autoCompleteOnboardingIfNeeded() {
        guard hasMeaningfulSetup else { return }
        sessionManager.completeOnboarding()
    }

    private func handlePostActionTransition() {
        autoCompleteOnboardingIfNeeded()
    }
}

private struct TodayQuickAction: View {
    @Environment(\.magicTheme) private var T
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(T.accent.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct TodayHorseSpotlightRow: View {
    let horse: Horse
    let summary: HorseAttentionSummary

    var body: some View {
        HStack(spacing: 12) {
            SpotlightAvatar(data: horse.photoData, fallback: horse.name)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(horse.name)
                        .font(.headline)

                    if horse.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.yellow)
                            .accessibilityHidden(true)
                    }
                }

                let meta = [horse.barnName, horse.breed]
                    .filter { !$0.isEmpty }
                    .joined(separator: " • ")

                if !meta.isEmpty {
                    Text(meta)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Label(summary.text, systemImage: summary.level.spotlightSymbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(summary.level.spotlightForegroundColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(summary.level.spotlightBackgroundColor, in: Capsule())
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }
}

private struct SpotlightAvatar: View {
    let data: Data?
    let fallback: String

    var body: some View {
        Group {
            #if canImport(UIKit)
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                fallbackView
            }
            #else
            fallbackView
            #endif
        }
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var fallbackView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.thinMaterial)
            Text(String(fallback.prefix(1)).uppercased())
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }
}

private extension AttentionLevel {
    var spotlightSymbolName: String {
        switch self {
        case .urgent: return "exclamationmark.triangle.fill"
        case .watch: return "clock.badge.exclamationmark.fill"
        case .clear: return "checkmark.circle.fill"
        }
    }

    var spotlightForegroundColor: Color {
        switch self {
        case .urgent: return .red
        case .watch: return .orange
        case .clear: return .green
        }
    }

    var spotlightBackgroundColor: Color {
        switch self {
        case .urgent: return .red.opacity(0.12)
        case .watch: return .orange.opacity(0.14)
        case .clear: return .green.opacity(0.14)
        }
    }
}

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

@available(iOS 16.0, *)
private struct InsightsCharts: View {
    let rides: [RideLog]
    let expenses: [Expense]

    private var rideSeries: [CountPoint] {
        let cal = Calendar.current
        let now = Date()
        let start = cal.date(byAdding: .day, value: -42, to: now) ?? now

        var buckets: [Date: Int] = [:]
        for offset in 0..<6 {
            if let weekStart = cal.date(byAdding: .weekOfYear, value: -offset, to: cal.startOfDay(for: now)) {
                buckets[cal.startOfDay(for: weekStart)] = 0
            }
        }

        for ride in rides where ride.date >= start {
            let week = cal.dateInterval(of: .weekOfYear, for: ride.date)?.start ?? cal.startOfDay(for: ride.date)
            buckets[cal.startOfDay(for: week), default: 0] += 1
        }

        return buckets.keys.sorted().map { CountPoint(date: $0, value: buckets[$0] ?? 0) }
    }

    private var spendSeries: [AmountPoint] {
        let cal = Calendar.current
        let now = Date()
        var buckets: [Date: Double] = [:]
        for offset in 0..<6 {
            if let monthStart = cal.date(byAdding: .month, value: -offset, to: now) {
                let start = cal.date(from: cal.dateComponents([.year, .month], from: monthStart)) ?? monthStart
                buckets[start] = 0
            }
        }

        for exp in expenses {
            let start = cal.date(from: cal.dateComponents([.year, .month], from: exp.date)) ?? exp.date
            if buckets[start] != nil {
                buckets[start, default: 0] += exp.amount
            }
        }

        return buckets.keys.sorted().map { AmountPoint(date: $0, value: buckets[$0] ?? 0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trends")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if rideSeries.allSatisfy({ $0.value == 0 }) && spendSeries.allSatisfy({ $0.value == 0 }) {
                Text("Add rides or expenses to see trends.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Chart {
                    ForEach(rideSeries) { p in
                        BarMark(
                            x: .value("Week", p.date, unit: .weekOfYear),
                            y: .value("Rides", p.value)
                        )
                        .foregroundStyle(Color.white.opacity(0.5))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .frame(height: 120)

                Chart {
                    ForEach(spendSeries) { p in
                        LineMark(
                            x: .value("Month", p.date, unit: .month),
                            y: .value("Spend", p.value)
                        )
                        .interpolationMethod(.catmullRom)
                        .foregroundStyle(Color.white.opacity(0.7))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .frame(height: 120)
            }
        }
    }
}

private struct CountPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Int
}

private struct AmountPoint: Identifiable {
    let id = UUID()
    let date: Date
    let value: Double
}

private struct HorseAffirmation: Identifiable {
    let id: String
    let text: String
    let focus: String

    static let all: [HorseAffirmation] = [
        HorseAffirmation(id: "steady", text: "Steady hands and clear timing build trust one ride at a time.", focus: "Focus: consistency over perfection."),
        HorseAffirmation(id: "smallwins", text: "Small wins in the saddle are still wins worth keeping.", focus: "Focus: reward progress, not speed."),
        HorseAffirmation(id: "present", text: "Today, I ride the horse I have with patience and respect.", focus: "Focus: stay present and fair."),
        HorseAffirmation(id: "foundation", text: "Strong basics create confident horses and confident riders.", focus: "Focus: basics first, always."),
        HorseAffirmation(id: "calm", text: "My calm energy helps my horse find calm energy.", focus: "Focus: breathe before each cue."),
        HorseAffirmation(id: "partnership", text: "Partnership is built in daily care, not only in big show moments.", focus: "Focus: care routines matter."),
        HorseAffirmation(id: "resilience", text: "A hard day is data, not defeat.", focus: "Focus: learn and adjust."),
        HorseAffirmation(id: "timing", text: "Good timing makes light aids possible.", focus: "Focus: ask softly, release quickly."),
        HorseAffirmation(id: "forward", text: "Forward and relaxed creates room for everything else.", focus: "Focus: rhythm before precision."),
        HorseAffirmation(id: "gratitude", text: "I am grateful for this horse, this day, and this chance to improve.", focus: "Focus: gratitude supports confidence."),
        HorseAffirmation(id: "owner", text: "Good horse ownership is leadership, even when no one is watching.", focus: "Focus: details protect your horse."),
        HorseAffirmation(id: "patience", text: "Patience now saves setbacks later.", focus: "Focus: give learning time."),
        HorseAffirmation(id: "safety", text: "Safety habits are performance habits.", focus: "Focus: check tack, check plan, then ride."),
        HorseAffirmation(id: "effort", text: "I can ask for effort while still being kind.", focus: "Focus: clear standards, clear release.")
    ]

    static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func dailyIndex(for date: Date) -> Int {
        guard !all.isEmpty else { return 0 }
        let dayNumber = Int(Calendar.current.startOfDay(for: date).timeIntervalSinceReferenceDate / 86_400)
        return abs(dayNumber) % all.count
    }
}

private struct AddCareGlobalView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("notif.default.care.enabled") private var defaultReminderEnabled: Bool = true
    @AppStorage("notif.default.care.offset") private var defaultReminderOffsetMinutes: Int = 30

    @State private var selectedHorseID: UUID?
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
    @State private var didApplyDefaults = false

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Horse") {
                        Picker("Horse", selection: $selectedHorseID) {
                            Text("Select…").tag(UUID?.none)
                            ForEach(horses) { h in
                                Text(h.name).tag(Optional(h.id))
                            }
                        }
                    }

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
                .navigationTitle("Add Care")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Button("Cancel", systemImage: "xmark") { dismiss() } }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(selectedHorseID == nil || title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear { applyDefaultReminderIfNeeded() }
            }
        }
    }

    private func save() {
        guard let id = selectedHorseID,
              let horse = horses.first(where: { $0.id == id }) else { return }

        let item = CareItem(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            category: category,
            instructions: instructions,
            nextDue: hasDue ? nextDue : nil,
            scheduleLabel: scheduleLabel.trimmingCharacters(in: .whitespacesAndNewlines),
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

        dismiss()
    }

    private func applyDefaultReminderIfNeeded() {
        guard !didApplyDefaults else { return }
        didApplyDefaults = true
        reminderEnabled = defaultReminderEnabled
        reminderOffsetMinutes = max(0, defaultReminderOffsetMinutes)
    }
}

private struct CareRow: View {
    @Environment(\.magicTheme) private var T
    let item: CareItem
    let onDone: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title).font(.headline)

                Text(item.horse?.name ?? "—")
                    .foregroundStyle(.secondary)

                if let d = item.nextDue {
                    HStack(spacing: 8) {
                        Text(d, style: .date).foregroundStyle(.secondary)
                        statusPill(for: d)
                    }
                }
            }

            Spacer()

            Button {
                onDone()
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(T.accent)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mark done")
        }
    }

    private func statusPill(for due: Date) -> some View {
        let now = Date()
        let soon = Calendar.current.date(byAdding: .day, value: 2, to: now) ?? now

        if due < now {
            return AnyView(StatusPill(text: "Overdue", style: .overdue))
        } else if due <= soon {
            return AnyView(StatusPill(text: "Soon", style: .dueSoon))
        } else {
            return AnyView(StatusPill(text: "Scheduled", style: .normal))
        }
    }
}
