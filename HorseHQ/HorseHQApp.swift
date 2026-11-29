import SwiftUI
import SwiftData

@main
struct HorseHQApp: App {
    @Environment(\.scenePhase) private var scenePhase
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
    @AppStorage("ui.accessibility.largeTapTargets") private var largeTapTargets = false
    @AppStorage("ui.accessibility.boldText") private var boldAccessibilityText = false
    @AppStorage("app.locale.region") private var localeRegionRaw = AppLocaleRegion.system.rawValue

    @State private var didEvaluateRecoveryMode = false
    @State private var showRecoveryModeNotice = false
    @State private var didScheduleLaunchTasks = false

    init() {
        FirebaseBootstrap.configureIfAvailable()
    }

    private struct ContainerBootstrap {
        let container: ModelContainer
        let usingInMemoryFallback: Bool
    }

    private let bootstrap: ContainerBootstrap = {
        let schema = Schema([
            Horse.self,
            EventItem.self,
            CareItem.self,
            HealthRecord.self,
            RideLog.self,
            Expense.self,
            DocumentItem.self,
            Contact.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return ContainerBootstrap(
                container: try ModelContainer(for: schema, configurations: [config]),
                usingInMemoryFallback: false
            )
        } catch {
            if AppDataProtection.attemptRestoreFromLatestBackup(),
               let recovered = try? ModelContainer(for: schema, configurations: [config]) {
                return ContainerBootstrap(container: recovered, usingInMemoryFallback: false)
            }

            // Fall back to in-memory mode so the app can still open.
            let memoryOnlyConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            if let memoryContainer = try? ModelContainer(for: schema, configurations: [memoryOnlyConfig]) {
                print("HorseHQ warning: persistent store unavailable, using in-memory fallback. Root error: \(error)")
                return ContainerBootstrap(container: memoryContainer, usingInMemoryFallback: true)
            }

            fatalError("Failed to create any ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            let preferredAppearance = PreferredAppearance.from(storageValue: appearanceModeRaw)
            let selectedThemePreset = MagicThemePreset.from(storageValue: themePresetRaw)
            let selectedTheme = ThemeCustomization.resolvedTheme(
                baseTheme: selectedThemePreset.theme,
                customEnabled: customThemeEnabled,
                customAccentHex: customAccentHex,
                customGlowHex: customGlowHex,
                customBgTopHex: customBgTopHex,
                customBgBottomHex: customBgBottomHex,
                customAuroraAHex: customAuroraAHex,
                customAuroraBHex: customAuroraBHex
            )
            let readabilityTextSize = ReadabilityTextSize.from(storageValue: readabilityTextSizeRaw)
            let localeRegion = AppLocaleRegion.from(storageValue: localeRegionRaw)

            rootContent(readabilityTextSize: readabilityTextSize)
                .controlSize(largeTapTargets ? .large : .regular)
                .environment(\.defaultMinListRowHeight, largeTapTargets ? 56 : 44)
                .modifier(BoldAccessibilityTextModifier(enabled: boldAccessibilityText))
                .environment(\.magicTheme, selectedTheme)
                .environment(\.locale, localeRegion.locale)
                .tint(selectedTheme.accent)
                .preferredColorScheme(preferredAppearance.colorScheme)
                .removeAdsSupportPrompts()
                .task {
                    // Separate from the launch tasks: consent waits on the user.
                    await RemoveAdsStore.shared.load()
                    await AdConsentGate.shared.gatherConsentAndStartAds(
                        skipAds: RemoveAdsStore.shared.isAdFree
                    )
                    AdMobManager.shared.startIfNeeded()
                }
                .onAppear {
                    guard !didEvaluateRecoveryMode else { return }
                    didEvaluateRecoveryMode = true
                    showRecoveryModeNotice = bootstrap.usingInMemoryFallback
                    AppSessionManager.shared.handleScenePhase(.active)
                }
                .onChange(of: scenePhase) { _, newPhase in
                    AppSessionManager.shared.handleScenePhase(newPhase)
                    if newPhase == .active {
                        AdMobManager.shared.loadInterstitialIfNeeded()
                    }
                }
                .alert("Using temporary data mode", isPresented: $showRecoveryModeNotice) {
                    Button("OK", role: .cancel) {}
                } message: {
                    Text("HorseHQ started with in-memory storage because your saved data could not be opened. You can keep using the app this session and restore from your latest backup in Trunk.")
                }
                .task {
                    guard !didScheduleLaunchTasks else { return }
                    didScheduleLaunchTasks = true

                    let shouldCreateLaunchBackup = !bootstrap.usingInMemoryFallback

                    if shouldCreateLaunchBackup {
                        if bootstrap.container.mainContext.hasChanges {
                            try? bootstrap.container.mainContext.save()
                        }
                    }

                    Task.detached(priority: .utility) {
                        AppDataProtection.createPreflightBackupIfNeeded()
                        if shouldCreateLaunchBackup {
                            AppDataProtection.createLaunchBackupIfNeeded()
                        }
                    }
                }
        }
        .modelContainer(bootstrap.container)
    }

    @ViewBuilder
    private func rootContent(readabilityTextSize: ReadabilityTextSize) -> some View {
        if let fixedSize = readabilityTextSize.dynamicTypeSize {
            RootView()
                .dynamicTypeSize(fixedSize)
        } else {
            RootView()
        }
    }
}

private struct BoldAccessibilityTextModifier: ViewModifier {
    let enabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.fontWeight(.semibold)
        } else {
            content
        }
    }
}
