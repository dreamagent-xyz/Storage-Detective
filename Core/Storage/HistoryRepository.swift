//
//  HistoryRepository.swift
//  Storage Detective
//
//  Manages persistent local storage of snapshots, cleanup audit logs, and file records.
//

import Foundation
import os

public final class HistoryRepository {
    public static let shared = HistoryRepository()

    private let fileManager = FileManager.default
    private let snapshotsFilename = "storage_snapshots.json"
    private let cleanupHistoryFilename = "cleanup_history.json"
    private let analyzedFilesFilename = "analyzed_files.json"

    private var storageDirectory: URL {
        let paths = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)
        let appSupport = paths[0].appendingPathComponent("StorageDetective", isDirectory: true)
        if !fileManager.fileExists(atPath: appSupport.path) {
            try? fileManager.createDirectory(at: appSupport, withIntermediateDirectories: true)
        }
        return appSupport
    }

    public init() {}

    // MARK: - Storage Snapshots

    public func loadSnapshots() -> [StorageSnapshot] {
        let url = storageDirectory.appendingPathComponent(snapshotsFilename)
        guard let data = try? Data(contentsOf: url),
              let snapshots = try? JSONDecoder().decode([StorageSnapshot].self, from: data) else {
            return []
        }
        return snapshots.sorted { $0.timestamp > $1.timestamp }
    }

    public func saveSnapshot(_ snapshot: StorageSnapshot) {
        var snapshots = loadSnapshots()
        snapshots.removeAll { $0.id == snapshot.id }
        snapshots.insert(snapshot, at: 0)

        // Keep maximum 100 snapshots for history trend
        if snapshots.count > 100 {
            snapshots = Array(snapshots.prefix(100))
        }

        let url = storageDirectory.appendingPathComponent(snapshotsFilename)
        if let data = try? JSONEncoder().encode(snapshots) {
            try? data.write(to: url, options: .atomic)
            Logger.storage.info("Saved storage snapshot at \(snapshot.timestamp)")
        }
    }

    // MARK: - Cleanup Audit Log

    public func loadCleanupHistory() -> [CleanupRecord] {
        let url = storageDirectory.appendingPathComponent(cleanupHistoryFilename)
        guard let data = try? Data(contentsOf: url),
              let records = try? JSONDecoder().decode([CleanupRecord].self, from: data) else {
            return []
        }
        return records.sorted { $0.timestamp > $1.timestamp }
    }

    public func recordCleanup(_ record: CleanupRecord) {
        var history = loadCleanupHistory()
        history.insert(record, at: 0)

        let url = storageDirectory.appendingPathComponent(cleanupHistoryFilename)
        if let data = try? JSONEncoder().encode(history) {
            try? data.write(to: url, options: .atomic)
            Logger.cleanup.info("Recorded cleanup event: \(record.summary)")
        }
    }

    // MARK: - User Authorized Files Cache

    public func loadAnalyzedFiles() -> [AnalyzedFileItem] {
        let url = storageDirectory.appendingPathComponent(analyzedFilesFilename)
        guard let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([AnalyzedFileItem].self, from: data) else {
            return []
        }
        return items
    }

    public func saveAnalyzedFiles(_ files: [AnalyzedFileItem]) {
        let url = storageDirectory.appendingPathComponent(analyzedFilesFilename)
        if let data = try? JSONEncoder().encode(files) {
            try? data.write(to: url, options: .atomic)
            Logger.files.info("Cached metadata for \(files.count) analyzed files.")
        }
    }

    // MARK: - Reset All Data (Privacy Guarantee)

    public func clearAllStoredData() {
        let files = [snapshotsFilename, cleanupHistoryFilename, analyzedFilesFilename]
        for name in files {
            let url = storageDirectory.appendingPathComponent(name)
            try? fileManager.removeItem(at: url)
        }
        Logger.security.info("All local application data wiped.")
    }
}
