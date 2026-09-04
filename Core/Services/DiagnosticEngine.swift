//
//  DiagnosticEngine.swift
//  Storage Detective
//
//  Independent diagnostic engine producing transparent, actionable findings
//  from user-authorized storage measurements.
//

import Foundation
import os

public struct DiagnosticEngine: Sendable {
    public static let shared = DiagnosticEngine()

    public init() {}

    /// Analyzes gathered file and photo data to yield deterministic recommendations
    public func evaluate(
        photos: [PhotoAssetItem],
        files: [AnalyzedFileItem],
        duplicates: [DuplicateGroup]
    ) -> [DiagnosticFinding] {
        var findings: [DiagnosticFinding] = []

        // 1. Large Videos Finding (> 500 MB)
        let largeVideos = photos.filter { $0.mediaType == .video && $0.estimatedSizeBytes >= 500_000_000 }
        if !largeVideos.isEmpty {
            let totalLargeVideoBytes = largeVideos.reduce(0) { $0 + $1.estimatedSizeBytes }
            findings.append(
                DiagnosticFinding(
                    title: "Large Videos Identified",
                    evidence: "\(largeVideos.count) videos exceed 500 MB (\(ByteFormatter.string(fromByteCount: totalLargeVideoBytes)))",
                    severity: totalLargeVideoBytes > 3_000_000_000 ? .high : .medium,
                    potentialSavingsBytes: totalLargeVideoBytes,
                    recommendation: "Review long or high-bitrate videos. Consider trimming or keeping only essential clips.",
                    actionType: .reviewVideos,
                    itemCount: largeVideos.count
                )
            )
        }

        // 2. Duplicate Media Finding
        if !duplicates.isEmpty {
            let totalDuplicateSavings = duplicates.reduce(0) { $0 + $1.potentialSavingsBytes }
            let totalDuplicateItems = duplicates.reduce(0) { $0 + $1.items.count }
            findings.append(
                DiagnosticFinding(
                    title: "Duplicate & Similar Photos",
                    evidence: "\(duplicates.count) duplicate groups containing \(totalDuplicateItems) photos (\(ByteFormatter.string(fromByteCount: totalDuplicateSavings)) potential savings)",
                    severity: totalDuplicateSavings > 1_000_000_000 ? .high : .medium,
                    potentialSavingsBytes: totalDuplicateSavings,
                    recommendation: "Review duplicate groups. Storage Detective suggests the highest quality photo to keep, but never deletes without your explicit choice.",
                    actionType: .reviewDuplicates,
                    itemCount: totalDuplicateItems
                )
            )
        }

        // 3. Screenshots Finding (> 30 days old)
        let oldScreenshots = photos.filter {
            $0.isScreenshot && ($0.creationDate?.isOlderThan(days: 30) ?? false)
        }
        if oldScreenshots.count >= 5 {
            let screenshotBytes = oldScreenshots.reduce(0) { $0 + $1.estimatedSizeBytes }
            findings.append(
                DiagnosticFinding(
                    title: "Accumulated Screenshots",
                    evidence: "\(oldScreenshots.count) screenshots older than 30 days (\(ByteFormatter.string(fromByteCount: screenshotBytes)))",
                    severity: .low,
                    potentialSavingsBytes: screenshotBytes,
                    recommendation: "Screenshots are often transient. Review and clean up old one-time captures.",
                    actionType: .reviewScreenshots,
                    itemCount: oldScreenshots.count
                )
            )
        }

        // 4. Large User Files (> 100 MB)
        let largeFiles = files.filter { $0.size >= 100_000_000 }
        if !largeFiles.isEmpty {
            let totalLargeFileBytes = largeFiles.reduce(0) { $0 + $1.size }
            findings.append(
                DiagnosticFinding(
                    title: "Substantial User Files",
                    evidence: "\(largeFiles.count) files larger than 100 MB in authorized folders (\(ByteFormatter.string(fromByteCount: totalLargeFileBytes)))",
                    severity: totalLargeFileBytes > 2_000_000_000 ? .high : .medium,
                    potentialSavingsBytes: totalLargeFileBytes,
                    recommendation: "Review large downloaded or stored files and delete obsolete installers or media.",
                    actionType: .reviewLargeFiles,
                    itemCount: largeFiles.count
                )
            )
        }

        // 5. Old Files (> 180 days)
        let oldFiles = files.filter { $0.effectiveDate.isOlderThan(days: 180) }
        if oldFiles.count >= 10 {
            let oldFileBytes = oldFiles.reduce(0) { $0 + $1.size }
            findings.append(
                DiagnosticFinding(
                    title: "Dormant Files",
                    evidence: "\(oldFiles.count) files haven't been modified in over 6 months (\(ByteFormatter.string(fromByteCount: oldFileBytes)))",
                    severity: .low,
                    potentialSavingsBytes: oldFileBytes,
                    recommendation: "Check whether these older documents are still needed locally.",
                    actionType: .reviewOldFiles,
                    itemCount: oldFiles.count
                )
            )
        }

        // 6. Large Archives
        let archives = files.filter { $0.category == .archives && $0.size >= 50_000_000 }
        if !archives.isEmpty {
            let archiveBytes = archives.reduce(0) { $0 + $1.size }
            findings.append(
                DiagnosticFinding(
                    title: "Large Compressed Archives",
                    evidence: "\(archives.count) ZIP or compressed archive files (\(ByteFormatter.string(fromByteCount: archiveBytes)))",
                    severity: .low,
                    potentialSavingsBytes: archiveBytes,
                    recommendation: "Archives may contain already-extracted contents. Check if you can delete the archive container.",
                    actionType: .reviewArchives,
                    itemCount: archives.count
                )
            )
        }

        return findings.sorted { $0.severity > $1.severity }
    }
}
