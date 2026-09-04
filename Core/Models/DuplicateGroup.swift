//
//  DuplicateGroup.swift
//  Storage Detective
//
//  Represents a cluster of duplicate or near-identical photos/videos with calculated potential savings.
//

import Foundation

public enum DuplicateConfidence: String, Codable, Sendable {
    case exact = "Exact Match"
    case high = "High Similarity"
    case moderate = "Similar Composition"
}

public struct DuplicateGroup: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let items: [PhotoAssetItem]
    public let suggestedKeeperId: String?
    public let confidence: DuplicateConfidence
    public let hammingDistance: Int

    public init(
        id: UUID = UUID(),
        items: [PhotoAssetItem],
        suggestedKeeperId: String? = nil,
        confidence: DuplicateConfidence = .high,
        hammingDistance: Int = 0
    ) {
        self.id = id
        self.items = items
        self.suggestedKeeperId = suggestedKeeperId
        self.confidence = confidence
        self.hammingDistance = hammingDistance
    }

    /// Potential bytes freed if all items except one keeper are removed
    public var potentialSavingsBytes: Int64 {
        guard items.count > 1 else { return 0 }
        let totalBytes = items.reduce(0) { $0 + $1.estimatedSizeBytes }
        let keeperBytes: Int64
        if let keeperId = suggestedKeeperId, let keeper = items.first(where: { $0.id == keeperId }) {
            keeperBytes = keeper.estimatedSizeBytes
        } else {
            keeperBytes = items.map(\.estimatedSizeBytes).max() ?? 0
        }
        return max(0, totalBytes - keeperBytes)
    }

    public var formattedSavings: String {
        ByteFormatter.string(fromByteCount: potentialSavingsBytes)
    }
}
