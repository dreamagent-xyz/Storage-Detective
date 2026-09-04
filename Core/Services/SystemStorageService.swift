//
//  SystemStorageService.swift
//  Storage Detective
//
//  Queries legitimate device-wide hardware capacity and free space
//  using Apple's public Foundation APIs. Never fabricates values.
//

import Foundation
import os

public protocol SystemStorageServiceProtocol: Sendable {
    func fetchDeviceStorage() async -> DeviceStorageInfo
}

public final class SystemStorageService: SystemStorageServiceProtocol {
    public static let shared = SystemStorageService()

    public init() {}

    public func fetchDeviceStorage() async -> DeviceStorageInfo {
        let homeURL = URL(fileURLWithPath: NSHomeDirectory())

        // Method 1: Query modern URLResourceValues (iOS 11+)
        do {
            let values = try homeURL.resourceValues(forKeys: [
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey,
                .volumeAvailableCapacityForOpportunisticUsageKey
            ])

            let total = Int64(values.volumeTotalCapacity ?? 0)
            let availableImportant = values.volumeAvailableCapacityForImportantUsage ?? 0
            let availableStandard = Int64(values.volumeAvailableCapacity ?? 0)
            let opportunistic = values.volumeAvailableCapacityForOpportunisticUsage ?? 0

            // Prefer important usage capacity if non-zero, fallback to standard available
            let available = availableImportant > 0 ? availableImportant : availableStandard

            if total > 0 && available > 0 {
                Logger.storage.info("Device storage fetched via URLResourceValues: Total \(total), Available \(available)")
                return DeviceStorageInfo(
                    totalCapacityBytes: total,
                    availableCapacityBytes: available,
                    opportunisticAvailableBytes: opportunistic
                )
            }
        } catch {
            Logger.storage.error("Failed to query URLResourceValues: \(error.localizedDescription)")
        }

        // Method 2: Fallback to FileManager filesystem attributes
        do {
            let attributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory())
            let total = (attributes[.systemSize] as? NSNumber)?.int64Value ?? 0
            let free = (attributes[.systemFreeSize] as? NSNumber)?.int64Value ?? 0

            Logger.storage.info("Device storage fetched via attributesOfFileSystem: Total \(total), Free \(free)")
            return DeviceStorageInfo(
                totalCapacityBytes: total,
                availableCapacityBytes: free
            )
        } catch {
            Logger.storage.error("Failed to query attributesOfFileSystem: \(error.localizedDescription)")
            return DeviceStorageInfo(totalCapacityBytes: 0, availableCapacityBytes: 0)
        }
    }
}
