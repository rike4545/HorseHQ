import SwiftUI
import SwiftData

struct HorsesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Horse.name) private var horses: [Horse]
    @AppStorage("horses.sort") private var sortStorage = HorseSort.nameAsc.rawValue
    @AppStorage("horses.filter") private var filterStorage = HorseFilter.all.rawValue

    @State private var showAdd = false
    @State private var searchText = ""
    @State private var sort: HorseSort = .nameAsc
    @State private var filter: HorseFilter = .all
    @State private var editingHorse: Horse?
    @State private var horseToDelete: Horse?

    fileprivate enum HorseSort: String, CaseIterable, Identifiable {
        case nameAsc
        case nameDesc
        case barnNameAsc
        case needsAttention

        var id: String { rawValue }

        var title: String {
            switch self {
            case .nameAsc:
                return "Name (A-Z)"
            case .nameDesc:
                return "Name (Z-A)"
            case .barnNameAsc:
                return "Barn name (A-Z)"
            case .needsAttention:
                return "Needs attention"
            }
        }

        static func from(storageValue: String) -> HorseSort {
            HorseSort(rawValue: storageValue) ?? .nameAsc
        }
    }

    fileprivate enum HorseFilter: String, CaseIterable, Identifiable {
        case all
        case favorites
        case attention

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all:
                return "All"
            case .favorites:
                return "Favorites"
            case .attention:
                return "Needs attention"
            }
        }
    }

    private var filteredHorses: [Horse] {
        let filtered = horses.filter { horse in
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let filterMatches: Bool
            switch filter {
            case .all:
                filterMatches = true
            case .favorites:
                filterMatches = horse.isFavorite
            case .attention:
                filterMatches = horse.attentionSummary().level != .clear
            }
            guard filterMatches else { return false }
            guard !query.isEmpty else { return true }
            let haystack = [
                horse.name,
                horse.barnName,
                horse.breed
            ]
            .joined(separator: " ")
            .lowercased()
            return haystack.contains(query.lowercased())
        }

        switch sort {
        case .nameAsc:
            return filtered.sorted { compareByPriorityThenName($0, $1, nameAscending: true) }
        case .nameDesc:
            return filtered.sorted { compareByPriorityThenName($0, $1, nameAscending: false) }
        case .barnNameAsc:
            return filtered.sorted {
                let lhsBarn = $0.barnName.isEmpty ? $0.name : $0.barnName
                let rhsBarn = $1.barnName.isEmpty ? $1.name : $1.barnName
                let comparison = lhsBarn.localizedCaseInsensitiveCompare(rhsBarn)
                if comparison == .orderedSame {
                    return compareByPriorityThenName($0, $1, nameAscending: true)
                }
                return comparison == .orderedAscending
            }
        case .needsAttention:
            return filtered.sorted { compareAttentionThenName($0, $1) }
        }
    }

    var body: some View {
        HorsesContentView(
            horses: horses,
            filteredHorses: filteredHorses,
            searchText: $searchText,
            sort: $sort,
            filter: $filter,
            showAdd: $showAdd,
            editingHorse: $editingHorse,
            horseToDelete: $horseToDelete,
            onDeleteOffsets: delete,
            onDeleteHorse: deleteHorse,
            attentionSummary: { $0.attentionSummary() }
        )
        .onAppear {
            sort = HorseSort.from(storageValue: sortStorage)
            filter = HorseFilter(rawValue: filterStorage) ?? .all
        }
        .onChange(of: sort) { _, newValue in
            sortStorage = newValue.rawValue
        }
        .onChange(of: filter) { _, newValue in
            filterStorage = newValue.rawValue
        }
    }

    private func delete(at offsets: IndexSet) {
        for idx in offsets {
            deleteHorse(filteredHorses[idx])
        }
    }

    private func deleteHorse(_ horse: Horse) {
        Task {
            for item in horse.care {
                await NotificationManager.shared.cancel(id: "care-\(item.id.uuidString)")
            }
            for ev in horse.events {
                await NotificationManager.shared.cancel(id: "event-\(ev.id.uuidString)")
            }
            for doc in horse.documents {
                await NotificationManager.shared.cancel(id: "doc-\(doc.id.uuidString)")
            }
            await MainActor.run {
                modelContext.delete(horse)
            }
        }
    }

    private func compareByPriorityThenName(_ lhs: Horse, _ rhs: Horse, nameAscending: Bool) -> Bool {
        let lhsSummary = lhs.attentionSummary()
        let rhsSummary = rhs.attentionSummary()

        if lhs.isFavorite != rhs.isFavorite {
            return lhs.isFavorite && !rhs.isFavorite
        }
        if lhsSummary.level != rhsSummary.level {
            return lhsSummary.level.sortPriority < rhsSummary.level.sortPriority
        }

        let comparison = lhs.name.localizedCaseInsensitiveCompare(rhs.name)
        if comparison == .orderedSame {
            return lhs.id.uuidString < rhs.id.uuidString
        }
        return nameAscending ? comparison == .orderedAscending : comparison == .orderedDescending
    }

    private func compareAttentionThenName(_ lhs: Horse, _ rhs: Horse) -> Bool {
        let lhsSummary = lhs.attentionSummary()
        let rhsSummary = rhs.attentionSummary()

        if lhsSummary.level != rhsSummary.level {
            return lhsSummary.level.sortPriority < rhsSummary.level.sortPriority
        }
        if lhsSummary.score != rhsSummary.score {
            return lhsSummary.score > rhsSummary.score
        }
        if lhs.isFavorite != rhs.isFavorite {
            return lhs.isFavorite && !rhs.isFavorite
        }
        let comparison = lhs.name.localizedCaseInsensitiveCompare(rhs.name)
        if comparison == .orderedSame {
            return lhs.id.uuidString < rhs.id.uuidString
        }
        return comparison == .orderedAscending
    }

}

