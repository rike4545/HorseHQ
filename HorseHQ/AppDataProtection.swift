import Foundation

enum AppDataProtection {
    private nonisolated static let backupRootFolder = "DataBackups"
    private nonisolated static let maxBackupCount = 14
    private nonisolated static let lastVersionBackupKey = "backup.lastVersionCompleted"
    private nonisolated static let lastDailyBackupKey = "backup.lastDailyDayKey"
    private nonisolated static let preflightVersionBackupKey = "backup.lastPreflightVersion"

    nonisolated static func createPreflightBackupIfNeeded() {
        let defaults = UserDefaults.standard
        let version = appVersionString
        guard defaults.string(forKey: preflightVersionBackupKey) != version else { return }

        do {
            try createBackup(reason: "preflight-update")
            defaults.set(version, forKey: preflightVersionBackupKey)
        } catch {
            // Best-effort protection. Launch should proceed even if backup fails.
            print("AppDataProtection preflight backup failed: \(error)")
        }
    }

    nonisolated static func createLaunchBackupIfNeeded() {
        let defaults = UserDefaults.standard
        let version = appVersionString
        let today = dayKey(for: .now)
        let needsVersionBackup = defaults.string(forKey: lastVersionBackupKey) != version
        let needsDailyBackup = defaults.string(forKey: lastDailyBackupKey) != today
        guard needsVersionBackup || needsDailyBackup else { return }

        do {
            try createBackup(reason: needsVersionBackup ? "post-update-launch" : "daily-launch")
            defaults.set(version, forKey: lastVersionBackupKey)
            defaults.set(today, forKey: lastDailyBackupKey)
        } catch {
            // Best-effort protection. Launch should proceed even if backup fails.
            print("AppDataProtection launch backup failed: \(error)")
        }
    }

    nonisolated static func attemptRestoreFromLatestBackup() -> Bool {
        do {
            let backups = try existingBackupFolders()
            for folder in backups {
                let sourceAppSupport = folder.appendingPathComponent("ApplicationSupport", isDirectory: true)
                guard FileManager.default.fileExists(atPath: sourceAppSupport.path) else { continue }
                let targetAppSupport = try applicationSupportDirectory(createIfMissing: true)
                try replaceDirectory(at: targetAppSupport, with: sourceAppSupport)
                return true
            }
        } catch {
            print("AppDataProtection restore failed: \(error)")
        }
        return false
    }

    private nonisolated static func createBackup(reason: String) throws {
        let fm = FileManager.default
        let root = try backupRootURL(createIfMissing: true)
        let backupFolder = root.appendingPathComponent("\(timestampKey(for: .now))-\(safeFolderName(reason))", isDirectory: true)
        try fm.createDirectory(at: backupFolder, withIntermediateDirectories: true)

        if let appSupport = try? applicationSupportDirectory(createIfMissing: false),
           fm.fileExists(atPath: appSupport.path) {
            let appSupportCopy = backupFolder.appendingPathComponent("ApplicationSupport", isDirectory: true)
            try fm.copyItem(at: appSupport, to: appSupportCopy)
        }

        let defaultsURL = backupFolder.appendingPathComponent("UserDefaults.json")
        try writeUserDefaultsJSON(to: defaultsURL)

        let manifest = BackupManifest(
            createdAtISO8601: isoString(from: .now),
            appVersion: appVersionString,
            reason: reason
        )
        let manifestURL = backupFolder.appendingPathComponent("manifest.json")
        let data = try JSONEncoder.pretty.encode(manifest)
        try data.write(to: manifestURL, options: [.atomic])

        try pruneBackupsIfNeeded(in: root)
    }

