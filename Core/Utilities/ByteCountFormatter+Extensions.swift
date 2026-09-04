//
//  ByteCountFormatter+Extensions.swift
//  Storage Detective
//
//  Standardized byte count and percentage formatters.
//

import Foundation

public enum ByteFormatter {
    private static let standardFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter
    }()

    private static let preciseFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useBytes, .useKB, .useMB, .useGB, .useTB]
        formatter.countStyle = .file
        formatter.includesUnit = true
        formatter.isAdaptive = false
        return formatter
    }()

    /// Formats bytes into human-readable string (e.g., "12.4 GB", "540 MB", "0 bytes")
    public static func string(fromByteCount byteCount: Int64) -> String {
        guard byteCount > 0 else { return "0 B" }
        return standardFormatter.string(fromByteCount: byteCount)
    }

    /// Returns a tuple of (valueString, unitString) for custom UI layouts
    public static func splitValueAndUnit(fromByteCount byteCount: Int64) -> (value: String, unit: String) {
        guard byteCount > 0 else { return ("0", "B") }
        let fullString = standardFormatter.string(fromByteCount: byteCount)
        let parts = fullString.split(separator: " ")
        if parts.count >= 2 {
            return (String(parts[0]), String(parts[1]))
        }
        return (fullString, "")
    }

    /// Formats a percentage (0.0 ... 1.0) into "X%" or "X.X%"
    public static func formatPercentage(_ fraction: Double, decimalPlaces: Int = 1) -> String {
        let clamped = max(0.0, min(1.0, fraction))
        let percentage = clamped * 100.0
        if decimalPlaces == 0 {
            return String(format: "%.0f%%", percentage)
        }
        return String(format: "%.\(decimalPlaces)f%%", percentage)
    }
}

public extension Int64 {
    var formattedBytes: String {
        ByteFormatter.string(fromByteCount: self)
    }
}
