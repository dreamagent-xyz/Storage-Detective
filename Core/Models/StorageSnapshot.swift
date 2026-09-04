//
//  StorageSnapshot.swift
//  Storage Detective
//
//  Point-in-time snapshot of legitimately analyzed storage metrics and device status.
//

import Foundation

public struct StorageSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let timestamp: Date
    public let deviceTotalBytes: Int64
    public let deviceAvailableBytes: Int64
    public let analyzedBytes: Int64
    public let analyzedItemCount: Int
    public let duplicateCandidateBytes: Int64
    public let largeFileBytes: Int64
    public let healthScore: Int

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        deviceTotalBytes: Int64,
        deviceAvailableBytes: Int64,
        analyzedBytes: Int64,
        analyzedItemCount: Int,
        duplicateCandidateBytes: Int64,
        largeFileBytes: Int64,
        healthScore: Int
    ) {
        self.id = id
        self.timestamp = timestamp
        self.deviceTotalBytes = deviceTotalBytes
        self.deviceAvailableBytes = deviceAvailableBytes
        self.analyzedBytes = analyzedBytes
        self.analyzedItemCount = analyzedItemCount
        self.duplicateCandidateBytes = duplicateCandidateBytes
        self.largeFileBytes = largeFileBytes
        self.healthScore = healthScore
    }

    public var formattedAnalyzedBytes: String {
        ByteFormatter.string(fromByteCount: analyzedBytes)
    }

    public var formattedDate: String {
        timestamp.shortFormatted
    }
}
