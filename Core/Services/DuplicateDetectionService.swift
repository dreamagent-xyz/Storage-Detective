//
//  DuplicateDetectionService.swift
//  Storage Detective
//
//  Clusters photo assets by perceptual similarity and calculates potential reclaimed storage.
//

import Foundation
import os

public struct DuplicateDetectionService: Sendable {
    public static let shared = DuplicateDetectionService()

    public init() {}

    /// Groups assets with similar perceptual hashes
    /// - Parameters:
    ///   - assets: Array of PhotoAssetItem with valid 64-bit dHash strings
    ///   - maxHammingDistance: Threshold for match (e.g. 0 for exact, 4 for near-duplicates)
    public func clusterDuplicates(
        from assets: [PhotoAssetItem],
        maxHammingDistance: Int = 4
    ) -> [DuplicateGroup] {
        let hashedAssets = assets.filter { $0.perceptualHash != nil && $0.perceptualHash?.count == 16 }
        guard hashedAssets.count > 1 else { return [] }

        var visited = Set<String>()
        var groups: [DuplicateGroup] = []

        for i in 0..<hashedAssets.count {
            let primary = hashedAssets[i]
            if visited.contains(primary.id) { continue }

            guard let primaryHash = primary.perceptualHash else { continue }
            var cluster: [PhotoAssetItem] = [primary]
            var minDistanceInGroup = Int.max

            for j in (i + 1)..<hashedAssets.count {
                let candidate = hashedAssets[j]
                if visited.contains(candidate.id) { continue }
                guard let candidateHash = candidate.perceptualHash else { continue }

                let distance = PerceptualHashService.hammingDistance(primaryHash, candidateHash)
                if distance <= maxHammingDistance {
                    cluster.append(candidate)
                    visited.insert(candidate.id)
                    minDistanceInGroup = min(minDistanceInGroup, distance)
                }
            }

            if cluster.count > 1 {
                visited.insert(primary.id)

                // Pick best candidate to suggest keeping:
                // 1. Favorite, 2. Highest resolution, 3. Largest size, 4. Most recent
                let sortedForKeeper = cluster.sorted { a, b in
                    if a.isFavorite != b.isFavorite {
                        return a.isFavorite
                    }
                    let resA = a.pixelWidth * a.pixelHeight
                    let resB = b.pixelWidth * b.pixelHeight
                    if resA != resB {
                        return resA > resB
                    }
                    if a.estimatedSizeBytes != b.estimatedSizeBytes {
                        return a.estimatedSizeBytes > b.estimatedSizeBytes
                    }
                    return (a.creationDate ?? .distantPast) > (b.creationDate ?? .distantPast)
                }

                let keeperId = sortedForKeeper.first?.id
                let confidence: DuplicateConfidence
                if minDistanceInGroup == 0 {
                    confidence = .exact
                } else if minDistanceInGroup <= 3 {
                    confidence = .high
                } else {
                    confidence = .moderate
                }

                let group = DuplicateGroup(
                    items: cluster,
                    suggestedKeeperId: keeperId,
                    confidence: confidence,
                    hammingDistance: minDistanceInGroup == Int.max ? 0 : minDistanceInGroup
                )
                groups.append(group)
            }
        }

        Logger.duplicates.info("Duplicate clustering complete: found \(groups.count) groups across \(hashedAssets.count) analyzed photos.")
        return groups.sorted { $0.potentialSavingsBytes > $1.potentialSavingsBytes }
    }
}