private struct HorsesContentView: View {
    let horses: [Horse]
    let filteredHorses: [Horse]

    @Binding var searchText: String
    @Binding var sort: HorsesView.HorseSort
    @Binding var filter: HorsesView.HorseFilter
    @Binding var showAdd: Bool
    @Binding var editingHorse: Horse?
    @Binding var horseToDelete: Horse?

    let onDeleteOffsets: (IndexSet) -> Void
    let onDeleteHorse: (Horse) -> Void
    let attentionSummary: (Horse) -> HorseAttentionSummary

    var body: some View {
        MagicalScreen {
            NavigationStack {
                HorseList(
                    filteredHorses: filteredHorses,
                    filter: $filter,
                    onDeleteOffsets: onDeleteOffsets,
                    attentionSummary: attentionSummary,
                    onEditHorse: { editingHorse = $0 },
                    onDeleteHorse: { horseToDelete = $0 },
                    onToggleFavorite: { horse in horse.isFavorite.toggle() }
                )
                .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search horses")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        HStack(spacing: 8) {
                            Menu {
                                Section("Show") {
                                    Picker("Filter", selection: $filter) {
                                        ForEach(HorsesView.HorseFilter.allCases) { option in
                                            Text(option.title).tag(option)
                                        }
                                    }
                                }

                                Section("Sort") {
                                    Picker("Sort", selection: $sort) {
                                        ForEach(HorsesView.HorseSort.allCases) { option in
                                            Text(option.title).tag(option)
                                        }
                                    }
                                }
                            } label: {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                    .font(.title3.weight(.semibold))
                                    .frame(width: 36, height: 36)
                            }

                            Button { showAdd = true } label: {
                                Image(systemName: "plus")
                                    .font(.title3.weight(.bold))
                                    .frame(width: 36, height: 36)
                            }
                        }
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                        )
                    }
                }
                .sheet(isPresented: $showAdd) {
                    AddEditHorseView()
                }
                .sheet(item: $editingHorse) { horse in
                    AddEditHorseView(horse: horse)
                }
                .overlay {
                    if horses.isEmpty {
                        ContentUnavailableView("No horses yet",
                                               systemImage: "hare",
                                               description: Text("Add your first horse to start tracking care, health, rides, and costs."))
                            .overlay {
                                Button("Add Horse") { showAdd = true }
                                    .buttonStyle(.borderedProminent)
                                    .padding(.top, 160)
                            }
                    } else if filteredHorses.isEmpty {
                        ContentUnavailableView(
                            "No matching horses",
                            systemImage: "magnifyingglass",
                            description: Text(filter == .all ? "Try another search for horse name, barn name, or breed." : "Try a different filter or search for horse name, barn name, or breed.")
                        )
                        .overlay {
                            Button(filter == .all ? "Clear Search" : "Reset Filters") {
                                searchText = ""
                                filter = .all
                            }
                                .buttonStyle(.bordered)
                                .padding(.top, 160)
                        }
                    }
                }
                .confirmationDialog("Delete horse?", isPresented: Binding(
                    get: { horseToDelete != nil },
                    set: { if !$0 { horseToDelete = nil } }
                ), titleVisibility: .visible) {
                    if let horse = horseToDelete {
                        Button("Delete", role: .destructive) { onDeleteHorse(horse) }
                    }
                    Button("Cancel", role: .cancel) { horseToDelete = nil }
                } message: {
                    if let horse = horseToDelete {
                        Text("This will remove \(horse.name) and all related records.")
                    }
                }
            }
        }
    }
}

