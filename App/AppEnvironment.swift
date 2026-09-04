//
//  AppEnvironment.swift
//  Storage Detective
//
//  Central state coordinator binding services, persistence, and UI features.
//

import Foundation
import SwiftUI
import Photos
import Combine
import os

@MainActor
public final class AppEnvironment: ObservableObject {
    public static let shared = AppEnvironment()

    // MARK: - Published State

    @Published public var deviceStorage: DeviceStorageInfo = DeviceStorageInfo(totalCapacityBytes: 0, availableCapacityBytes: 0)
    @Published public var analyzedSummary: AnalyzedStorageSummary = AnalyzedStorageSummary()
    @Published public var analyzedFiles: [AnalyzedFileItem] = []
    @Published public var photoAssets: [PhotoAssetItem] = []
    @Published public var duplicateGroups: [DuplicateGroup] = []
    @Published public var findings: [DiagnosticFinding] = []
    @Published public var scoreResult: StorageScoreResult = StorageScoreCalculator.calculate(
        analyzedBytes: 0, duplicateBytes: 0, duplicateCount: 0,
        largeFileBytes: 0, largeFileCount: 0,
        oldFileBytes: 0, oldFileCount: 0,
        archiveBytes: 0, archiveCount: 0, recentCleanupsCount: 0
    )
    @Published public var snapshots: [StorageSnapshot] = []
    @Published public var cleanupHistory: [CleanupRecord] = []

    @Published public var isAnalyzing: Bool = false
    @Published public var analysisProgress: Double = 0.0
    @Published public var statusMessage: String = "Ready"
    @Published public var photoAccessLevel: PhotoAccessLevel = .notDetermined

    // User settings
    @AppStorage("hasCompletedOnboarding") public var hasCompletedOnboarding: Bool = false
    @AppStorage("isPrivacyLockEnabled") public var isPrivacyLockEnabled: Bool = false
    @AppStorage("selectedAppearance") public var selectedAppearance: String = "system" // system, light, dark

    private let systemStorageService = SystemStorageService.shared
    private let photoLibraryService = PhotoLibraryService.shared
    private let documentAnalysisService = DocumentAnalysisService.shared
    private let duplicateDetectionService = DuplicateDetectionService.shared
    private let diagnosticEngine = DiagnosticEngine.shared
    private let safeCleanupService = SafeCleanupService.shared
    private let historyRepository = HistoryRepository.shared

    public init() {
        loadPersistedState()
    }

    public func loadPersistedState() {
        self.analyzedFiles = historyRepository.loadAnalyzedFiles()
        self.snapshots = historyRepository.loadSnapshots()
        self.cleanupHistory = historyRepository.loadCleanupHistory()
        recalculateMetrics()
    }

    // MARK: - Refresh & Scan Operations

    public func refreshAll() async {
        await refreshDeviceStorage()
        await checkPhotoAuthorization()
        if photoAccessLevel.isAccessible && photoAssets.isEmpty {
            await scanPhotos(computeHashes: false)
        }
        recalculateMetrics()
    }

    public func refreshDeviceStorage() async {
        self.deviceStorage = await systemStorageService.fetchDeviceStorage()
    }

    public func checkPhotoAuthorization() async {
        self.photoAccessLevel = await photoLibraryService.currentAuthorizationStatus()
    }

    public func requestPhotoAccess() async {
        self.photoAccessLevel = await photoLibraryService.requestAuthorization()
        if self.photoAccessLevel.isAccessible {
            await scanPhotos(computeHashes: true)
        }
    }

    public func scanPhotos(computeHashes: Bool = true) async {
        guard photoAccessLevel.isAccessible else { return }

        isAnalyzing = true
        statusMessage = "Reading photo library metadata..."
        analysisProgress = 0.1

        var items = await photoLibraryService.fetchPhotoAssets { current, total in
            Task { @MainActor in
                AppEnvironment.shared.analysisProgress = 0.1 + (Double(current) / Double(max(1, total))) * 0.4
                AppEnvironment.shared.statusMessage = "Analyzing asset \(current) of \(total)..."
            }
        }

        if computeHashes {
            statusMessage = "Detecting duplicate images..."
            items = await photoLibraryService.generatePerceptualHashes(for: items, maxCount: 400) { current, total in
                Task { @MainActor in
                    AppEnvironment.shared.analysisProgress = 0.5 + (Double(current) / Double(max(1, total))) * 0.4
                    AppEnvironment.shared.statusMessage = "Fingerprinting image \(current) of \(total)..."
                }
            }

            self.duplicateGroups = duplicateDetectionService.clusterDuplicates(from: items)
        }

        self.photoAssets = items
        recalculateMetrics()

        isAnalyzing = false
        statusMessage = "Photo analysis completed."
        analysisProgress = 1.0
    }

    public func importAndAnalyzeURL(_ url: URL) async {
        isAnalyzing = true
        statusMessage = "Analyzing selected files: \(url.lastPathComponent)..."
        analysisProgress = 0.2

        let newItems = await documentAnalysisService.analyzeAuthorizedURL(url) { count, filename in
            Task { @MainActor in
                AppEnvironment.shared.statusMessage = "Scanning file #\(count): \(filename)"
            }
        }

        // Merge without duplicating IDs
        var current = self.analyzedFiles
        for item in newItems {
            if !current.contains(where: { $0.url.path == item.url.path }) {
                current.append(item)
            }
        }
        self.analyzedFiles = current
        historyRepository.saveAnalyzedFiles(current)

        recalculateMetrics()

        isAnalyzing = false
        statusMessage = "Import completed: \(newItems.count) files added."
        analysisProgress = 1.0
    }

