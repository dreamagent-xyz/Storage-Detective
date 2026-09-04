//
//  Logger+App.swift
//  Storage Detective
//
//  Unified OSLog logger instances for privacy-safe local diagnostics.
//

import Foundation
import os

public extension Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.storagedetective.app"

    static let general = Logger(subsystem: subsystem, category: "general")
    static let storage = Logger(subsystem: subsystem, category: "storage")
    static let photos = Logger(subsystem: subsystem, category: "photos")
    static let files = Logger(subsystem: subsystem, category: "files")
    static let duplicates = Logger(subsystem: subsystem, category: "duplicates")
    static let cleanup = Logger(subsystem: subsystem, category: "cleanup")
    static let diagnostics = Logger(subsystem: subsystem, category: "diagnostics")
    static let security = Logger(subsystem: subsystem, category: "security")
}