private struct HorseList: View {
    let filteredHorses: [Horse]
    @Binding var filter: HorsesView.HorseFilter
    let onDeleteOffsets: (IndexSet) -> Void
    let attentionSummary: (Horse) -> HorseAttentionSummary
    let onEditHorse: (Horse) -> Void
    let onDeleteHorse: (Horse) -> Void
    let onToggleFavorite: (Horse) -> Void

    var body: some View {
        List {
            if !filteredHorses.isEmpty {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(HorsesView.HorseFilter.allCases) { option in
                                Button {
                                    filter = option
                                } label: {
                                    Text(option.title)
                                        .font(.subheadline.weight(.semibold))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(filter == option ? Color.accentColor.opacity(0.18) : Color.white.opacity(0.10), in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            ForEach(filteredHorses) { horse in
                HorseListRow(
                    horse: horse,
                    summary: attentionSummary(horse),
                    onEdit: { onEditHorse(horse) },
                    onDelete: { onDeleteHorse(horse) },
                    onToggleFavorite: { onToggleFavorite(horse) }
                )
            }
            .onDelete(perform: onDeleteOffsets)

            Section {
                GlassCard {
                    HorseSuppliesAffiliateRow()
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
        }
        .magicalListStyle()
        .navigationTitle("Horses")
    }
}

private struct HorseRow: View {
    let horse: Horse
    let summary: HorseAttentionSummary

    var body: some View {
        HStack(spacing: 12) {
            Avatar(data: horse.photoData, fallback: horse.name)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text(horse.name).font(.headline)
                    if horse.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.yellow)
                            .accessibilityHidden(true)
                    }
                }
                let meta = [horse.barnName, horse.breed].filter { !$0.isEmpty }.joined(separator: " • ")
                if !meta.isEmpty {
                    Text(meta).foregroundStyle(.secondary).font(.subheadline)
                }
                HorseAttentionBadge(summary: summary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }
}

private struct HorseListRow: View {
    let horse: Horse
    let summary: HorseAttentionSummary
    let onEdit: () -> Void
    let onDelete: () -> Void
    let onToggleFavorite: () -> Void

    var body: some View {
        NavigationLink {
            HorseDetailView(horse: horse)
        } label: {
            GlassCard {
                HorseRow(horse: horse, summary: summary)
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button(action: onToggleFavorite) {
                Label(horse.isFavorite ? "Unfavorite" : "Favorite", systemImage: horse.isFavorite ? "star.slash" : "star")
            }
            .tint(.yellow)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(action: onEdit) {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)

            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

private struct HorseAttentionBadge: View {
    let summary: HorseAttentionSummary

    var body: some View {
        Label(summary.text, systemImage: summary.level.symbolName)
            .font(.caption.weight(.semibold))
            .foregroundStyle(summary.level.foregroundColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(summary.level.backgroundColor, in: Capsule())
            .accessibilityElement(children: .combine)
    }
}

private extension AttentionLevel {
    var symbolName: String {
        switch self {
        case .urgent: return "exclamationmark.triangle.fill"
        case .watch: return "clock.badge.exclamationmark.fill"
        case .clear: return "checkmark.circle.fill"
        }
    }

    var foregroundColor: Color {
        switch self {
        case .urgent: return .red
        case .watch: return .orange
        case .clear: return .green
        }
    }

    var backgroundColor: Color {
        switch self {
        case .urgent: return .red.opacity(0.12)
        case .watch: return .orange.opacity(0.14)
        case .clear: return .green.opacity(0.14)
        }
    }
}

private struct Avatar: View {
    let data: Data?
    let fallback: String

    var body: some View {
        Group {
            if let data, let ui = UIImage(data: data) {
                Image(uiImage: ui).resizable().scaledToFill()
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(.thinMaterial)
                    Text(String(fallback.prefix(1)).uppercased())
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
