//
//  NotificationManager.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import Foundation
import UserNotifications

actor NotificationManager {
    static let shared = NotificationManager()

    // Global settings
    private var notificationsEnabled: Bool { bool(forKey: "notif.enabled", default: true) }
    private var quietEnabled: Bool { bool(forKey: "notif.quiet.enabled", default: true) }
    private var quietStartHour: Int { int(forKey: "notif.quiet.start", default: 22) } // 0-23
    private var quietEndHour: Int { int(forKey: "notif.quiet.end", default: 7) }      // 0-23

    func requestAuthorizationIfNeeded() async {
        guard notificationsEnabled else { return }
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .badge, .sound])
        }
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    func sendTestNotification() async {
        guard notificationsEnabled else { return }
        guard await isSystemAuthorized() else { return }

        let id = "test-\(UUID().uuidString)"
        let rawFire = Date().addingTimeInterval(5)
        let fire = adjustedForQuietHours(rawFire)
        let title = NSLocalizedString("HorseHQ reminder test", comment: "Notification test title")
        let body = NSLocalizedString("Notifications are working.", comment: "Notification test body")
        await schedule(id: id, title: title, body: body, fireAt: fire)
    }

    func cancel(id: String) async {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    // MARK: - Care
    func upsertCare(_ item: CareItem) async {
        let id = "care-\(item.id.uuidString)"
        await cancel(id: id)

        guard notificationsEnabled else { return }
        guard item.reminderEnabled else { return }
        guard let due = item.nextDue else { return }

        let rawFire = Calendar.current.date(byAdding: .minute, value: -max(0, item.reminderOffsetMinutes), to: due) ?? due
        guard rawFire > Date() else { return }

        let fire = adjustedForQuietHours(rawFire)

        let title = NSLocalizedString("Horse care due", comment: "Care reminder notification title")
        let horseName = item.horse?.name ?? "Horse"
        let body = "\(horseName): \(item.title)"

        await schedule(id: id, title: title, body: body, fireAt: fire)
    }

    // MARK: - Event
    func upsertEvent(_ event: EventItem) async {
        let id = "event-\(event.id.uuidString)"
        await cancel(id: id)

        guard notificationsEnabled else { return }
        guard event.reminderEnabled else { return }

        let rawFire = Calendar.current.date(byAdding: .minute, value: -max(0, event.reminderOffsetMinutes), to: event.startDate) ?? event.startDate
        guard rawFire > Date() else { return }

        let fire = adjustedForQuietHours(rawFire)

        let title = NSLocalizedString("Upcoming appointment", comment: "Event reminder notification title")
        let horseName = event.horse?.name ?? "Horse"
        let body = "\(horseName): \(event.title)"

        await schedule(id: id, title: title, body: body, fireAt: fire)
    }

    // MARK: - Doc expiry
    func upsertDoc(_ doc: DocumentItem) async {
        let id = "doc-\(doc.id.uuidString)"
        await cancel(id: id)

        guard notificationsEnabled else { return }
        guard doc.reminderEnabled else { return }
        guard let exp = doc.expiryDate else { return }

        let rawFire = Calendar.current.date(byAdding: .day, value: -max(0, doc.reminderLeadDays), to: exp) ?? exp
        guard rawFire > Date() else { return }

        let fire = adjustedForQuietHours(rawFire)

        let title = NSLocalizedString("Document expiring", comment: "Document reminder notification title")
        let horseName = doc.horse?.name ?? "Horse"
        let body = "\(horseName): \(doc.title) expires soon"

        await schedule(id: id, title: title, body: body, fireAt: fire)
    }

    // MARK: - Helpers

    private func schedule(id: String, title: String, body: String, fireAt: Date) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireAt)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)

        let req = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(req)
    }

    private func adjustedForQuietHours(_ date: Date) -> Date {
        guard quietEnabled else { return date }
        let cal = Calendar.current
        let hour = cal.component(.hour, from: date)

        let start = quietStartHour
        let end = quietEndHour

        // Quiet window may wrap midnight.
        let inQuiet: Bool = {
            if start == end { return false }
            if start < end {
                return (hour >= start && hour < end)
            } else {
                return (hour >= start || hour < end)
            }
        }()

        guard inQuiet else { return date }

        // Move to quietEnd hour (same day if possible, otherwise next day).
        var comps = cal.dateComponents([.year, .month, .day], from: date)
        comps.hour = end
        comps.minute = 0

        let candidate = cal.date(from: comps) ?? date
        if candidate > date { return candidate }
        return cal.date(byAdding: .day, value: 1, to: candidate) ?? candidate
    }

    private func bool(forKey key: String, default defaultValue: Bool) -> Bool {
        if let value = UserDefaults.standard.object(forKey: key) as? Bool {
            return value
        }
        return defaultValue
    }

    private func int(forKey key: String, default defaultValue: Int) -> Int {
        if let value = UserDefaults.standard.object(forKey: key) as? Int {
            return value
        }
        return defaultValue
    }

    private func isSystemAuthorized() async -> Bool {
        let status = await authorizationStatus()
        switch status {
        case .authorized, .provisional, .ephemeral:
            return true
        default:
            return false
        }
    }
}