    private nonisolated static func replaceDirectory(at destination: URL, with source: URL) throws {
        let fm = FileManager.default
        let parent = destination.deletingLastPathComponent()
        let staging = parent.appendingPathComponent("\(destination.lastPathComponent).restore-staging", isDirectory: true)
        let rollback = parent.appendingPathComponent("\(destination.lastPathComponent).restore-rollback", isDirectory: true)

        try? fm.removeItem(at: staging)
        try? fm.removeItem(at: rollback)

        if fm.fileExists(atPath: destination.path) {
            try fm.moveItem(at: destination, to: rollback)
        }

        do {
            try fm.copyItem(at: source, to: staging)
            try fm.moveItem(at: staging, to: destination)
            try? fm.removeItem(at: rollback)
        } catch {
            try? fm.removeItem(at: destination)
            if fm.fileExists(atPath: rollback.path) {
                try? fm.moveItem(at: rollback, to: destination)
            }
            try? fm.removeItem(at: staging)
            throw error
        }
    }

    private nonisolated static func pruneBackupsIfNeeded(in root: URL) throws {
        let backups = try existingBackupFolders()
        guard backups.count > maxBackupCount else { return }
        for folder in backups.dropFirst(maxBackupCount) {
            try? FileManager.default.removeItem(at: folder)
        }
    }

    private nonisolated static func existingBackupFolders() throws -> [URL] {
        let root = try backupRootURL(createIfMissing: true)
        let items = try FileManager.default.contentsOfDirectory(
            at: root,
            includingPropertiesForKeys: [.isDirectoryKey, .nameKey],
            options: [.skipsHiddenFiles]
        )
        return items
            .filter {
                let values = try? $0.resourceValues(forKeys: [.isDirectoryKey])
                return values?.isDirectory == true
            }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    private nonisolated static func backupRootURL(createIfMissing: Bool) throws -> URL {
        let url = try FileStore.documentsDir().appendingPathComponent(backupRootFolder, isDirectory: true)
        if createIfMissing {
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }

    private nonisolated static func applicationSupportDirectory(createIfMissing: Bool) throws -> URL {
        let base = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: createIfMissing
        )
        return base
    }

    private nonisolated static func writeUserDefaultsJSON(to url: URL) throws {
        let dictionary = UserDefaults.standard.dictionaryRepresentation()
        let sanitized = sanitizeForJSON(dictionary) as? [String: Any] ?? [:]
        let data = try JSONSerialization.data(withJSONObject: sanitized, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: url, options: [.atomic])
    }

    private nonisolated static func sanitizeForJSON(_ value: Any) -> Any? {
        switch value {
        case let value as String:
            return value
        case let value as Bool:
            return value
        case let value as Int:
            return value
        case let value as Int8:
            return Int(value)
        case let value as Int16:
            return Int(value)
        case let value as Int32:
            return Int(value)
        case let value as Int64:
            return Int(value)
        case let value as UInt:
            return value
        case let value as UInt8:
            return UInt(value)
        case let value as UInt16:
            return UInt(value)
        case let value as UInt32:
            return UInt(value)
        case let value as UInt64:
            return value
        case let value as Double:
            return value
        case let value as Float:
            return Double(value)
        case let value as Date:
            return isoString(from: value)
        case let value as URL:
            return value.absoluteString
        case let value as Data:
            return value.base64EncodedString()
        case let value as [Any]:
            return value.compactMap { sanitizeForJSON($0) }
        case let value as [String: Any]:
            var output: [String: Any] = [:]
            for (key, item) in value {
                if let sanitized = sanitizeForJSON(item) {
                    output[key] = sanitized
                }
            }
            return output
        default:
            return nil
        }
    }

    private nonisolated static var appVersionString: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
        return "\(version) (\(build))"
    }

    private nonisolated static func safeFolderName(_ text: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let mapped = text.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
        return String(mapped)
    }

    private nonisolated static func timestampKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: date)
    }

    private nonisolated static func dayKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private nonisolated static func isoString(from date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }
}

private nonisolated struct BackupManifest: Codable {
    var createdAtISO8601: String
    var appVersion: String
    var reason: String
}

private nonisolated extension JSONEncoder {
    static var pretty: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}
