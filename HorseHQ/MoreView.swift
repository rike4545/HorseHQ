//
//  MoreView.swift
//  HorseHQ
//
//  Polished More tab — no placeholders
//  Swift 6 • iOS 17+
//

import SwiftUI
import Foundation
import SwiftData
import UniformTypeIdentifiers
import UserNotifications
#if canImport(UIKit)
import UIKit
#endif

struct MoreView: View {
    @AppStorage("profile.mode") private var profileModeRaw = AppProfileMode.owner.rawValue

    private var profileMode: AppProfileMode {
        AppProfileMode.from(storageValue: profileModeRaw)
    }

    var body: some View {
        MagicalScreen {
            NavigationStack {
                List {

                    Section("Trunk compartments") {
                        HQGlassRow {
                            NavigationLink {
                                EmergencyCardView()
                            } label: {
                                Label("Emergency card", systemImage: "cross.case")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                InventoryView()
                            } label: {
                                Label("Inventory & supplies", systemImage: "shippingbox")
                            }
                        }

                        if profileMode == .trainer {
                            HQGlassRow {
                                NavigationLink {
                                    ExportCenterView()
                                } label: {
                                    Label("Exports & backups", systemImage: "square.and.arrow.up")
                                }
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("Owner essentials") {
                        HQGlassRow {
                            NavigationLink {
                                BarnWhiteboardView()
                            } label: {
                                Label("Barn whiteboard", systemImage: "square.text.square")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                DailyCareBoardView()
                            } label: {
                                Label("Daily care board", systemImage: "checklist")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                HorseHealthTimelineView()
                            } label: {
                                Label("Horse health timeline", systemImage: "stethoscope")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                MedicationPlannerView()
                            } label: {
                                Label("Medication planner", systemImage: "pills")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                DocumentVaultPlusView()
                            } label: {
                                Label("Document vault+", systemImage: "folder.badge.person.crop")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                RideProgressJournalView()
                            } label: {
                                Label("Ride progress journal", systemImage: "book.closed")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                BodyConditionWeightTrackerView()
                            } label: {
                                Label("Body condition & weight", systemImage: "chart.line.uptrend.xyaxis")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                FeedHayPlannerView()
                            } label: {
                                Label("Feed & hay planner", systemImage: "leaf")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                BoardingCostPlannerView()
                            } label: {
                                Label("Boarding cost planner", systemImage: "building.2")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                ExpenseSnapshotView()
                            } label: {
                                Label("Expense snapshot", systemImage: "dollarsign.circle")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                ReceiptScanExpenseView()
                            } label: {
                                Label("Receipt scan expense", systemImage: "camera.viewfinder")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                GoalTrackerView()
                            } label: {
                                Label("Goal tracker", systemImage: "target")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                TrailLeisureModeView()
                            } label: {
                                Label("Trail & leisure mode", systemImage: "figure.outdoor.cycle")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                BarnShareView()
                            } label: {
                                Label("Barn share", systemImage: "person.2")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                CaregiverHandoffPassView()
                            } label: {
                                Label("Caregiver handoff pass", systemImage: "person.badge.shield.checkmark")
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("Optional performance tools") {
                        HQGlassRow {
                            NavigationLink {
                                ShowModeView()
                            } label: {
                                Label("Show mode", systemImage: "rosette")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                BarnWeatherRideRiskView()
                            } label: {
                                Label("Barn weather + ride risk", systemImage: "cloud.sun.bolt")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                MedicationWithdrawalTimerView()
                            } label: {
                                Label("Medication + withdrawal timer", systemImage: "hourglass.badge.plus")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                TravelModeView()
                            } label: {
                                Label("Travel mode", systemImage: "truck.box")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                ShowPackBuilderView()
                            } label: {
                                Label("Show pack builder", systemImage: "shippingbox.and.arrow.backward")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                FarrierCycleAssistantView()
                            } label: {
                                Label("Farrier cycle assistant", systemImage: "hammer")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                TrailerReadinessLogView()
                            } label: {
                                Label("Trailer readiness log", systemImage: "truck.box")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                EmergencyDrillModeView()
                            } label: {
                                Label("Emergency drill mode", systemImage: "bolt.shield")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                RulesMembershipReadinessView()
                            } label: {
                                Label("Rules & membership readiness", systemImage: "checklist.checked")
                            }
                        }

                        HQGlassRow {
                            NavigationLink {
                                AssociationRenewalsView()
                            } label: {
                                Label("Association renewals", systemImage: "rosette")
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("Barn alerts") {
                        HQGlassRow {
                            NotificationSettingsCard()
                        }

                        HQGlassRow {
                            NavigationLink {
                                EmergencyIncidentReportView()
                            } label: {
                                Label("Emergency incident report", systemImage: "exclamationmark.bubble")
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("Tack room setup") {
                        HQGlassRow {
                            NavigationLink {
                                SettingsView()
                            } label: {
                                Label("Trunk setup & personalization", systemImage: "paintbrush.pointed")
                            }
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("About") {
                        HQGlassRow {
                            AboutCard()
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)

                    Section("Barn partners") {
                        HQGlassRow {
                            HorseSuppliesAffiliateRow()
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                .magicalListStyle()
                .navigationTitle("Trunk")
            }
        }
    }
}

private struct SettingsView: View {
    @AppStorage("profile.mode") private var profileModeRaw = AppProfileMode.owner.rawValue
    @AppStorage("appearance.mode") private var appearanceModeRaw = PreferredAppearance.system.rawValue
    @AppStorage("appearance.theme") private var themePresetRaw = MagicThemePreset.celestial.rawValue
    @AppStorage(ThemeCustomization.enabledStorageKey) private var customThemeEnabled = false
    @AppStorage("appearance.theme.custom.accent") private var customAccentHex = ""
    @AppStorage("appearance.theme.custom.glow") private var customGlowHex = ""
    @AppStorage("appearance.theme.custom.bgTop") private var customBgTopHex = ""
    @AppStorage("appearance.theme.custom.bgBottom") private var customBgBottomHex = ""
    @AppStorage("appearance.theme.custom.auroraA") private var customAuroraAHex = ""
    @AppStorage("appearance.theme.custom.auroraB") private var customAuroraBHex = ""
    @AppStorage("ui.readability.textSize") private var readabilityTextSizeRaw = ReadabilityTextSize.system.rawValue
    @AppStorage("ui.readability.highContrastCards") private var highContrastCards = false
    @AppStorage("ui.readability.reduceBackgroundEffects") private var reduceBackgroundEffects = false
    @AppStorage("ui.accessibility.largeTapTargets") private var largeTapTargets = false
    @AppStorage("ui.accessibility.boldText") private var boldAccessibilityText = false
    @AppStorage("app.locale.region") private var localeRegionRaw = AppLocaleRegion.system.rawValue
    @AppStorage("today.showInsights") private var showInsights = true
    @AppStorage("today.showCareDue") private var showCareDue = true
    @AppStorage("today.showEvents") private var showEvents = true
    @AppStorage("today.showDocuments") private var showDocuments = true
    @AppStorage("today.showAffirmations") private var showAffirmations = true
    @AppStorage("today.horizonDays") private var horizonDays = 7

    private var selectedAppearanceBinding: Binding<PreferredAppearance> {
        Binding(
            get: { PreferredAppearance.from(storageValue: appearanceModeRaw) },
            set: { appearanceModeRaw = $0.rawValue }
        )
    }

    private var selectedProfileModeBinding: Binding<AppProfileMode> {
        Binding(
            get: { AppProfileMode.from(storageValue: profileModeRaw) },
            set: { profileModeRaw = $0.rawValue }
        )
    }

    private var selectedThemeBinding: Binding<MagicThemePreset> {
        Binding(
            get: { MagicThemePreset.from(storageValue: themePresetRaw) },
            set: { themePresetRaw = $0.rawValue }
        )
    }

    private var selectedReadabilityTextSizeBinding: Binding<ReadabilityTextSize> {
        Binding(
            get: { ReadabilityTextSize.from(storageValue: readabilityTextSizeRaw) },
            set: { readabilityTextSizeRaw = $0.rawValue }
        )
    }

    private var selectedLocaleRegionBinding: Binding<AppLocaleRegion> {
        Binding(
            get: { AppLocaleRegion.from(storageValue: localeRegionRaw) },
            set: { localeRegionRaw = $0.rawValue }
        )
    }

    private var baseTheme: MagicTheme {
        MagicThemePreset.from(storageValue: themePresetRaw).theme
    }

    var body: some View {
        List {
            Section("Profile mode") {
                Picker("Mode", selection: selectedProfileModeBinding) {
                    ForEach(AppProfileMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                Text("Owner keeps essentials front and center; trainer mode adds business-facing tools.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Trunk style") {
                Picker("Appearance", selection: selectedAppearanceBinding) {
                    ForEach(PreferredAppearance.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Theme", selection: selectedThemeBinding) {
                    ForEach(MagicThemePreset.allCases) { preset in
                        Text(preset.title).tag(preset)
                    }
                }

                Button("Switch to classic tack-room look") {
                    themePresetRaw = MagicThemePreset.midnight.rawValue
                    customThemeEnabled = false
                }

                Text("Celestial Horse is the most magical style. You can switch themes anytime.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Readable tack notes") {
                Picker("Text size", selection: selectedReadabilityTextSizeBinding) {
                    ForEach(ReadabilityTextSize.allCases) { option in
                        Text(option.title).tag(option)
                    }
                }

                Toggle("High-contrast cards", isOn: $highContrastCards)
                Toggle("Reduce background effects", isOn: $reduceBackgroundEffects)

                Text("Tune text and contrast so barn-day planning stays easy to scan.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Accessibility") {
                Toggle("Large tap targets", isOn: $largeTapTargets)
                Toggle("Bold interface text", isOn: $boldAccessibilityText)

                Button("Use accessibility starter preset") {
                    largeTapTargets = true
                    boldAccessibilityText = true
                    highContrastCards = true
                    reduceBackgroundEffects = true
                    readabilityTextSizeRaw = ReadabilityTextSize.extraLarge.rawValue
                }

                Button("Reset accessibility add-ons") {
                    largeTapTargets = false
                    boldAccessibilityText = false
                }
                .foregroundStyle(.red)

                Text("Adds larger controls and heavier text while keeping your horse-trunk theme.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Leather & brass colors") {
                Toggle("Use custom colors", isOn: $customThemeEnabled)

                if customThemeEnabled {
                    ForEach(ThemeColorSlot.allCases) { slot in
                        ColorPicker(slot.title, selection: colorBinding(for: slot), supportsOpacity: true)
                    }

                    Button("Reset custom colors") {
                        resetCustomColors()
                    }
                    .foregroundStyle(.red)
                }

                Text("Personalize every major trunk color used throughout the app.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Localization") {
                Picker("Region", selection: selectedLocaleRegionBinding) {
                    ForEach(AppLocaleRegion.allCases) { region in
                        Text(region.title).tag(region)
                    }
                }

                Text("Adjusts locale formatting for dates, times, and currencies.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Planner board") {
                Stepper("Look-ahead window: \(horizonDays) days", value: $horizonDays, in: 3...21)
                Toggle("Show insights", isOn: $showInsights)
                Toggle("Show care due", isOn: $showCareDue)
                Toggle("Show upcoming events", isOn: $showEvents)
                Toggle("Show expiring documents", isOn: $showDocuments)
                Toggle("Show daily affirmations", isOn: $showAffirmations)
            }

            Section("Ads") {
                Text("Ads help reduce the administrative cost for app development and developer program fees.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                AdPrivacyChoicesButton()
            }

            RemoveAdsSettingsSection()

            Section("Rider techniques (YouTube)") {
                ForEach(RiderTechniqueTopic.allCases) { topic in
                    Link(destination: topic.url) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(topic.title)
                                .font(.headline)
                            Text(topic.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Text("Includes a featured video plus YouTube search results for each technique.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Associations & standards") {
                ForEach(IndustryAssociationResource.allCases) { resource in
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

                Text("Official association and affiliate resources for competition and rider development.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("New York events") {
                ForEach(NewYorkEventResource.allCases) { resource in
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

                Text("Quick links to major New York area show organizers.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .magicalListStyle()
        .navigationTitle("Tack Room Settings")
    }

    private func colorBinding(for slot: ThemeColorSlot) -> Binding<Color> {
        Binding(
            get: {
                ThemeCustomization.color(fromHex: hexValue(for: slot)) ?? slot.fallbackColor(from: baseTheme)
            },
            set: { newColor in
                if let hex = ThemeCustomization.hexString(from: newColor) {
                    setHexValue(hex, for: slot)
                }
            }
        )
    }

    private func resetCustomColors() {
        for slot in ThemeColorSlot.allCases {
            setHexValue("", for: slot)
        }
    }

    private func hexValue(for slot: ThemeColorSlot) -> String {
        switch slot {
        case .accent: return customAccentHex
        case .glow: return customGlowHex
        case .bgTop: return customBgTopHex
        case .bgBottom: return customBgBottomHex
        case .auroraA: return customAuroraAHex
        case .auroraB: return customAuroraBHex
        }
    }

    private func setHexValue(_ value: String, for slot: ThemeColorSlot) {
        switch slot {
        case .accent: customAccentHex = value
        case .glow: customGlowHex = value
        case .bgTop: customBgTopHex = value
        case .bgBottom: customBgBottomHex = value
        case .auroraA: customAuroraAHex = value
        case .auroraB: customAuroraBHex = value
        }
    }
}

private enum RiderTechniqueTopic: String, CaseIterable, Identifiable {
    case featuredUserVideo
    case basicHorseTrainingChannel
    case postingTrot
    case twoPoint
    case canterTransitions
    case jumpingPosition
    case poleExercises
    case halfHalt

    var id: String { rawValue }

    var title: String {
        switch self {
        case .featuredUserVideo: return "Featured rider video"
        case .basicHorseTrainingChannel: return "Basic Horse Training channel"
        case .postingTrot: return "Posting trot basics"
        case .twoPoint: return "Two-point position"
        case .canterTransitions: return "Canter transitions"
        case .jumpingPosition: return "Jumping position"
        case .poleExercises: return "Cavaletti and pole exercises"
        case .halfHalt: return "Dressage half-halt"
        }
    }

    var subtitle: String {
        switch self {
        case .featuredUserVideo: return "Direct video link shared for your training library"
        case .basicHorseTrainingChannel: return "Foundational horse training videos and playlists"
        case .postingTrot: return "Rhythm, rising timing, and balance"
        case .twoPoint: return "Secure lower leg and light seat"
        case .canterTransitions: return "Walk-trot-canter transition quality"
        case .jumpingPosition: return "Approach position and release practice"
        case .poleExercises: return "Flatwork patterns to build accuracy"
        case .halfHalt: return "Core coordination and rein timing"
        }
    }

    var searchQuery: String {
        switch self {
        case .featuredUserVideo: return ""
        case .basicHorseTrainingChannel: return ""
        case .postingTrot: return "horse riding posting trot technique for beginners"
        case .twoPoint: return "horse riding two point position tutorial"
        case .canterTransitions: return "how to improve canter transitions horse riding"
        case .jumpingPosition: return "horse jumping position basics tutorial"
        case .poleExercises: return "horse pole exercises for riders tutorial"
        case .halfHalt: return "dressage half halt explained for riders"
        }
    }

    var url: URL {
        if self == .featuredUserVideo {
            return URL(string: "https://youtube.com/watch?v=qDDQ7bqx5XM")!
        }
        if self == .basicHorseTrainingChannel {
            return URL(string: "https://www.youtube.com/@BasicHorseTraining")!
        }
        let encoded = searchQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? searchQuery
        return URL(string: "https://www.youtube.com/results?search_query=\(encoded)")!
    }
}

private enum IndustryAssociationResource: String, CaseIterable, Identifiable {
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
        case .usefAffiliates: return "US Equestrian recognized affiliate associations"
        case .ushja: return "United States Hunter Jumper Association"
        }
    }

    var url: URL {
        switch self {
        case .nrha:
            return URL(string: "https://nrha.com/")!
        case .nbha:
            return URL(string: "https://nbha.com/")!
        case .usefAffiliates:
            return URL(string: "https://www.usef.org/about-us/affiliate-associations")!
        case .ushja:
            return URL(string: "https://www.ushja.org/")!
        }
    }
}

private enum NewYorkEventResource: String, CaseIterable, Identifiable {
    case hamptonClassic
    case hudsonValleyHorseShows
    case longIslandSchoolingShows

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hamptonClassic: return "Hampton Classic"
        case .hudsonValleyHorseShows: return "Hudson Valley Horse Shows"
        case .longIslandSchoolingShows: return "Long Island Schooling Shows"
        }
    }

    var subtitle: String {
        switch self {
        case .hamptonClassic:
            return "Premier Long Island hunter/jumper event"
        case .hudsonValleyHorseShows:
            return "Hudson Valley show series and schedule"
        case .longIslandSchoolingShows:
            return "Long Island schooling show events"
        }
    }

    var url: URL {
        switch self {
        case .hamptonClassic:
            return URL(string: "https://www.hamptonclassic.com/")!
        case .hudsonValleyHorseShows:
            return URL(string: "https://hudsonvalleyhorseshows.com/")!
        case .longIslandSchoolingShows:
            return URL(string: "https://longislandhorseshows.com/event-type/schooling-show/")!
        }
    }
}

private enum DayStamp {
    private static let formatter: DateFormatter = {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt
    }()

    static func key(for date: Date) -> String {
        formatter.string(from: date)
    }
}

private struct DailyCareBoardView: View {
    @AppStorage("careboard.lastDay") private var lastDay = ""
    @AppStorage("careboard.feedAM") private var feedAM = false
    @AppStorage("careboard.feedPM") private var feedPM = false
    @AppStorage("careboard.water") private var waterChecked = false
    @AppStorage("careboard.turnout") private var turnoutDone = false
    @AppStorage("careboard.grooming") private var groomingDone = false
    @AppStorage("careboard.meds") private var medsDone = false
    @AppStorage("careboard.stall") private var stallDone = false
    @AppStorage("careboard.tack") private var tackClean = false
    @AppStorage("careboard.notes") private var notes = ""

    private var completionCount: Int {
        [
            feedAM, feedPM, waterChecked, turnoutDone,
            groomingDone, medsDone, stallDone, tackClean
        ].filter { $0 }.count
    }

    private var todayKey: String {
        DayStamp.key(for: .now)
    }

    var body: some View {
        List {
            Section("Progress") {
                Text("\(completionCount)/8 tasks complete")
                    .font(.headline)
                Text("Resets daily so owners can run a clean barn routine.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Daily checklist") {
                Toggle("Feed AM", isOn: $feedAM)
                Toggle("Feed PM", isOn: $feedPM)
                Toggle("Water refill & buckets", isOn: $waterChecked)
                Toggle("Turnout / exercise", isOn: $turnoutDone)
                Toggle("Grooming check", isOn: $groomingDone)
                Toggle("Medication given", isOn: $medsDone)
                Toggle("Stall / paddock check", isOn: $stallDone)
                Toggle("Tack cleaned and stored", isOn: $tackClean)
            }

            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 120)
            }

            Section {
                Button("Start new day") {
                    resetBoard(for: todayKey)
                }
                .foregroundStyle(.red)
            }
        }
        .magicalListStyle()
        .navigationTitle("Daily Care Board")
        .onAppear {
            ensureToday()
        }
    }

    private func ensureToday() {
        guard lastDay != todayKey else { return }
        resetBoard(for: todayKey)
    }

    private func resetBoard(for dayKey: String) {
        lastDay = dayKey
        feedAM = false
        feedPM = false
        waterChecked = false
        turnoutDone = false
        groomingDone = false
        medsDone = false
        stallDone = false
        tackClean = false
        notes = ""
    }
}

private struct HorseHealthTimelineView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \HealthRecord.date) private var records: [HealthRecord]

    @State private var selectedHorseID: UUID?
    @State private var showAdd = false

    private var selectedHorse: Horse? {
        guard let id = selectedHorseID else { return nil }
        return horses.first(where: { $0.id == id })
    }

    private var filteredRecords: [HealthRecord] {
        let base: [HealthRecord]
        if let selectedHorseID {
            base = records.filter { $0.horse?.id == selectedHorseID }
        } else {
            base = records
        }
        return base.sorted { $0.date > $1.date }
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

            if filteredRecords.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No health records yet",
                        systemImage: "stethoscope",
                        description: Text("Add vet, farrier, dental, or wellness notes to build your timeline.")
                    )
                }
            } else {
                Section("Timeline") {
                    ForEach(filteredRecords) { record in
                        HQGlassRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(record.title).font(.headline)
                                Text("\(record.horse?.name ?? "—") • \(record.kind.rawValue.capitalized)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !record.provider.isEmpty {
                                    Text("Provider: \(record.provider)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                if !record.details.isEmpty {
                                    Text(record.details)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Health Timeline")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if selectedHorseID == nil {
                        selectedHorseID = horses.first?.id
                    }
                    showAdd = selectedHorse != nil
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(horses.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) {
            if let selectedHorse {
                AddHealthRecordView(horse: selectedHorse)
            }
        }
    }
}

private struct MedicationPlannerView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \CareItem.nextDue) private var careItems: [CareItem]

    @State private var selectedHorseID: UUID?
    @State private var showAdd = false

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var medicationItems: [CareItem] {
        let relevant = careItems.filter { item in
            let category = CareCategory(rawValue: item.categoryRaw) ?? .other
            return category == .medication || category == .supplement
        }

        let filtered: [CareItem]
        if let selectedHorseID {
            filtered = relevant.filter { $0.horse?.id == selectedHorseID }
        } else {
            filtered = relevant
        }

        return filtered.sorted {
            ($0.nextDue ?? .distantFuture) < ($1.nextDue ?? .distantFuture)
        }
    }

    private var dueSoonItems: [CareItem] {
        let soon = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
        return medicationItems.filter { ($0.nextDue ?? .distantFuture) <= soon }
    }

    private var laterItems: [CareItem] {
        let soon = Calendar.current.date(byAdding: .day, value: 7, to: .now) ?? .now
        return medicationItems.filter { ($0.nextDue ?? .distantFuture) > soon }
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

            if medicationItems.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No medication or supplement items",
                        systemImage: "pills",
                        description: Text("Add medication/supplement care items to build your planner.")
                    )
                }
            } else {
                Section("Due in 7 days") {
                    if dueSoonItems.isEmpty {
                        Text("Nothing due soon.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(dueSoonItems) { item in
                            plannerRow(item)
                        }
                    }
                }

                Section("Later") {
                    if laterItems.isEmpty {
                        Text("No later items.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(laterItems) { item in
                            plannerRow(item)
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Medication Planner")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if selectedHorseID == nil {
                        selectedHorseID = horses.first?.id
                    }
                    showAdd = selectedHorse != nil
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(horses.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) {
            if let selectedHorse {
                AddCareItemView(horse: selectedHorse)
            }
        }
    }

    private func plannerRow(_ item: CareItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(item.title).font(.headline)
            let category = CareCategory(rawValue: item.categoryRaw)?.displayName ?? item.categoryRaw.capitalized
            Text("\(item.horse?.name ?? "—") • \(category)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let due = item.nextDue {
                Text(due.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("No due date")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !item.instructions.isEmpty {
                Text(item.instructions)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct RideProgressJournalView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \RideLog.date) private var rides: [RideLog]

    @State private var selectedHorseID: UUID?
    @State private var showAdd = false

    private var selectedHorse: Horse? {
        guard let id = selectedHorseID else { return nil }
        return horses.first(where: { $0.id == id })
    }

    private var filteredRides: [RideLog] {
        let base: [RideLog]
        if let selectedHorseID {
            base = rides.filter { $0.horse?.id == selectedHorseID }
        } else {
            base = rides
        }
        return base.sorted { $0.date > $1.date }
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

            if filteredRides.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No ride entries yet",
                        systemImage: "book.closed",
                        description: Text("Log sessions to track consistency and progress.")
                    )
                }
            } else {
                Section("Journal") {
                    ForEach(filteredRides) { ride in
                        HQGlassRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(ride.discipline).font(.headline)
                                Text("\(ride.horse?.name ?? "—") • \(ride.durationMinutes) min • Intensity \(ride.intensity)/10")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(ride.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !ride.notes.isEmpty {
                                    Text(ride.notes)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Ride Journal")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if selectedHorseID == nil {
                        selectedHorseID = horses.first?.id
                    }
                    showAdd = selectedHorse != nil
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(horses.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) {
            if let selectedHorse {
                AddRideView(horse: selectedHorse)
            }
        }
    }
}

private struct GoalTrackerView: View {
    @AppStorage("owner.goals.v1") private var goalsStorage = "[]"

    @State private var goals: [OwnerGoal] = []
    @State private var showAdd = false

    private var activeGoals: [OwnerGoal] {
        goals.filter { !$0.isDone }
    }

    private var completedGoals: [OwnerGoal] {
        goals.filter { $0.isDone }
    }

    var body: some View {
        List {
            Section("Active goals") {
                if activeGoals.isEmpty {
                    Text("No active goals yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(activeGoals) { goal in
                        goalRow(goal)
                    }
                    .onDelete { offsets in
                        delete(offsets, in: activeGoals)
                    }
                }
            }

            Section("Completed") {
                if completedGoals.isEmpty {
                    Text("No completed goals yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(completedGoals) { goal in
                        goalRow(goal)
                    }
                    .onDelete { offsets in
                        delete(offsets, in: completedGoals)
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Goal Tracker")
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
            GoalEditorSheet { newGoal in
                goals.insert(newGoal, at: 0)
            }
        }
        .onAppear {
            loadGoals()
        }
        .onChange(of: goals) { _, _ in
            persistGoals()
        }
    }

    private func goalRow(_ goal: OwnerGoal) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Button {
                    toggle(goal)
                } label: {
                    Image(systemName: goal.isDone ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(goal.isDone ? .green : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(goal.isDone ? "Mark goal as not done" : "Mark goal as done")
                Text(goal.title)
                    .font(.headline)
                    .strikethrough(goal.isDone)
                Spacer()
            }

            if let horseName = goal.horseName, !horseName.isEmpty {
                Text("Horse: \(horseName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let dueDate = goal.dueDate {
                Text("Due: \(dueDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func toggle(_ goal: OwnerGoal) {
        guard let idx = goals.firstIndex(where: { $0.id == goal.id }) else { return }
        goals[idx].isDone.toggle()
    }

    private func delete(_ offsets: IndexSet, in source: [OwnerGoal]) {
        let ids = offsets.map { source[$0].id }
        goals.removeAll { ids.contains($0.id) }
    }

    private func loadGoals() {
        let data = Data(goalsStorage.utf8)
        if let decoded = try? JSONDecoder().decode([OwnerGoal].self, from: data) {
            goals = decoded
        } else {
            goals = []
        }
    }

    private func persistGoals() {
        guard let encoded = try? JSONEncoder().encode(goals),
              let string = String(data: encoded, encoding: .utf8) else { return }
        goalsStorage = string
    }
}

private struct GoalEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (OwnerGoal) -> Void

    @State private var title = ""
    @State private var horseName = ""
    @State private var hasDueDate = false
    @State private var dueDate = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section("Goal") {
                    TextField("Goal title", text: $title)
                    TextField("Horse name (optional)", text: $horseName)
                    Toggle("Set due date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("Due date", selection: $dueDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("Add Goal")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save", systemImage: "checkmark") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        onSave(
            OwnerGoal(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                horseName: horseName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : horseName.trimmingCharacters(in: .whitespacesAndNewlines),
                dueDate: hasDueDate ? dueDate : nil
            )
        )
        dismiss()
    }
}

private enum ExpenseWindow: String, CaseIterable, Identifiable {
    case month
    case quarter
    case year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .month: return "30 days"
        case .quarter: return "90 days"
        case .year: return "12 months"
        }
    }

    var daySpan: Int {
        switch self {
        case .month: return 30
        case .quarter: return 90
        case .year: return 365
        }
    }
}

private struct ExpenseSnapshotView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \Expense.date) private var expenses: [Expense]

    @State private var selectedHorseID: UUID?
    @State private var selectedWindowRaw = ExpenseWindow.quarter.rawValue
    @State private var showAdd = false

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var selectedWindow: ExpenseWindow {
        ExpenseWindow(rawValue: selectedWindowRaw) ?? .quarter
    }

    private var windowStart: Date {
        Calendar.current.date(byAdding: .day, value: -selectedWindow.daySpan, to: .now) ?? .distantPast
    }

    private var filteredExpenses: [Expense] {
        expenses
            .filter { item in
                let horsePass = selectedHorseID == nil || item.horse?.id == selectedHorseID
                return horsePass && item.date >= windowStart
            }
            .sorted { $0.date > $1.date }
    }

    private var totalSpend: Double {
        filteredExpenses.reduce(0) { $0 + $1.amount }
    }

    private var boardingSpend: Double {
        filteredExpenses
            .filter { (ExpenseCategory(rawValue: $0.categoryRaw) ?? .other) == .board }
            .reduce(0) { $0 + $1.amount }
    }

    private var topCategories: [(name: String, amount: Double)] {
        let grouped = Dictionary(grouping: filteredExpenses) { item in
            ExpenseCategory(rawValue: item.categoryRaw) ?? .other
        }
        return grouped
            .map { (category, items) in
                let subtotal = items.reduce(0.0) { $0 + $1.amount }
                return (name: category.displayName, amount: subtotal)
            }
            .sorted { $0.amount > $1.amount }
    }

    private var currencyCode: String {
        Locale.current.currency?.identifier ?? "USD"
    }

    var body: some View {
        List {
            Section("Filters") {
                Picker("Horse", selection: $selectedHorseID) {
                    Text("All horses").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }
                .pickerStyle(.menu)

                Picker("Window", selection: $selectedWindowRaw) {
                    ForEach(ExpenseWindow.allCases) { window in
                        Text(window.title).tag(window.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("Snapshot") {
                HStack {
                    Label("Total spend", systemImage: "dollarsign.circle")
                    Spacer()
                    Text(totalSpend.formatted(.currency(code: currencyCode)))
                        .font(.headline)
                }
                HStack {
                    Label("Entries", systemImage: "list.bullet")
                    Spacer()
                    Text("\(filteredExpenses.count)")
                        .font(.headline)
                }
                HStack {
                    Label("Boarding total", systemImage: "building.2")
                    Spacer()
                    Text(boardingSpend.formatted(.currency(code: currencyCode)))
                        .font(.headline)
                }
            }

            Section("Category mix") {
                if topCategories.isEmpty {
                    Text("No expense entries in this window.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(topCategories.prefix(6), id: \.name) { category in
                        HStack {
                            Text(category.name)
                            Spacer()
                            Text(category.amount.formatted(.currency(code: currencyCode)))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("Recent entries") {
                if filteredExpenses.isEmpty {
                    Text("No entries to show.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(filteredExpenses.prefix(20)) { expense in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(expense.vendor.isEmpty ? "Expense" : expense.vendor)
                                .font(.headline)
                            let category = ExpenseCategory(rawValue: expense.categoryRaw) ?? .other
                            Text("\(expense.horse?.name ?? "—") • \(category.displayName)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            HStack {
                                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(expense.amount.formatted(.currency(code: currencyCode)))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if !expense.notes.isEmpty {
                                Text(expense.notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Expense Snapshot")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if selectedHorseID == nil {
                        selectedHorseID = horses.first?.id
                    }
                    showAdd = selectedHorse != nil
                } label: {
                    Image(systemName: "plus")
                }
                .disabled(horses.isEmpty)
            }
        }
        .sheet(isPresented: $showAdd) {
            if let selectedHorse {
                AddExpenseView(horse: selectedHorse)
            }
        }
    }
}

private enum AssociationRenewalOrg: String, CaseIterable, Identifiable {
    case usef
    case nrha
    case nbha
    case ushja

    var id: String { rawValue }

    var title: String {
        switch self {
        case .usef: return "USEF"
        case .nrha: return "NRHA"
        case .nbha: return "NBHA"
        case .ushja: return "USHJA"
        }
    }

    var subtitle: String {
        switch self {
        case .usef: return "US Equestrian"
        case .nrha: return "National Reining Horse Association"
        case .nbha: return "National Barrel Horse Association"
        case .ushja: return "US Hunter Jumper Association"
        }
    }

    var url: URL {
        switch self {
        case .usef: return URL(string: "https://www.usef.org/about-us/affiliate-associations")!
        case .nrha: return URL(string: "https://nrha.com/")!
        case .nbha: return URL(string: "https://nbha.com/")!
        case .ushja: return URL(string: "https://www.ushja.org/")!
        }
    }
}

private struct AssociationRenewalRecord: Codable, Equatable {
    var memberNumber: String = ""
    var hasRenewalDate: Bool = false
    var renewalDate: Date = .now
}

private struct AssociationRenewalsView: View {
    @AppStorage("associations.renewals.v1") private var renewalStorage = "{}"
    @State private var renewals: [String: AssociationRenewalRecord] = [:]

    private var now: Date { .now }
    private var in30Days: Date {
        Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
    }

    private var expiredCount: Int {
        AssociationRenewalOrg.allCases.filter { org in
            let record = recordFor(org)
            return record.hasRenewalDate && record.renewalDate < now
        }.count
    }

    private var dueSoonCount: Int {
        AssociationRenewalOrg.allCases.filter { org in
            let record = recordFor(org)
            return record.hasRenewalDate && record.renewalDate >= now && record.renewalDate <= in30Days
        }.count
    }

    var body: some View {
        List {
            Section("Snapshot") {
                HStack {
                    Label("Due in 30 days", systemImage: "calendar.badge.exclamationmark")
                    Spacer()
                    Text("\(dueSoonCount)")
                        .font(.headline)
                }
                HStack {
                    Label("Expired", systemImage: "xmark.circle")
                    Spacer()
                    Text("\(expiredCount)")
                        .font(.headline)
                }
            }

            Section("Renewals") {
                ForEach(AssociationRenewalOrg.allCases) { org in
                    renewalRow(for: org)
                }
            }

            Section("Official links") {
                ForEach(AssociationRenewalOrg.allCases) { org in
                    Link(destination: org.url) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(org.title).font(.headline)
                            Text(org.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Association Renewals")
        .onAppear {
            load()
        }
        .onChange(of: renewals) { _, _ in
            persist()
        }
    }

    private func renewalRow(for org: AssociationRenewalOrg) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(org.title).font(.headline)
                Spacer()
                Text(statusText(for: org))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            TextField("Member number (optional)", text: memberNumberBinding(for: org))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()

            Toggle("Track renewal date", isOn: hasDateBinding(for: org))

            if recordFor(org).hasRenewalDate {
                DatePicker(
                    "Renewal date",
                    selection: renewalDateBinding(for: org),
                    displayedComponents: .date
                )
            }
        }
        .padding(.vertical, 4)
    }

    private func statusText(for org: AssociationRenewalOrg) -> String {
        let record = recordFor(org)
        guard record.hasRenewalDate else { return "No date set" }
        if record.renewalDate < now { return "Expired" }
        if record.renewalDate <= in30Days { return "Due soon" }
        return "Active"
    }

    private func recordFor(_ org: AssociationRenewalOrg) -> AssociationRenewalRecord {
        renewals[org.rawValue] ?? AssociationRenewalRecord()
    }

    private func memberNumberBinding(for org: AssociationRenewalOrg) -> Binding<String> {
        Binding(
            get: { recordFor(org).memberNumber },
            set: { value in
                var next = recordFor(org)
                next.memberNumber = value
                renewals[org.rawValue] = next
            }
        )
    }

    private func hasDateBinding(for org: AssociationRenewalOrg) -> Binding<Bool> {
        Binding(
            get: { recordFor(org).hasRenewalDate },
            set: { value in
                var next = recordFor(org)
                next.hasRenewalDate = value
                renewals[org.rawValue] = next
            }
        )
    }

    private func renewalDateBinding(for org: AssociationRenewalOrg) -> Binding<Date> {
        Binding(
            get: { recordFor(org).renewalDate },
            set: { value in
                var next = recordFor(org)
                next.renewalDate = value
                renewals[org.rawValue] = next
            }
        )
    }

    private func load() {
        let data = Data(renewalStorage.utf8)
        if let decoded = try? JSONDecoder().decode([String: AssociationRenewalRecord].self, from: data) {
            renewals = decoded
        } else {
            renewals = [:]
        }
    }

    private func persist() {
        guard let encoded = try? JSONEncoder().encode(renewals),
              let string = String(data: encoded, encoding: .utf8) else { return }
        renewalStorage = string
    }
}

private struct TrailLeisureModeView: View {
    @AppStorage("trail.helmet") private var helmet = false
    @AppStorage("trail.buddy") private var buddyNotified = false
    @AppStorage("trail.route") private var routePlanned = false
    @AppStorage("trail.water") private var waterPacked = false
    @AppStorage("trail.hoofPick") private var hoofPick = false
    @AppStorage("trail.firstAid") private var firstAid = false
    @AppStorage("trail.phone") private var chargedPhone = false
    @AppStorage("trail.reflective") private var reflectiveGear = false

    var body: some View {
        List {
            Section("Pre-ride safety") {
                Toggle("Helmet on", isOn: $helmet)
                Toggle("Phone charged", isOn: $chargedPhone)
                Toggle("Buddy informed of route", isOn: $buddyNotified)
                Toggle("Route planned", isOn: $routePlanned)
            }

            Section("Trail kit") {
                Toggle("Water packed", isOn: $waterPacked)
                Toggle("Hoof pick packed", isOn: $hoofPick)
                Toggle("First-aid kit packed", isOn: $firstAid)
                Toggle("Reflective/high-vis gear", isOn: $reflectiveGear)
            }

            Section("Quick reminder") {
                Text("For emergencies, share your route and expected return time before you ride.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .magicalListStyle()
        .navigationTitle("Trail & Leisure")
    }
}

private struct ShowModeView: View {
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @State private var showAddShow = false

    @AppStorage("showpack.tack") private var tackChecked = false
    @AppStorage("showpack.paperwork") private var paperworkChecked = false
    @AppStorage("showpack.feedWater") private var feedWaterChecked = false
    @AppStorage("showpack.firstAid") private var firstAidChecked = false
    @AppStorage("showpack.trailer") private var trailerChecked = false

    private var upcomingShows: [EventItem] {
        events
            .filter { $0.type == .show && $0.startDate >= .now }
            .sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        List {
            Section("Upcoming shows") {
                if upcomingShows.isEmpty {
                    ContentUnavailableView(
                        "No shows scheduled",
                        systemImage: "rosette",
                        description: Text("Add a show event to start planning.")
                    )
                } else {
                    ForEach(upcomingShows) { show in
                        HQGlassRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(show.title).font(.headline)
                                Text(show.horse?.name ?? "—")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(show.startDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !show.location.isEmpty {
                                    Text(show.location)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }

            Section("Show-day pack list") {
                Toggle("Tack and grooming kit", isOn: $tackChecked)
                Toggle("Entries, memberships, Coggins", isOn: $paperworkChecked)
                Toggle("Feed and water plan", isOn: $feedWaterChecked)
                Toggle("First aid and meds", isOn: $firstAidChecked)
                Toggle("Trailer and hauling check", isOn: $trailerChecked)
            }
        }
        .magicalListStyle()
        .navigationTitle("Show Mode")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddShow = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddShow) {
            AddEventView(presetType: .show)
        }
    }
}

private struct BarnShareView: View {
    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @Query(sort: \CareItem.nextDue) private var careItems: [CareItem]
    @Query(sort: \DocumentItem.expiryDate) private var documents: [DocumentItem]

    @State private var selectedHorseID: UUID?

    private var selectedHorse: Horse? {
        guard let selectedHorseID else { return nil }
        return horses.first(where: { $0.id == selectedHorseID })
    }

    private var shareSummary: String {
        guard let horse = selectedHorse else { return "Select a horse to generate a share summary." }
        let now = Date()
        let soon = Calendar.current.date(byAdding: .day, value: 14, to: now) ?? now

        let dueCare = careItems.filter { $0.horse?.id == horse.id && ($0.nextDue ?? .distantFuture) <= soon }
        let upcomingEvents = events.filter { $0.horse?.id == horse.id && $0.startDate >= now && $0.startDate <= soon }
        let expiringDocs = documents.filter { $0.horse?.id == horse.id && ($0.expiryDate ?? .distantFuture) <= soon }

        var lines: [String] = []
        lines.append("HorseHQ Barn Share")
        lines.append("Horse: \(horse.name)")
        lines.append("")
        lines.append("Care due (14d): \(dueCare.count)")
        for item in dueCare.prefix(5) {
            let due = item.nextDue?.formatted(date: .abbreviated, time: .omitted) ?? "No due date"
            lines.append("• \(item.title) — \(due)")
        }
        lines.append("")
        lines.append("Upcoming events (14d): \(upcomingEvents.count)")
        for event in upcomingEvents.prefix(5) {
            lines.append("• \(event.title) — \(event.startDate.formatted(date: .abbreviated, time: .shortened))")
        }
        lines.append("")
        lines.append("Documents expiring (14d): \(expiringDocs.count)")
        for doc in expiringDocs.prefix(5) {
            let exp = doc.expiryDate?.formatted(date: .abbreviated, time: .omitted) ?? "No expiry date"
            lines.append("• \(doc.title) — \(exp)")
        }
        return lines.joined(separator: "\n")
    }

    var body: some View {
        List {
            Section("Horse") {
                Picker("Select horse", selection: $selectedHorseID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(horses) { horse in
                        Text(horse.name).tag(Optional(horse.id))
                    }
                }
            }

            Section("Share summary") {
                if selectedHorse != nil {
                    ShareLink(item: shareSummary) {
                        Label("Share barn summary", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Text("Pick a horse to generate a share-ready summary.")
                        .foregroundStyle(.secondary)
                }

                Text(shareSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
        .magicalListStyle()
        .navigationTitle("Barn Share")
    }
}

private struct DocumentVaultPlusView: View {
    @Query(sort: \DocumentItem.expiryDate) private var documents: [DocumentItem]
    @State private var showExpired = false

    private var now: Date { .now }
    private var in30Days: Date {
        Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now
    }

    private var expiredDocs: [DocumentItem] {
        documents
            .filter { ($0.expiryDate ?? .distantFuture) < now }
            .sorted { ($0.expiryDate ?? .distantFuture) < ($1.expiryDate ?? .distantFuture) }
    }

    private var expiringSoonDocs: [DocumentItem] {
        documents
            .filter {
                let expiry = $0.expiryDate ?? .distantFuture
                return expiry >= now && expiry <= in30Days
            }
            .sorted { ($0.expiryDate ?? .distantFuture) < ($1.expiryDate ?? .distantFuture) }
    }

    private var complianceSnapshot: [(name: String, status: Bool)] {
        let normalized = documents.map { ($0.title + " " + $0.type + " " + $0.notes).lowercased() }
        func hasAny(_ tokens: [String]) -> Bool {
            normalized.contains { text in tokens.contains { text.contains($0) } }
        }

        return [
            ("Coggins / health cert", hasAny(["coggins", "health cert", "health certificate"])),
            ("USEF membership", hasAny(["usef"])),
            ("NRHA membership", hasAny(["nrha"])),
            ("NBHA membership", hasAny(["nbha"])),
            ("USHJA membership", hasAny(["ushja"]))
        ]
    }

    var body: some View {
        List {
            Section("Snapshot") {
                HStack {
                    Label("Expiring in 30 days", systemImage: "exclamationmark.triangle")
                    Spacer()
                    Text("\(expiringSoonDocs.count)")
                        .font(.headline)
                }
                HStack {
                    Label("Expired", systemImage: "xmark.circle")
                    Spacer()
                    Text("\(expiredDocs.count)")
                        .font(.headline)
                }
            }

            Section("Compliance snapshot") {
                ForEach(complianceSnapshot, id: \.name) { item in
                    HStack {
                        Image(systemName: item.status ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(item.status ? .green : .secondary)
                        Text(item.name)
                    }
                }
                Text("Based on keywords in your document titles and notes.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Expiring soon (30 days)") {
                if expiringSoonDocs.isEmpty {
                    Text("No documents expiring soon.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(expiringSoonDocs) { doc in
                        vaultRow(doc)
                    }
                }
            }

            Section {
                Toggle("Show expired documents", isOn: $showExpired)
            }

            if showExpired {
                Section("Expired documents") {
                    if expiredDocs.isEmpty {
                        Text("No expired documents.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(expiredDocs) { doc in
                            vaultRow(doc)
                        }
                    }
                }
            }
        }
        .magicalListStyle()
        .navigationTitle("Document Vault+")
    }

    private func vaultRow(_ doc: DocumentItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(doc.title).font(.headline)
            Text("\(doc.horse?.name ?? "—") • \(doc.type)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(
                (doc.expiryDate ?? .distantFuture).formatted(
                    date: .abbreviated,
                    time: .omitted
                )
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

private struct TravelModeView: View {
    @Query(sort: \EventItem.startDate) private var events: [EventItem]

    @State private var showAddTravel = false
    @AppStorage("travel.checklist.trailer") private var trailerCheck = false
    @AppStorage("travel.checklist.route") private var routePlan = false
    @AppStorage("travel.checklist.weather") private var weatherCheck = false
    @AppStorage("travel.checklist.docs") private var docsPack = false
    @AppStorage("travel.checklist.feedwater") private var feedWater = false
    @AppStorage("travel.checklist.emergency") private var emergencyKit = false

    private var upcomingTravel: [EventItem] {
        events
            .filter { $0.type == .travel && $0.startDate >= .now }
            .sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        List {
            Section("Upcoming travel") {
                if upcomingTravel.isEmpty {
                    ContentUnavailableView(
                        "No travel events planned",
                        systemImage: "truck.box",
                        description: Text("Add travel events to coordinate hauling and prep.")
                    )
                } else {
                    ForEach(upcomingTravel) { trip in
                        HQGlassRow {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(trip.title).font(.headline)
                                Text(trip.horse?.name ?? "—")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text(trip.startDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !trip.location.isEmpty {
                                    Text(trip.location)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
            }

            Section("Pre-trip checklist") {
                Toggle("Trailer tires, lights, floor", isOn: $trailerCheck)
                Toggle("Route and ETA shared", isOn: $routePlan)
                Toggle("Weather and road check", isOn: $weatherCheck)
                Toggle("Health docs and memberships packed", isOn: $docsPack)
                Toggle("Feed, hay, and water plan", isOn: $feedWater)
                Toggle("Emergency kit ready", isOn: $emergencyKit)
            }
        }
        .magicalListStyle()
        .navigationTitle("Travel Mode")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddTravel = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showAddTravel) {
            AddEventView(presetType: .travel)
        }
    }
}

private struct ShowPackBuilderView: View {
    @Query(sort: \EventItem.startDate) private var events: [EventItem]

    @AppStorage("showpack.builder.template") private var selectedTemplateRaw = ShowPackTemplate.reining.rawValue
    @AppStorage("showpack.builder.state") private var checklistStorage = "{}"
    @State private var checklistByTemplate: [String: [String: Bool]] = [:]

    private var selectedTemplate: ShowPackTemplate {
        ShowPackTemplate(rawValue: selectedTemplateRaw) ?? .reining
    }

    private var upcomingShows: [EventItem] {
        events
            .filter { $0.type == .show && $0.startDate >= .now }
            .sorted { $0.startDate < $1.startDate }
    }

    var body: some View {
        List {
            Section("Template") {
                Picker("Discipline", selection: $selectedTemplateRaw) {
                    ForEach(ShowPackTemplate.allCases) { template in
                        Text(template.title).tag(template.rawValue)
                    }
                }
                .pickerStyle(.menu)
            }

            Section("Pack checklist") {
                ForEach(selectedTemplate.items, id: \.self) { item in
                    Toggle(item, isOn: bindingForItem(item))
                }
            }

            Section("Upcoming shows") {
                if upcomingShows.isEmpty {
                    Text("No upcoming shows.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(upcomingShows.prefix(5)) { event in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(event.title).font(.headline)
                            Text(event.startDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section {
                Button("Reset this template") {
                    checklistByTemplate[selectedTemplate.rawValue] = [:]
                    persistChecklist()
                }
                .foregroundStyle(.red)
            }
        }
        .magicalListStyle()
        .navigationTitle("Show Pack Builder")
        .onAppear {
            loadChecklist()
        }
        .onChange(of: selectedTemplateRaw) { _, _ in
            ensureTemplateSeed()
        }
    }

    private func bindingForItem(_ item: String) -> Binding<Bool> {
        Binding(
            get: {
                checklistByTemplate[selectedTemplate.rawValue]?[item] ?? false
            },
            set: { newValue in
                var templateState = checklistByTemplate[selectedTemplate.rawValue] ?? [:]
                templateState[item] = newValue
                checklistByTemplate[selectedTemplate.rawValue] = templateState
                persistChecklist()
            }
        )
    }

    private func ensureTemplateSeed() {
        if checklistByTemplate[selectedTemplate.rawValue] == nil {
            checklistByTemplate[selectedTemplate.rawValue] = [:]
            persistChecklist()
        }
    }

    private func loadChecklist() {
        let data = Data(checklistStorage.utf8)
        if let decoded = try? JSONDecoder().decode([String: [String: Bool]].self, from: data) {
            checklistByTemplate = decoded
        }
        ensureTemplateSeed()
    }

    private func persistChecklist() {
        guard let encoded = try? JSONEncoder().encode(checklistByTemplate),
              let string = String(data: encoded, encoding: .utf8) else { return }
        checklistStorage = string
    }
}

private enum ShowPackTemplate: String, CaseIterable, Identifiable {
    case reining
    case barrel
    case hunterJumper
    case dressage
    case trail

    var id: String { rawValue }

    var title: String {
        switch self {
        case .reining: return "Reining"
        case .barrel: return "Barrel racing"
        case .hunterJumper: return "Hunter/Jumper"
        case .dressage: return "Dressage"
        case .trail: return "Trail / leisure"
        }
    }

    var items: [String] {
        switch self {
        case .reining:
            return [
                "Show saddle and pad",
                "Bit and legal tack check",
                "Bell boots and leg protection",
                "Entry paperwork and membership cards",
                "Horse feed/hay and water buckets",
                "Grooming kit and cooler",
                "Emergency first-aid kit"
            ]
        case .barrel:
            return [
                "Barrel saddle and pad",
                "Protective boots (front and hind)",
                "Spare rein and headstall",
                "Arena-safe traction and hoof pick",
                "Paperwork and membership cards",
                "Feed/hay/water setup",
                "Emergency first-aid kit"
            ]
        case .hunterJumper:
            return [
                "Jump saddle and clean show pad",
                "Bridle and legal bit check",
                "Show attire and number holder",
                "Braiding and turnout supplies",
                "Paperwork and memberships",
                "Feed/hay/water setup",
                "Stud kit / boot kit (if needed)"
            ]
        case .dressage:
            return [
                "Dressage saddle and white pad",
                "Bridle and legal bit check",
                "Whip and gloves",
                "Braiding / turnout kit",
                "Tests and ride times printed",
                "Paperwork and memberships",
                "Feed/hay/water setup"
            ]
        case .trail:
            return [
                "Trail tack and halter/lead",
                "Helmet and high-vis gear",
                "Phone + offline map",
                "Hoof pick and basic repair kit",
                "Water and snacks",
                "First-aid kit",
                "Route shared with contact"
            ]
        }
    }
}

private struct OwnerGoal: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var horseName: String?
    var dueDate: Date?
    var isDone: Bool = false
}

// MARK: - Notification settings (uses your NotificationManager actor)

private struct NotificationSettingsCard: View {
    @Environment(\.magicTheme) private var theme
    @AppStorage("notif.enabled") private var enabled: Bool = true
    @AppStorage("notif.quiet.enabled") private var quietEnabled: Bool = true
    @AppStorage("notif.quiet.start") private var quietStart: Int = 22
    @AppStorage("notif.quiet.end") private var quietEnd: Int = 7
    @AppStorage("notif.default.event.enabled") private var defaultEventReminderEnabled: Bool = true
    @AppStorage("notif.default.event.offset") private var defaultEventReminderOffset: Int = 60
    @AppStorage("notif.default.care.enabled") private var defaultCareReminderEnabled: Bool = true
    @AppStorage("notif.default.care.offset") private var defaultCareReminderOffset: Int = 30

    @State private var statusText: String = ""
    @State private var permissionStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Enable notifications", isOn: $enabled)
                .onChange(of: enabled) { _, newValue in
                    Task {
                        if newValue {
                            await NotificationManager.shared.requestAuthorizationIfNeeded()
                        }
                        await refreshPermissionStatus()
                    }
                }

            Divider().opacity(0.35)

            Text("Default reminders")
                .font(.subheadline.weight(.semibold))

            Toggle("Events on by default", isOn: $defaultEventReminderEnabled)
            if defaultEventReminderEnabled {
                Stepper(
                    "Events: \(defaultEventReminderOffset) min before",
                    value: $defaultEventReminderOffset,
                    in: 0...1440,
                    step: 15
                )
            }

            Toggle("Care on by default", isOn: $defaultCareReminderEnabled)
            if defaultCareReminderEnabled {
                Stepper(
                    "Care: \(defaultCareReminderOffset) min before",
                    value: $defaultCareReminderOffset,
                    in: 0...1440,
                    step: 5
                )
            }

            Text("These defaults prefill new items. You can still customize reminders per event or care task.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider().opacity(0.35)

            Text(permissionSummaryText)
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider().opacity(0.35)

            Toggle("Quiet hours", isOn: $quietEnabled)

            if quietEnabled {
                Stepper("Start: \(quietStart):00", value: $quietStart, in: 0...23)
                Stepper("End: \(quietEnd):00", value: $quietEnd, in: 0...23)

                Text("Reminders inside quiet hours are shifted to the quiet-end time.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 10) {
                actionButton(
                    title: "Check permission",
                    systemImage: "bell.badge",
                    prominence: .primary
                ) {
                    Task {
                        await NotificationManager.shared.requestAuthorizationIfNeeded()
                        await refreshPermissionStatus()
                        await MainActor.run {
                            statusText = NSLocalizedString("Checked notification permission.", comment: "Notification permission checked status")
                        }
                        subtleHaptic()
                    }
                }

                actionButton(
                    title: "Send test notification",
                    systemImage: "paperplane",
                    prominence: .secondary,
                    isDisabled: !enabled || !canSendTest
                ) {
                    Task {
                        await NotificationManager.shared.sendTestNotification()
                        await MainActor.run {
                            statusText = NSLocalizedString("Test notification sent.", comment: "Test notification sent status")
                        }
                        subtleHaptic()
                    }
                }

                actionButton(
                    title: "Open iOS Settings",
                    systemImage: "gearshape",
                    prominence: .secondary
                ) {
                    openAppSettings()
                    subtleHaptic()
                }
            }

            if !statusText.isEmpty {
                Text(statusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .task {
            await refreshPermissionStatus()
        }
    }

    private var canSendTest: Bool {
        switch permissionStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }

    private var permissionSummaryText: String {
        String(
            format: NSLocalizedString("Permission status: %@", comment: "Notification permission summary"),
            localizedPermissionLabel
        )
    }

    private var localizedPermissionLabel: String {
        switch permissionStatus {
        case .authorized:
            return NSLocalizedString("Authorized", comment: "Notification permission state")
        case .denied:
            return NSLocalizedString("Denied", comment: "Notification permission state")
        case .notDetermined:
            return NSLocalizedString("Not Determined", comment: "Notification permission state")
        case .provisional:
            return NSLocalizedString("Provisional", comment: "Notification permission state")
        case .ephemeral:
            return NSLocalizedString("Ephemeral", comment: "Notification permission state")
        @unknown default:
            return NSLocalizedString("Unknown", comment: "Notification permission state")
        }
    }

    private func refreshPermissionStatus() async {
        let status = await NotificationManager.shared.authorizationStatus()
        await MainActor.run {
            permissionStatus = status
            if !enabled {
                statusText = NSLocalizedString("Notifications disabled in app.", comment: "Notification disabled status")
            } else if status == .denied {
                statusText = NSLocalizedString("Notification permission is denied. Enable it in iOS Settings.", comment: "Notification denied status")
            } else if status == .authorized || status == .provisional || status == .ephemeral {
                statusText = NSLocalizedString("Notifications are enabled.", comment: "Notification enabled status")
            }
        }
    }

    private func openAppSettings() {
        #if canImport(UIKit)
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
        #endif
    }

    private func subtleHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }

    private func actionButton(
        title: String,
        systemImage: String,
        prominence: NotificationActionProminence,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.headline)
                    .frame(width: 22)

                Text(LocalizedStringKey(title))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .contentShape(Rectangle())
            .background(buttonBackground(prominence: prominence), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(buttonBorder(prominence: prominence), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }

    private func buttonBackground(prominence: NotificationActionProminence) -> some ShapeStyle {
        switch prominence {
        case .primary:
            return AnyShapeStyle(
                LinearGradient(
                    colors: [theme.accent.opacity(0.94), theme.glow.opacity(0.86)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        case .secondary:
            return AnyShapeStyle(Color.white.opacity(0.10))
        }
    }

    private func buttonBorder(prominence: NotificationActionProminence) -> Color {
        switch prominence {
        case .primary:
            return Color.white.opacity(0.25)
        case .secondary:
            return theme.accent.opacity(0.35)
        }
    }
}

private enum NotificationActionProminence {
    case primary
    case secondary
}

// MARK: - About

private struct AboutCard: View {
    private var versionString: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        switch (v, b) {
        case let (.some(v), .some(b)): return "v\(v) (\(b))"
        case let (.some(v), .none): return "v\(v)"
        default: return "—"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("HorseHQ")
                .font(.headline)

            Text(versionString)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider().opacity(0.35)

            Text("Local-first horse and riding-business management: care, horse shows, lessons, documents, rides, health, expenses, and contacts.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button {
                copyDiagnostics()
            } label: {
                Label("Copy diagnostics", systemImage: "doc.on.doc")
            }
            .buttonStyle(.bordered)
        }
    }

    private func copyDiagnostics() {
        #if canImport(UIKit)
        let text = """
        HorseHQ diagnostics
        Version: \(versionString)
        iOS: \(UIDevice.current.systemVersion)
        Device: \(UIDevice.current.model)
        """
        UIPasteboard.general.string = text
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }
}

// MARK: - Export center (Backup + Vet summary PDF)

private struct ExportCenterView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Horse.name) private var horses: [Horse]
    @Query(sort: \EventItem.startDate) private var events: [EventItem]
    @Query(sort: \CareItem.nextDue) private var care: [CareItem]
    @Query(sort: \HealthRecord.date) private var health: [HealthRecord]
    @Query(sort: \RideLog.date) private var rides: [RideLog]
    @Query(sort: \Expense.date) private var expenses: [Expense]
    @Query(sort: \DocumentItem.expiryDate) private var documents: [DocumentItem]
    @Query(sort: \Contact.name) private var contacts: [Contact]

    @State private var backupURL: URL?
    @State private var showImporter = false
    @State private var importStatus: String = ""

    @State private var vetSummaryURL: URL?
    @State private var selectedHorseID: UUID?

    var body: some View {
        List {

            Section("Backups") {
                HQGlassRow {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Backup your data")
                                    .font(.headline)
                                Text("\(horses.count) horses • \(events.count) events • \(care.count) care")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }

                        Button {
                            do {
                                backupURL = try makeBackupFile()
                                subtleHaptic()
                            } catch {
                                importStatus = "Backup failed: \(error.localizedDescription)"
                            }
                        } label: {
                            Label("Create backup (JSON)", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.borderedProminent)

                        if let backupURL {
                            ShareLink(item: backupURL) {
                                Label("Share latest backup", systemImage: "square.and.arrow.up.on.square")
                            }
                            .buttonStyle(.bordered)
                        }

                        Button {
                            showImporter = true
                        } label: {
                            Label("Import backup", systemImage: "square.and.arrow.down")
                        }
                        .buttonStyle(.bordered)

                        if !importStatus.isEmpty {
                            Text(importStatus)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section("Vet summary PDF") {
                HQGlassRow {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Generate a shareable summary for a vet/trainer.")
                            .font(.headline)

                        Picker("Horse", selection: $selectedHorseID) {
                            Text("Select…").tag(UUID?.none)
                            ForEach(horses) { h in
                                Text(h.name).tag(Optional(h.id))
                            }
                        }

                        Button {
                            guard let id = selectedHorseID,
                                  let horse = horses.first(where: { $0.id == id }) else { return }
                            do {
                                vetSummaryURL = try makeVetSummaryPDF(for: horse)
                                subtleHaptic()
                            } catch {
                                importStatus = "Vet summary failed: \(error.localizedDescription)"
                            }
                        } label: {
                            Label("Generate PDF", systemImage: "doc.richtext")
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(selectedHorseID == nil)

                        if let vetSummaryURL {
                            ShareLink(item: vetSummaryURL) {
                                Label("Share vet summary", systemImage: "square.and.arrow.up")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
        .magicalListStyle()
        .navigationTitle("Exports")
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url):
                Task { await importBackup(from: url) }
            case .failure(let error):
                importStatus = "Import cancelled/failed: \(error.localizedDescription)"
            }
        }
    }

    // MARK: Backup encode/decode

    private struct BackupV1: Codable {
        var version: Int
        var exportedAt: Date

        var horses: [HorseDTO]
        var events: [EventDTO]
        var care: [CareDTO]
        var health: [HealthDTO]
        var rides: [RideDTO]
        var expenses: [ExpenseDTO]
        var documents: [DocumentDTO]
        var contacts: [ContactDTO]
    }

    private struct HorseDTO: Codable {
        var id: UUID
        var name: String
        var barnName: String
        var breed: String
        var sexRaw: String
        var dob: Date?
        var notes: String
        var photoData: Data?
    }

    private struct EventDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var title: String
        var typeRaw: String
        var startDate: Date
        var endDate: Date
        var location: String
        var notes: String
        var reminderEnabled: Bool
        var reminderOffsetMinutes: Int
    }

    private struct CareDTO: Codable {
        var id: UUID
        var horseID: UUID?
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
    }

    private struct HealthDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var kindRaw: String
        var date: Date
        var title: String
        var details: String
        var provider: String
    }

    // Matches your RideLog model: no distanceMiles. :contentReference[oaicite:1]{index=1}
    private struct RideDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var date: Date
        var discipline: String
        var durationMinutes: Int
        var intensity: Int
        var notes: String
    }

    private struct ExpenseDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var date: Date
        var categoryRaw: String
        var vendor: String
        var amount: Double
        var notes: String
    }

    private struct DocumentDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var title: String
        var type: String
        var issueDate: Date?
        var expiryDate: Date?
        var storedFilename: String
        var notes: String
        var reminderEnabled: Bool
        var reminderLeadDays: Int
    }

    private struct ContactDTO: Codable {
        var id: UUID
        var horseID: UUID?
        var name: String
        var role: String
        var phone: String
        var email: String
        var notes: String
    }

    private func encoder() -> JSONEncoder {
        let e = JSONEncoder()
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        e.dateEncodingStrategy = .iso8601
        return e
    }

    private func decoder() -> JSONDecoder {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }

    private func makeBackupFile() throws -> URL {
        let backup = BackupV1(
            version: 1,
            exportedAt: Date(),
            horses: horses.map {
                HorseDTO(
                    id: $0.id,
                    name: $0.name,
                    barnName: $0.barnName,
                    breed: $0.breed,
                    sexRaw: $0.sexRaw,
                    dob: $0.dob,
                    notes: $0.notes,
                    photoData: $0.photoData
                )
            },
            events: events.map {
                EventDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    title: $0.title,
                    typeRaw: $0.typeRaw,
                    startDate: $0.startDate,
                    endDate: $0.endDate,
                    location: $0.location,
                    notes: $0.notes,
                    reminderEnabled: $0.reminderEnabled,
                    reminderOffsetMinutes: $0.reminderOffsetMinutes
                )
            },
            care: care.map {
                CareDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    title: $0.title,
                    categoryRaw: $0.categoryRaw,
                    instructions: $0.instructions,
                    scheduleLabel: $0.scheduleLabel,
                    nextDue: $0.nextDue,
                    lastCompleted: $0.lastCompleted,
                    repeats: $0.repeats,
                    recurrenceInterval: $0.recurrenceInterval,
                    recurrenceUnitRaw: $0.recurrenceUnitRaw,
                    reminderEnabled: $0.reminderEnabled,
                    reminderOffsetMinutes: $0.reminderOffsetMinutes
                )
            },
            health: health.map {
                HealthDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    kindRaw: $0.kindRaw,
                    date: $0.date,
                    title: $0.title,
                    details: $0.details,
                    provider: $0.provider
                )
            },
            rides: rides.map {
                RideDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    date: $0.date,
                    discipline: $0.discipline,
                    durationMinutes: $0.durationMinutes,
                    intensity: $0.intensity,
                    notes: $0.notes
                )
            },
            expenses: expenses.map {
                ExpenseDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    date: $0.date,
                    categoryRaw: $0.categoryRaw,
                    vendor: $0.vendor,
                    amount: $0.amount,
                    notes: $0.notes
                )
            },
            documents: documents.map {
                DocumentDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    title: $0.title,
                    type: $0.type,
                    issueDate: $0.issueDate,
                    expiryDate: $0.expiryDate,
                    storedFilename: $0.storedFilename,
                    notes: $0.notes,
                    reminderEnabled: $0.reminderEnabled,
                    reminderLeadDays: $0.reminderLeadDays
                )
            },
            contacts: contacts.map {
                ContactDTO(
                    id: $0.id,
                    horseID: $0.horse?.id,
                    name: $0.name,
                    role: $0.role,
                    phone: $0.phone,
                    email: $0.email,
                    notes: $0.notes
                )
            }
        )

        let data = try encoder().encode(backup)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("HorseHQ-Backup-\(Int(Date().timeIntervalSince1970)).json")

        // Fixes: Cannot infer contextual base in reference to member 'atomic'
        try data.write(to: url, options: Data.WritingOptions.atomic)
        return url
    }

    @MainActor
    private func importBackup(from url: URL) async {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer { if didAccess { url.stopAccessingSecurityScopedResource() } }

        do {
            let data = try Data(contentsOf: url)
            let backup = try decoder().decode(BackupV1.self, from: data)

            let existingHorseIDs = Set(horses.map(\.id))
            let existingEventIDs = Set(events.map(\.id))
            let existingCareIDs = Set(care.map(\.id))
            let existingHealthIDs = Set(health.map(\.id))
            let existingRideIDs = Set(rides.map(\.id))
            let existingExpenseIDs = Set(expenses.map(\.id))
            let existingDocIDs = Set(documents.map(\.id))
            let existingContactIDs = Set(contacts.map(\.id))

            // Horses first
            var horseByID: [UUID: Horse] = Dictionary(uniqueKeysWithValues: horses.map { ($0.id, $0) })
            for h in backup.horses where !existingHorseIDs.contains(h.id) {
                let new = Horse(
                    id: h.id,
                    name: h.name,
                    barnName: h.barnName,
                    breed: h.breed,
                    sex: HorseSex(rawValue: h.sexRaw) ?? .unknown,
                    dob: h.dob,
                    notes: h.notes,
                    photoData: h.photoData
                )
                modelContext.insert(new)
                horseByID[new.id] = new
            }

            // Children
            for e in backup.events where !existingEventIDs.contains(e.id) {
                let new = EventItem(
                    id: e.id,
                    title: e.title,
                    type: EventType(rawValue: e.typeRaw) ?? .other,
                    startDate: e.startDate,
                    endDate: e.endDate,
                    location: e.location,
                    notes: e.notes,
                    reminderEnabled: e.reminderEnabled,
                    reminderOffsetMinutes: e.reminderOffsetMinutes,
                    horse: e.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            for c in backup.care where !existingCareIDs.contains(c.id) {
                let new = CareItem(
                    id: c.id,
                    title: c.title,
                    category: CareCategory(rawValue: c.categoryRaw) ?? .other,
                    instructions: c.instructions,
                    nextDue: c.nextDue,
                    scheduleLabel: c.scheduleLabel,
                    repeats: c.repeats,
                    recurrenceInterval: c.recurrenceInterval,
                    recurrenceUnit: RecurrenceUnit(rawValue: c.recurrenceUnitRaw) ?? .week,
                    reminderEnabled: c.reminderEnabled,
                    reminderOffsetMinutes: c.reminderOffsetMinutes,
                    horse: c.horseID.flatMap { horseByID[$0] }
                )
                new.lastCompleted = c.lastCompleted
                modelContext.insert(new)
            }

            for r in backup.health where !existingHealthIDs.contains(r.id) {
                let new = HealthRecord(
                    id: r.id,
                    kind: HealthKind(rawValue: r.kindRaw) ?? .note,
                    date: r.date,
                    title: r.title,
                    details: r.details,
                    provider: r.provider,
                    horse: r.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            // Fixes: Extra argument 'distanceMiles' in call (RideLog has no such init arg)
            for ride in backup.rides where !existingRideIDs.contains(ride.id) {
                let new = RideLog(
                    id: ride.id,
                    date: ride.date,
                    discipline: ride.discipline,
                    durationMinutes: ride.durationMinutes,
                    intensity: ride.intensity,
                    notes: ride.notes,
                    horse: ride.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            for ex in backup.expenses where !existingExpenseIDs.contains(ex.id) {
                let new = Expense(
                    id: ex.id,
                    date: ex.date,
                    category: ExpenseCategory(rawValue: ex.categoryRaw) ?? .other,
                    vendor: ex.vendor,
                    amount: ex.amount,
                    notes: ex.notes,
                    horse: ex.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            for d in backup.documents where !existingDocIDs.contains(d.id) {
                let new = DocumentItem(
                    id: d.id,
                    title: d.title,
                    type: d.type,
                    issueDate: d.issueDate,
                    expiryDate: d.expiryDate,
                    storedFilename: d.storedFilename,
                    notes: d.notes,
                    reminderEnabled: d.reminderEnabled,
                    reminderLeadDays: d.reminderLeadDays,
                    horse: d.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            for c in backup.contacts where !existingContactIDs.contains(c.id) {
                let new = Contact(
                    id: c.id,
                    name: c.name,
                    role: c.role,
                    phone: c.phone,
                    email: c.email,
                    notes: c.notes,
                    horse: c.horseID.flatMap { horseByID[$0] }
                )
                modelContext.insert(new)
            }

            importStatus = "Imported backup v\(backup.version)."
            subtleHaptic()
        } catch {
            importStatus = "Import failed: \(error.localizedDescription)"
        }
    }

    // MARK: Vet summary PDF

    private func makeVetSummaryPDF(for horse: Horse) throws -> URL {
        let now = Date()
        let next30 = Calendar.current.date(byAdding: .day, value: 30, to: now) ?? now

        let hEvents = events
            .filter { $0.horse?.id == horse.id && $0.startDate >= now && $0.startDate <= next30 }
            .sorted { $0.startDate < $1.startDate }

        let hCare = care.filter { $0.horse?.id == horse.id }
        let upcomingCare = hCare
            .filter { ($0.nextDue ?? .distantFuture) <= next30 }
            .sorted { ($0.nextDue ?? .distantFuture) < ($1.nextDue ?? .distantFuture) }

        let lastHealth = health
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }
            .first

        let lastRide = rides
            .filter { $0.horse?.id == horse.id }
            .sorted { $0.date > $1.date }
            .first

        let yearStart = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: now)) ?? now
        let ytdSpend = expenses
            .filter { $0.horse?.id == horse.id && $0.date >= yearStart }
            .reduce(0.0) { $0 + $1.amount }

        var lines: [String] = []
        lines.append("Horse: \(horse.name)")
        if !horse.barnName.isEmpty { lines.append("Barn: \(horse.barnName)") }
        if !horse.breed.isEmpty { lines.append("Breed: \(horse.breed)") }
        lines.append("Sex: \(horse.sexRaw.capitalized)")
        if let dob = horse.dob { lines.append("DOB: \(dob.formatted(date: .abbreviated, time: .omitted))") }
        if !horse.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            lines.append("")
            lines.append("Notes:")
            lines.append(horse.notes)
        }

        lines.append("")
        lines.append("Upcoming events (30 days):")
        if hEvents.isEmpty {
            lines.append("• None")
        } else {
            for e in hEvents.prefix(12) {
                let typeLabel = EventType(rawValue: e.typeRaw)?.displayName ?? e.typeRaw.capitalized
                lines.append("• \(e.startDate.formatted(date: .abbreviated, time: .shortened)) — \(e.title) (\(typeLabel)) \(e.location.isEmpty ? "" : " @ \(e.location)")")
            }
        }

        lines.append("")
        lines.append("Care due (30 days):")
        if upcomingCare.isEmpty {
            lines.append("• None")
        } else {
            for c in upcomingCare.prefix(12) {
                let d = c.nextDue?.formatted(date: .abbreviated, time: .omitted) ?? "—"
                let categoryLabel = CareCategory(rawValue: c.categoryRaw)?.displayName ?? c.categoryRaw.capitalized
                lines.append("• \(d) — \(c.title) (\(categoryLabel))")
            }
        }

        lines.append("")
        lines.append("Latest health record:")
        if let lastHealth {
            lines.append("• \(lastHealth.date.formatted(date: .abbreviated, time: .omitted)) — \(lastHealth.title) (\(lastHealth.kindRaw.capitalized))")
            if !lastHealth.provider.isEmpty { lines.append("  Provider: \(lastHealth.provider)") }
            if !lastHealth.details.isEmpty { lines.append("  \(lastHealth.details)") }
        } else {
            lines.append("• None")
        }

        lines.append("")
        lines.append("Latest ride:")
        if let lastRide {
            // Fixes: Value of type 'RideLog' has no member 'distanceMiles'
            lines.append("• \(lastRide.date.formatted(date: .abbreviated, time: .omitted)) — \(lastRide.discipline) • \(lastRide.durationMinutes) min • Intensity \(lastRide.intensity)/10")
            if !lastRide.notes.isEmpty { lines.append("  \(lastRide.notes)") }
        } else {
            lines.append("• None")
        }

        lines.append("")
        lines.append("Year-to-date spend: \(ytdSpend.formatted(.currency(code: Locale.current.currency?.identifier ?? "USD")))")
        lines.append("Generated: \(Date().formatted(date: .abbreviated, time: .shortened))")

        return try HQPDF.makePDF(
            filename: "HorseHQ-VetSummary-\(horse.name.replacingOccurrences(of: " ", with: "_"))",
            title: "Vet Summary",
            lines: lines
        )
    }

    private func subtleHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }
}

// MARK: - Emergency card

private struct EmergencyCardView: View {
    @AppStorage("emergency.ownerName") private var ownerName: String = ""
    @AppStorage("emergency.ownerPhone") private var ownerPhone: String = ""
    @AppStorage("emergency.barnAddress") private var barnAddress: String = ""
    @AppStorage("emergency.vetName") private var vetName: String = ""
    @AppStorage("emergency.vetPhone") private var vetPhone: String = ""
    @AppStorage("emergency.farrierName") private var farrierName: String = ""
    @AppStorage("emergency.farrierPhone") private var farrierPhone: String = ""
    @AppStorage("emergency.notes") private var notes: String = ""

    @State private var pdfURL: URL?

    var body: some View {
        List {
            Section("Info") {
                HQGlassRow {
                    VStack(alignment: .leading, spacing: 12) {
                        TextField("Owner name", text: $ownerName)
                        TextField("Owner phone", text: $ownerPhone)
                            .keyboardType(.phonePad)
                        TextField("Barn address", text: $barnAddress)
                        Divider().opacity(0.35)
                        TextField("Vet name", text: $vetName)
                        TextField("Vet phone", text: $vetPhone)
                            .keyboardType(.phonePad)
                        TextField("Farrier name", text: $farrierName)
                        TextField("Farrier phone", text: $farrierPhone)
                            .keyboardType(.phonePad)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section("Notes") {
                HQGlassRow {
                    TextEditor(text: $notes)
                        .frame(minHeight: 120)
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section("Share") {
                HQGlassRow {
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            do {
                                pdfURL = try makePDF()
                                subtleHaptic()
                            } catch {
                                // keep silent; user can try again
                            }
                        } label: {
                            Label("Generate PDF", systemImage: "doc.richtext")
                        }
                        .buttonStyle(.borderedProminent)

                        if let pdfURL {
                            ShareLink(item: pdfURL) {
                                Label("Share emergency card", systemImage: "square.and.arrow.up")
                            }
                            .buttonStyle(.bordered)
                        }

                        Button {
                            copyAsText()
                            subtleHaptic()
                        } label: {
                            Label("Copy as text", systemImage: "doc.on.doc")
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
        }
        .magicalListStyle()
        .navigationTitle("Emergency Card")
    }

    private func makePDF() throws -> URL {
        let lines: [String] = [
            "Owner: \(ownerName) • \(ownerPhone)",
            barnAddress.isEmpty ? "" : "Barn: \(barnAddress)",
            "",
            "Vet: \(vetName) • \(vetPhone)",
            "Farrier: \(farrierName) • \(farrierPhone)",
            "",
            notes.isEmpty ? "" : "Notes: \(notes)",
            "",
            "Generated: \(Date().formatted(date: .abbreviated, time: .shortened))"
        ].filter { !$0.isEmpty }

        return try HQPDF.makePDF(
            filename: "HorseHQ-EmergencyCard",
            title: "Emergency Card",
            lines: lines
        )
    }

    private func copyAsText() {
        #if canImport(UIKit)
        let text = """
        Emergency Card
        Owner: \(ownerName) • \(ownerPhone)
        Barn: \(barnAddress)
        Vet: \(vetName) • \(vetPhone)
        Farrier: \(farrierName) • \(farrierPhone)
        Notes: \(notes)
        """
        UIPasteboard.general.string = text
        #endif
    }

    private func subtleHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }
}

// MARK: - Inventory (local storage, functional)

private struct InventoryView: View {
    @AppStorage("inventory.items.json") private var json: String = ""

    @State private var items: [InventoryItem] = []
    @State private var showAdd = false
    @State private var editItem: InventoryItem?

    private func sort(_ a: InventoryItem, _ b: InventoryItem) -> Bool {
        if a.isLow != b.isLow { return a.isLow && !b.isLow }
        return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
    }

    private var displayed: [InventoryItem] { items.sorted(by: sort) }

    var body: some View {
        List {
            if displayed.isEmpty {
                Section {
                    HQGlassRow {
                        ContentUnavailableView(
                            "No inventory yet",
                            systemImage: "shippingbox",
                            description: Text("Track feed, supplements, and supplies with low-stock alerts.")
                        )
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                Section("Supplies") {
                    ForEach(displayed) { item in
                        HQGlassRow {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(item.name).font(.headline)
                                    Text(item.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    if item.isLow {
                                        StatusPill(text: "Low", style: .dueSoon)
                                    }
                                }

                                Spacer()

                                Button {
                                    editItem = item
                                    subtleHaptic()
                                } label: {
                                    Image(systemName: "pencil")
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .onDelete { offsets in
                        // Delete by ID (safe even when list is sorted)
                        let ids = offsets.compactMap { idx in displayed.indices.contains(idx) ? displayed[idx].id : nil }
                        items.removeAll { ids.contains($0.id) }
                        persist()
                        subtleHaptic()
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
        }
        .magicalListStyle()
        .navigationTitle("Inventory")
        .toolbar {
            Button { showAdd = true; subtleHaptic() } label: { Image(systemName: "plus") }
        }
        .onAppear { load() }
        .sheet(isPresented: $showAdd) {
            InventoryEditor(item: nil) { newItem in
                items.append(newItem)
                persist()
            }
        }
        .sheet(item: $editItem) { item in
            InventoryEditor(item: item) { updated in
                if let idx = items.firstIndex(where: { $0.id == updated.id }) {
                    items[idx] = updated
                    persist()
                }
            }
        }
    }

    private func load() {
        guard let data = Data(base64Encoded: json), !data.isEmpty else {
            items = []
            return
        }
        do {
            items = try JSONDecoder().decode([InventoryItem].self, from: data)
        } catch {
            items = []
        }
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(items)
            json = data.base64EncodedString()
        } catch {
            // ignore
        }
    }

    private func subtleHaptic() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        #endif
    }
}

private struct InventoryItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var unit: String
    var lowThreshold: Double
    var notes: String

    var isLow: Bool { quantity <= lowThreshold }

    var subtitle: String {
        let q = String(format: "%.1f", quantity)
        let low = String(format: "%.1f", lowThreshold)
        let unitPart = unit.isEmpty ? "" : " \(unit)"
        return "\(q)\(unitPart) • low at \(low)\(unitPart)"
    }
}

private struct InventoryEditor: View {
    @Environment(\.dismiss) private var dismiss

    let item: InventoryItem?
    let onSave: (InventoryItem) -> Void

    @State private var name: String = ""
    @State private var quantity: String = ""
    @State private var unit: String = ""
    @State private var low: String = ""
    @State private var notes: String = ""

    var body: some View {
        MagicalScreen {
            NavigationStack {
                Form {
                    Section("Item") {
                        TextField("Name", text: $name)
                        TextField("Quantity", text: $quantity).keyboardType(.decimalPad)
                        TextField("Unit (lbs, bags, scoops)", text: $unit)
                        TextField("Low-stock threshold", text: $low).keyboardType(.decimalPad)
                    }
                    Section("Notes") {
                        TextEditor(text: $notes).frame(minHeight: 120)
                    }
                }
                .magicalListStyle()
                .navigationTitle(item == nil ? "Add Item" : "Edit Item")
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Cancel", systemImage: "xmark") { dismiss() }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Save", systemImage: "checkmark") { save() }
                            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                .onAppear {
                    if let item {
                        name = item.name
                        quantity = String(item.quantity)
                        unit = item.unit
                        low = String(item.lowThreshold)
                        notes = item.notes
                    }
                }
            }
        }
    }

    private func save() {
        let q = Double(quantity.replacingOccurrences(of: ",", with: ".")) ?? 0
        let l = Double(low.replacingOccurrences(of: ",", with: ".")) ?? 0
        var out = item ?? InventoryItem(name: "", quantity: 0, unit: "", lowThreshold: 0, notes: "")
        out.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        out.quantity = max(0, q)
        out.unit = unit.trimmingCharacters(in: .whitespacesAndNewlines)
        out.lowThreshold = max(0, l)
        out.notes = notes
        onSave(out)
        dismiss()
    }
}

// MARK: - Shared row style

private struct HQGlassRow<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        GlassCard { content }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }
}

// MARK: - Simple PDF generator

private enum HQPDF {
    static func makePDF(filename: String, title: String, lines: [String]) throws -> URL {
        #if canImport(UIKit)
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter @ 72 dpi
        let margin: CGFloat = 36
        let contentRect = pageRect.insetBy(dx: margin, dy: margin)

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        let data = renderer.pdfData { ctx in
            ctx.beginPage()

            let titleFont = UIFont.systemFont(ofSize: 20, weight: .semibold)
            let bodyFont = UIFont.systemFont(ofSize: 12, weight: .regular)

            var y = contentRect.minY

            let titleAttr = NSAttributedString(string: title, attributes: [.font: titleFont])
            let titleSize = titleAttr.boundingRect(
                with: CGSize(width: contentRect.width, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                context: nil
            ).size
            titleAttr.draw(in: CGRect(x: contentRect.minX, y: y, width: contentRect.width, height: titleSize.height))
            y += titleSize.height + 14

            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineBreakMode = .byWordWrapping

            for line in lines {
                let attr = NSAttributedString(
                    string: line,
                    attributes: [
                        .font: bodyFont,
                        .paragraphStyle: paragraphStyle
                    ]
                )
                let rect = attr.boundingRect(
                    with: CGSize(width: contentRect.width, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    context: nil
                )
                if y + rect.height > contentRect.maxY {
                    ctx.beginPage()
                    y = contentRect.minY
                }
                attr.draw(in: CGRect(x: contentRect.minX, y: y, width: contentRect.width, height: rect.height))
                y += rect.height + 6
            }
        }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(filename)-\(Int(Date().timeIntervalSince1970)).pdf")

        // Keep this explicit too (same inference issue can happen here in some builds)
        try data.write(to: url, options: Data.WritingOptions.atomic)
        return url
        #else
        throw NSError(domain: "HQPDF", code: -1, userInfo: [NSLocalizedDescriptionKey: "PDF export requires UIKit."])
        #endif
    }
}
