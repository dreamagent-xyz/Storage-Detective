//
//  CleanupRecord.swift
//  Storage Detective
//
//  Persistent audit record tracking completed user-authorized cleanups.
//

import Foundation

public struct CleanupRecord: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let timestamp: Date
    public let itemCount: Int
    public let bytesFreed: Int64
    public let category: StorageCategory
    public let summary: String

    public init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        itemCount: Int,
        bytesFreed: Int64,
        category: StorageCategory,
        summary: String
    ) {
        self.id = id
        self.timestamp = timestamp
        self.itemCount = itemCount
        self.bytesFreed = bytesFreed
        self.category = category
        self.summary = summary
    }

    public var formattedBytes: String {
        ByteFormatter.string(fromByteCount: bytesFreed)
    }

    public var formattedDate: String {
        timestamp.mediumDateTime
    }
}
