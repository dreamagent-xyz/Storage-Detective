//
//  AppStorageOverview.swift
//  Storage Detective
//
//  Represents the distinction between device-wide physical storage (system APIs)
//  and storage legitimately analyzed by Storage Detective.
//

import Foundation

public struct DeviceStorageInfo: Codable, Equatable, Sendable {
    public let totalCapacityBytes: Int64
    public let availableCapacityBytes: Int64
    public let opportunisticAvailableBytes: Int64
    public let usedCapacityBytes: Int64

    public init(
        totalCapacityBytes: Int64,
        availableCapacityBytes: Int64,
        opportunisticAvailableBytes: Int64 = 0
    ) {
        self.totalCapacityBytes = totalCapacityBytes
        self.availableCapacityBytes = availableCapacityBytes
        self.opportunisticAvailableBytes = opportunisticAvailableBytes
        self.usedCapacityBytes = max(0, totalCapacityBytes - availableCapacityBytes)
    }

    public var usedFraction: Double {
        guard totalCapacityBytes > 0 else { return 0.0 }
        return Double(usedCapacityBytes) / Double(totalCapacityBytes)
    }

    public var availableFraction: Double {
        guard totalCapacityBytes > 0 else { return 0.0 }
        return Double(availableCapacityBytes) / Double(totalCapacityBytes)
    }
}

public struct AnalyzedStorageSummary: Codable, Equatable, Sendable {
    public var totalAnalyzedBytes: Int64
    public var photoLibraryBytes: Int64
    public var photoAssetCount: Int
    public var userFilesBytes: Int64
    public var userFileCount: Int
    public var duplicateCandidateBytes: Int64
    public var largeFileBytes: Int64
    public var oldFileBytes: Int64
    public var categoryBreakdown: [StorageCategory: Int64]

    public init(
        totalAnalyzedBytes: Int64 = 0,
        photoLibraryBytes: Int64 = 0,
        photoAssetCount: Int = 0,
        userFilesBytes: Int64 = 0,
        userFileCount: Int = 0,
        duplicateCandidateBytes: Int64 = 0,
        largeFileBytes: Int64 = 0,
        oldFileBytes: Int64 = 0,
        categoryBreakdown: [StorageCategory: Int64] = [:]
    ) {
        self.totalAnalyzedBytes = totalAnalyzedBytes
        self.photoLibraryBytes = photoLibraryBytes
        self.photoAssetCount = photoAssetCount
        self.userFilesBytes = userFilesBytes
        self.userFileCount = userFileCount
        self.duplicateCandidateBytes = duplicateCandidateBytes
        self.largeFileBytes = largeFileBytes
        self.oldFileBytes = oldFileBytes
        self.categoryBreakdown = categoryBreakdown
    }

    public var totalItemCount: Int {
        photoAssetCount + userFileCount
    }
}
