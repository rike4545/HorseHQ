import SwiftUI

struct RootView: View {
    @Environment(\.horizontalSizeClass) private var hSize
    @AppStorage("root.selection") private var selectionStorage = RootTab.today.storageKey
    @State private var selection: RootTab?

    private enum RootTab: CaseIterable, Identifiable {
        case today
        case horses
        case calendar
        case operations
        case assistant
        case more
        var id: String { storageKey }

        var storageKey: String {
            switch self {
            case .today: return "today"
            case .horses: return "horses"
            case .calendar: return "calendar"
            case .operations: return "operations"
            case .assistant: return "assistant"
            case .more: return "more"
            }
        }

        var title: String {
            switch self {
            case .today: return NSLocalizedString("Planner", comment: "Root tab")
            case .horses: return NSLocalizedString("Horses", comment: "Root tab")
            case .calendar: return NSLocalizedString("Schedule", comment: "Root tab")
            case .operations: return NSLocalizedString("Operations", comment: "Root tab")
            case .assistant: return NSLocalizedString("Assistant", comment: "Root tab")
            case .more: return NSLocalizedString("Trunk", comment: "Root tab")
            }
        }

        var systemImage: String {
            switch self {
            case .today: return "figure.equestrian.sports"
            case .horses: return "hare"
            case .calendar: return "calendar"
            case .operations: return "building.2"
            case .assistant: return "sparkles"
            case .more: return "shippingbox.circle"
            }
        }

        static func from(storageKey: String) -> RootTab {
            allCases.first(where: { $0.storageKey == storageKey }) ?? .today
        }
    }

    var body: some View {
        Group {
            if hSize == .regular {
                NavigationSplitView {
                    List(RootTab.allCases, selection: $selection) { tab in
                        Label(tab.title, systemImage: tab.systemImage)
                            .tag(tab)
                    }
                    .listStyle(.sidebar)
                    .navigationTitle(Text("EquiKeep"))
                } detail: {
                    detailView(for: selection ?? .today)
                        .safeAreaInset(edge: .bottom) {
                            AdBannerPlacementView()
                        }
                }
                .navigationSplitViewStyle(.balanced)
            } else {
                TabView(selection: tabSelection) {
                    TodayView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Planner", comment: "Root tab"), systemImage: "figure.equestrian.sports") }
                        .tag(RootTab.today)

                    HorsesView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Horses", comment: "Root tab"), systemImage: "hare") }
                        .tag(RootTab.horses)

                    CalendarView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Schedule", comment: "Root tab"), systemImage: "calendar") }
                        .tag(RootTab.calendar)

                    EquiKeepOperationsView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Operations", comment: "Root tab"), systemImage: "building.2") }
                        .tag(RootTab.operations)

                    EquiKeepAssistantView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Assistant", comment: "Root tab"), systemImage: "sparkles") }
                        .tag(RootTab.assistant)

                    MoreView()
                        .safeAreaInset(edge: .bottom) { AdBannerPlacementView() }
                        .tabItem { Label(NSLocalizedString("Trunk", comment: "Root tab"), systemImage: "shippingbox.circle") }
                        .tag(RootTab.more)
                }
                .tabBarMinimizeBehavior(.onScrollDown)
                .magicalToolbar()
            }
        }
        .onAppear {
            if selection == nil {
                selection = RootTab.from(storageKey: selectionStorage)
            }
        }
        .onChange(of: selection) { _, newValue in
            guard let newValue else { return }
            selectionStorage = newValue.storageKey
        }
    }

    @ViewBuilder
    private func detailView(for tab: RootTab) -> some View {
        switch tab {
        case .today:
            TodayView()
        case .horses:
            HorsesView()
        case .calendar:
            CalendarView()
        case .operations:
            EquiKeepOperationsView()
        case .assistant:
            EquiKeepAssistantView()
        case .more:
            MoreView()
        }
    }

    private var tabSelection: Binding<RootTab> {
        Binding(
            get: { selection ?? RootTab.from(storageKey: selectionStorage) },
            set: { selection = $0 }
        )
    }
}

private struct AdBannerPlacementView: View {
    @StateObject private var sessionManager = AppSessionManager.shared

    var body: some View {
        Group {
            if sessionManager.isBannerEligible {
                AdBannerView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 4)
        .padding(.bottom, 4)
        .background(.clear)
        .animation(.easeInOut(duration: 0.25), value: sessionManager.isBannerEligible)
    }
}
