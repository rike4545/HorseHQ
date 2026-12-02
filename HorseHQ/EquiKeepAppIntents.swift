import AppIntents
import Foundation

struct OpenEquiKeepHorsesIntent: AppIntent {
    static var title: LocalizedStringResource = "Open EquiKeep Horses"
    static var description = IntentDescription("Open your horses in EquiKeep.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set("horses", forKey: "root.selection")
        return .result()
    }
}

struct OpenEquiKeepScheduleIntent: AppIntent {
    static var title: LocalizedStringResource = "Open EquiKeep Schedule"
    static var description = IntentDescription("Open the barn schedule in EquiKeep.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set("calendar", forKey: "root.selection")
        return .result()
    }
}

struct OpenEquiKeepOperationsIntent: AppIntent {
    static var title: LocalizedStringResource = "Open EquiKeep Operations"
    static var description = IntentDescription("Open clients, staff, billing and barn operations in EquiKeep.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set("operations", forKey: "root.selection")
        return .result()
    }
}

struct OpenEquiKeepAssistantIntent: AppIntent {
    static var title: LocalizedStringResource = "Open EquiKeep Assistant"
    static var description = IntentDescription("Open the barn-aware EquiKeep Assistant.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        UserDefaults.standard.set("assistant", forKey: "root.selection")
        return .result()
    }
}

struct EquiKeepAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenEquiKeepHorsesIntent(),
            phrases: [
                "Open horses in \(.applicationName)",
                "Show my horses in \(.applicationName)"
            ],
            shortTitle: "Horses",
            systemImageName: "hare"
        )

        AppShortcut(
            intent: OpenEquiKeepScheduleIntent(),
            phrases: [
                "Open my barn schedule in \(.applicationName)",
                "Show my schedule in \(.applicationName)"
            ],
            shortTitle: "Schedule",
            systemImageName: "calendar"
        )

        AppShortcut(
            intent: OpenEquiKeepOperationsIntent(),
            phrases: [
                "Open barn operations in \(.applicationName)",
                "Open billing in \(.applicationName)"
            ],
            shortTitle: "Operations",
            systemImageName: "building.2"
        )

        AppShortcut(
            intent: OpenEquiKeepAssistantIntent(),
            phrases: [
                "Ask \(.applicationName)",
                "Open the assistant in \(.applicationName)"
            ],
            shortTitle: "Assistant",
            systemImageName: "sparkles"
        )
    }
}
