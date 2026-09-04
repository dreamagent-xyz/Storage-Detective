//
//  DiagnosticFinding.swift
//  Storage Detective
//
//  Structured findings emitted by the diagnostic engine to power recommendations.
//

import Foundation
import SwiftUI

public enum FindingSeverity: String, Codable, Comparable, Sendable {
    case info = "Info"
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    private var sortOrder: Int {
        switch self {
        case .info: return 0
        case .low: return 1
        case .medium: return 2
        case .high: return 3
        }
    }

    public static func < (lhs: FindingSeverity, rhs: FindingSeverity) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }

    public var color: Color {
        switch self {
        case .info: return .blue
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }

    public var systemIcon: String {
        switch self {
        case .info: return "info.circle.fill"
        case .low: return "checkmark.shield.fill"
        case .medium: return "exclamationmark.triangle.fill"
        case .high: return "flame.fill"
        }
    }
}

public enum FindingActionType: String, Codable, Sendable {
    case reviewVideos
    case reviewDuplicates
    case reviewScreenshots
    case reviewLargeFiles
    case reviewOldFiles
    case reviewArchives
}

public struct DiagnosticFinding: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let title: String
    public let evidence: String
    public let severity: FindingSeverity
    public let potentialSavingsBytes: Int64
    public let recommendation: String
    public let actionType: FindingActionType
    public let itemCount: Int

    public init(
        id: UUID = UUID(),
        title: String,
        evidence: String,
        severity: FindingSeverity,
        potentialSavingsBytes: Int64,
        recommendation: String,
        actionType: FindingActionType,
        itemCount: Int
    ) {
        self.id = id
        self.title = title
        self.evidence = evidence
        self.severity = severity
        self.potentialSavingsBytes = potentialSavingsBytes
        self.recommendation = recommendation
        self.actionType = actionType
        self.itemCount = itemCount
    }

    public var formattedSavings: String {
        ByteFormatter.string(fromByteCount: potentialSavingsBytes)
    }
}
