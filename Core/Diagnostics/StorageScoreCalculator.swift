//
//  StorageScoreCalculator.swift
//  Storage Detective
//
//  Calculates an explainable Storage Detective Health Score (0-100)
//  strictly from legitimately analyzed data.
//

import Foundation

public struct ScoreFactor: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let title: String
    public let detail: String
    public let impact: Int // negative deduction or positive bonus
    public let isPositive: Bool

    public init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        impact: Int,
        isPositive: Bool = false
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.impact = impact
        self.isPositive = isPositive
    }
}

public struct StorageScoreResult: Equatable, Sendable {
    public let score: Int
    public let factors: [ScoreFactor]
    public let explanation: String

    public init(score: Int, factors: [ScoreFactor], explanation: String) {
        self.score = max(0, min(100, score))
        self.factors = factors
        self.explanation = explanation
    }

    public var statusTitle: String {
        switch score {
        case 85...100: return "Optimal"
        case 70...84: return "Good"
        case 50...69: return "Fair"
        default: return "Needs Attention"
        }
    }
}

public struct StorageScoreCalculator {
    /// Evaluates analyzed metrics and produces a transparent, deterministic score (0-100)
    public static func calculate(
        analyzedBytes: Int64,
        duplicateBytes: Int64,
        duplicateCount: Int,
        largeFileBytes: Int64,
        largeFileCount: Int,
        oldFileBytes: Int64,
        oldFileCount: Int,
        archiveBytes: Int64,
        archiveCount: Int,
        recentCleanupsCount: Int
    ) -> StorageScoreResult {
        var baseScore = 100
        var factors: [ScoreFactor] = []

        // If no data has been analyzed yet
        if analyzedBytes == 0 {
            return StorageScoreResult(
                score: 100,
                factors: [
                    ScoreFactor(
                        title: "Analysis Ready",
                        detail: "Authorize Photos or select folders to begin storage health scoring.",
                        impact: 0,
                        isPositive: true
                    )
                ],
                explanation: "Your score is based only on data Storage Detective was able to analyze."
            )
        }

        // Factor 1: Duplicate photos deduction
        if duplicateBytes > 0 {
            let deduction: Int
            if duplicateBytes > 1_000_000_000 { // > 1 GB
                deduction = 18
            } else if duplicateBytes > 500_000_000 { // > 500 MB
                deduction = 12
            } else if duplicateBytes > 100_000_000 { // > 100 MB
                deduction = 6
            } else {
                deduction = 3
            }
            baseScore -= deduction
            factors.append(
                ScoreFactor(
                    title: "Duplicate Media",
                    detail: "\(duplicateCount) duplicate items detected (\(ByteFormatter.string(fromByteCount: duplicateBytes)))",
                    impact: -deduction,
                    isPositive: false
                )
            )
        }

        // Factor 2: Large files deduction (>100MB)
        if largeFileBytes > 0 {
            let deduction: Int
            if largeFileBytes > 5_000_000_000 { // > 5 GB
                deduction = 20
            } else if largeFileBytes > 2_000_000_000 { // > 2 GB
                deduction = 14
            } else if largeFileBytes > 500_000_000 { // > 500 MB
                deduction = 8
            } else {
                deduction = 4
            }
            baseScore -= deduction
            factors.append(
                ScoreFactor(
                    title: "Large Files",
                    detail: "\(largeFileCount) large files identified (\(ByteFormatter.string(fromByteCount: largeFileBytes)))",
                    impact: -deduction,
                    isPositive: false
                )
            )
        }

        // Factor 3: Old files deduction (>180 days)
        if oldFileBytes > 0 {
            let deduction: Int
            if oldFileBytes > 3_000_000_000 {
                deduction = 12
            } else if oldFileBytes > 1_000_000_000 {
                deduction = 8
            } else {
                deduction = 4
            }
            baseScore -= deduction
            factors.append(
                ScoreFactor(
                    title: "Old Files",
                    detail: "\(oldFileCount) items older than 180 days (\(ByteFormatter.string(fromByteCount: oldFileBytes)))",
                    impact: -deduction,
                    isPositive: false
                )
            )
        }

        // Factor 4: Archive files deduction
        if archiveBytes > 500_000_000 {
            let deduction = 6
            baseScore -= deduction
            factors.append(
                ScoreFactor(
                    title: "Compressed Archives",
                    detail: "\(archiveCount) ZIP/RAR/TAR archives occupying \(ByteFormatter.string(fromByteCount: archiveBytes))",
                    impact: -deduction,
                    isPositive: false
                )
            )
        }

        // Factor 5: Bonus for active maintenance / recent cleanups
        if recentCleanupsCount > 0 {
            let bonus = min(10, recentCleanupsCount * 3)
            baseScore += bonus
            factors.append(
                ScoreFactor(
                    title: "Recent Cleanup",
                    detail: "Completed \(recentCleanupsCount) authorized cleanup actions",
                    impact: bonus,
                    isPositive: true
                )
            )
        }

        let finalScore = max(10, min(100, baseScore))

        return StorageScoreResult(
            score: finalScore,
            factors: factors,
            explanation: "Your score is based only on data Storage Detective was able to analyze."
        )
    }
}
