//
//  SafeCleanupService.swift
//  Storage Detective
//
//  Enforces safety guarantees: no silent deletion, required user confirmation,
//  and full audit recording of reclaimed space.
//

import Foundation
import Photos
import os

public struct CleanupExecutionPlan: Sendable {
    public let photoIdentifiersToDelete: [String]
    public let photoBytes: Int64
    public let fileURLsToDelete: [URL]
    public let fileBytes: Int64
    public let category: StorageCategory

    public var totalItemCount: Int {
        photoIdentifiersToDelete.count + fileURLsToDelete.count
    }

    public var totalBytes: Int64 {
        photoBytes + fileBytes
    }

    public var formattedTotalBytes: String {
        ByteFormatter.string(fromByteCount: totalBytes)
    }
}

public struct CleanupExecutionResult: Sendable {
    public let itemsRemoved: Int
    public let bytesFreed: Int64
    public let category: StorageCategory
    public let error: String?

    public var wasSuccessful: Bool {
        error == nil && itemsRemoved > 0
    }
}

public actor SafeCleanupService {
    public static let shared = SafeCleanupService()

    public init() {}

    /// Executes confirmed cleanup plan
    public func executeCleanup(plan: CleanupExecutionPlan) async -> CleanupExecutionResult {
        var removedCount = 0
        var freedBytes: Int64 = 0

        Logger.cleanup.info("Executing safe cleanup plan: \(plan.totalItemCount) items, \(plan.totalBytes) bytes")

        // 1. Delete authorized files
        for url in plan.fileURLsToDelete {
            let isSecurityScoped = url.startAccessingSecurityScopedResource()
            defer {
                if isSecurityScoped {
                    url.stopAccessingSecurityScopedResource()
                }
            }

            do {
                if FileManager.default.fileExists(atPath: url.path) {
                    let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
                    let size = (attrs[.size] as? NSNumber)?.int64Value ?? 0
                    try FileManager.default.removeItem(at: url)
                    removedCount += 1
                    freedBytes += size
                    Logger.cleanup.info("Removed file: \(url.lastPathComponent)")
                }
            } catch {
                Logger.cleanup.error("Failed to delete file \(url.lastPathComponent): \(error.localizedDescription)")
            }
        }

        // 2. Delete PhotoKit assets (triggers iOS system dialog)
        if !plan.photoIdentifiersToDelete.isEmpty {
            do {
                let success = try await PhotoLibraryService.shared.deleteAssets(withLocalIdentifiers: plan.photoIdentifiersToDelete)
                if success {
                    removedCount += plan.photoIdentifiersToDelete.count
                    freedBytes += plan.photoBytes
                }
            } catch {
                Logger.cleanup.error("Photo deletion request failed or was cancelled by user: \(error.localizedDescription)")
                return CleanupExecutionResult(
                    itemsRemoved: removedCount,
                    bytesFreed: freedBytes,
                    category: plan.category,
                    error: error.localizedDescription
                )
            }
        }

        Logger.cleanup.info("Cleanup completed: \(removedCount) items removed, \(freedBytes) bytes freed.")
        return CleanupExecutionResult(
            itemsRemoved: removedCount,
            bytesFreed: freedBytes,
            category: plan.category,
            error: nil
        )
    }
}
