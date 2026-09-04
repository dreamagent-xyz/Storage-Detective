//
//  FilterOptions.swift
//  Storage Detective
//
//  Filter definitions for file sizes, dates, and sorting.
//

import Foundation

public enum SizeFilter: String, CaseIterable, Identifiable {
    case all = "All Sizes"
    case tiny = "< 1 MB"
    case small = "1 – 10 MB"
    case medium = "10 – 100 MB"
    case large = "100 – 500 MB"
    case huge = "> 500 MB"
    case massive = "> 1 GB"

    public var id: String { rawValue }

    public func matches(bytes: Int64) -> Bool {
        switch self {
        case .all:
            return true
        case .tiny:
            return bytes < 1_000_000
        case .small:
            return bytes >= 1_000_000 && bytes < 10_000_000
        case .medium:
            return bytes >= 10_000_000 && bytes < 100_000_000
        case .large:
            return bytes >= 100_000_000 && bytes < 500_000_000
        case .huge:
            return bytes >= 500_000_000
        case .massive:
            return bytes >= 1_000_000_000
        }
    }
}

public enum AgeFilter: String, CaseIterable, Identifiable {
    case all = "All Time"
    case olderThan30Days = "> 30 Days"
    case olderThan90Days = "> 90 Days"
    case olderThan180Days = "> 180 Days"
    case olderThan1Year = "> 1 Year"

    public var id: String { rawValue }

    public var minimumDays: Int {
        switch self {
        case .all: return 0
        case .olderThan30Days: return 30
        case .olderThan90Days: return 90
        case .olderThan180Days: return 180
        case .olderThan1Year: return 365
        }
    }

    public func matches(date: Date?) -> Bool {
        guard let date = date else { return false }
        switch self {
        case .all:
            return true
        case .olderThan30Days:
            return date.isOlderThan(days: 30)
        case .olderThan90Days:
            return date.isOlderThan(days: 90)
        case .olderThan180Days:
            return date.isOlderThan(days: 180)
        case .olderThan1Year:
            return date.isOlderThan(days: 365)
        }
    }
}

public enum SortOrderOption: String, CaseIterable, Identifiable {
    case largestFirst = "Largest First"
    case smallestFirst = "Smallest First"
    case newestFirst = "Newest First"
    case oldestFirst = "Oldest First"
    case nameAscending = "Name (A-Z)"

    public var id: String { rawValue }
}