    public func removeAnalyzedFile(id: UUID) {
        analyzedFiles.removeAll { $0.id == id }
        historyRepository.saveAnalyzedFiles(analyzedFiles)
        recalculateMetrics()
    }

    // MARK: - Safe Cleanup Execution

    public func executeCleanup(plan: CleanupExecutionPlan) async -> CleanupExecutionResult {
        let result = await safeCleanupService.executeCleanup(plan: plan)

        if result.wasSuccessful {
            // Update local collections
            if !plan.fileURLsToDelete.isEmpty {
                let deletedPaths = Set(plan.fileURLsToDelete.map(\.path))
                analyzedFiles.removeAll { deletedPaths.contains($0.url.path) }
                historyRepository.saveAnalyzedFiles(analyzedFiles)
            }

            if !plan.photoIdentifiersToDelete.isEmpty {
                let deletedPhotoIds = Set(plan.photoIdentifiersToDelete)
                photoAssets.removeAll { deletedPhotoIds.contains($0.id) }
                // Recompute duplicate clusters
                duplicateGroups = duplicateDetectionService.clusterDuplicates(from: photoAssets)
            }

            // Create audit record
            let record = CleanupRecord(
                itemCount: result.itemsRemoved,
                bytesFreed: result.bytesFreed,
                category: result.category,
                summary: "Cleaned \(result.itemsRemoved) items from \(result.category.rawValue)"
            )
            historyRepository.recordCleanup(record)
            self.cleanupHistory = historyRepository.loadCleanupHistory()

            recalculateMetrics()
        }

        return result
    }

    // MARK: - Diagnostic & Metric Recalculation

    public func recalculateMetrics() {
        let photoBytes = photoAssets.reduce(0) { $0 + $1.estimatedSizeBytes }
        let userFilesBytes = analyzedFiles.reduce(0) { $0 + $1.size }
        let totalAnalyzed = photoBytes + userFilesBytes

        // Category breakdown
        var breakdown: [StorageCategory: Int64] = [:]
        for cat in StorageCategory.allCases {
            breakdown[cat] = 0
        }

        for photo in photoAssets {
            if photo.mediaType == .video {
                breakdown[.videos, default: 0] += photo.estimatedSizeBytes
            } else {
                breakdown[.photos, default: 0] += photo.estimatedSizeBytes
            }
        }

        for file in analyzedFiles {
            breakdown[file.category, default: 0] += file.size
        }

        let duplicateCandidateBytes = duplicateGroups.reduce(0) { $0 + $1.potentialSavingsBytes }
        let largeFileBytes = analyzedFiles.filter { $0.size >= 100_000_000 }.reduce(0) { $0 + $1.size }
        let oldFileBytes = analyzedFiles.filter { $0.effectiveDate.isOlderThan(days: 180) }.reduce(0) { $0 + $1.size }

        self.analyzedSummary = AnalyzedStorageSummary(
            totalAnalyzedBytes: totalAnalyzed,
            photoLibraryBytes: photoBytes,
            photoAssetCount: photoAssets.count,
            userFilesBytes: userFilesBytes,
            userFileCount: analyzedFiles.count,
            duplicateCandidateBytes: duplicateCandidateBytes,
            largeFileBytes: largeFileBytes,
            oldFileBytes: oldFileBytes,
            categoryBreakdown: breakdown
        )

        // Evaluate Diagnostic Engine
        self.findings = diagnosticEngine.evaluate(
            photos: photoAssets,
            files: analyzedFiles,
            duplicates: duplicateGroups
        )

        // Calculate Storage Score
        let archiveBytes = breakdown[.archives] ?? 0
        let archiveCount = analyzedFiles.filter { $0.category == .archives }.count
        let largeFileCount = analyzedFiles.filter { $0.size >= 100_000_000 }.count
        let oldFileCount = analyzedFiles.filter { $0.effectiveDate.isOlderThan(days: 180) }.count
        let duplicatePhotoCount = duplicateGroups.reduce(0) { $0 + $1.items.count }

        self.scoreResult = StorageScoreCalculator.calculate(
            analyzedBytes: totalAnalyzed,
            duplicateBytes: duplicateCandidateBytes,
            duplicateCount: duplicatePhotoCount,
            largeFileBytes: largeFileBytes,
            largeFileCount: largeFileCount,
            oldFileBytes: oldFileBytes,
            oldFileCount: oldFileCount,
            archiveBytes: archiveBytes,
            archiveCount: archiveCount,
            recentCleanupsCount: cleanupHistory.count
        )

        // Snapshot recording if analyzed > 0
        if totalAnalyzed > 0 {
            let snapshot = StorageSnapshot(
                deviceTotalBytes: deviceStorage.totalCapacityBytes,
                deviceAvailableBytes: deviceStorage.availableCapacityBytes,
                analyzedBytes: totalAnalyzed,
                analyzedItemCount: analyzedFiles.count + photoAssets.count,
                duplicateCandidateBytes: duplicateCandidateBytes,
                largeFileBytes: largeFileBytes,
                healthScore: scoreResult.score
            )
            historyRepository.saveSnapshot(snapshot)
            self.snapshots = historyRepository.loadSnapshots()
        }
    }

    public func resetAllData() {
        historyRepository.clearAllStoredData()
        analyzedFiles = []
        photoAssets = []
        duplicateGroups = []
        findings = []
        snapshots = []
        cleanupHistory = []
        recalculateMetrics()
    }
}
