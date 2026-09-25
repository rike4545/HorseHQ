//
//  FileStore.swift
//  HorseHQ
//
//  Created by Bryan on 1/5/26.
//


import Foundation
import UniformTypeIdentifiers

enum FileStore {
    nonisolated static func documentsDir() throws -> URL {
        let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        guard let dir = urls.first else { throw NSError(domain: "FileStore", code: 1) }
        return dir
    }

    nonisolated static func copyIntoAppDocuments(from source: URL) throws -> String {
        let dir = try documentsDir()
        let ext = source.pathExtension.isEmpty ? "dat" : source.pathExtension
        let filename = "\(UUID().uuidString).\(ext)"
        let dest = dir.appendingPathComponent(filename)

        // If it’s security-scoped, start/stop access safely.
        let didStart = source.startAccessingSecurityScopedResource()
        defer { if didStart { source.stopAccessingSecurityScopedResource() } }

        if FileManager.default.fileExists(atPath: dest.path) {
            try FileManager.default.removeItem(at: dest)
        }
        try FileManager.default.copyItem(at: source, to: dest)
        return filename
    }

    nonisolated static func urlForStoredFilename(_ filename: String) throws -> URL {
        try documentsDir().appendingPathComponent(filename)
    }
}
