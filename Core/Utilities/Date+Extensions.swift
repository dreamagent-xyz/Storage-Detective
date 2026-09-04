//
//  Date+Extensions.swift
//  Storage Detective
//
//  Date helpers for age filtering, grouping, and human-readable time intervals.
//

import Foundation

public extension Date {
    /// Days elapsed from this date to the current moment
    var daysAgo: Int {
        Calendar.current.dateComponents([.day], from: self, to: Date()).day ?? 0
    }

    /// True if file/asset is older than the given number of days
    func isOlderThan(days: Int) -> Bool {
        return daysAgo >= days
    }

    /// User-friendly relative date or formatted string
    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    var mediumDateTime: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: self)
    }
}
