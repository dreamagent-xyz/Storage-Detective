//
//  AnalyzedFileItem.swift
//  Storage Detective
//
//  Represents a file or directory explicitly authorized and analyzed by the user.
//

import Foundation
import UniformTypeIdentifiers

public struct AnalyzedFileItem: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let name: String
    public let url: URL
    public let size: Int64
    public let category: StorageCategory
    public let contentTypeIdentifier: String
    public let creationDate: Date?
    public let modificationDate: Date?
    public let isDirectory: Bool
    public let childCount: Int?
    public let relativePath: String

    public init(
        id: UUID = UUID(),
        name: String,
        url: URL,
        size: Int64,
        category: StorageCategory,
        contentTypeIdentifier: String = UTType.data.identifier,
        creationDate: Date? = nil,
        modificationDate: Date? = nil,
        isDirectory: Bool = false,
        childCount: Int? = nil,
        relativePath: String = ""
    ) {
        self.id = id
        self.name = name
        self.url = url
        self.size = size
        self.category = category
        self.contentTypeIdentifier = contentTypeIdentifier
        self.creationDate = creationDate
        self.modificationDate = modificationDate
        self.isDirectory = isDirectory
        self.childCount = childCount
        self.relativePath = relativePath
    }

    public var formattedSize: String {
        ByteFormatter.string(fromByteCount: size)
    }

    public var effectiveDate: Date {
        modificationDate ?? creationDate ?? Date.distantPast
    }

    public var fileExtension: String {
        (name as NSString).pathExtension.lowercased()
    }
}
