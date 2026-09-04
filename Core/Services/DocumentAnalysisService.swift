//
//  DocumentAnalysisService.swift
//  Storage Detective
//
//  Safely analyzes user-authorized documents and folders using security-scoped resource URLs.
//

import Foundation
import UniformTypeIdentifiers
import os

public actor DocumentAnalysisService {
    public static let shared = DocumentAnalysisService()

    public init() {}

    /// Analyzes a security-scoped URL (either a directory or a single file)
    public func analyzeAuthorizedURL(
        _ url: URL,
        progressHandler: (@Sendable (Int, String) -> Void)? = nil
    ) async -> [AnalyzedFileItem] {
        let isSecurityScoped = url.startAccessingSecurityScopedResource()
        defer {
            if isSecurityScoped {
                url.stopAccessingSecurityScopedResource()
            }
        }

        var isDir: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else {
            Logger.files.warning("File does not exist at authorized path: \(url.path)")
            return []
        }

        if !isDir.boolValue {
            // Single file analysis
            if let singleItem = analyzeSingleFile(at: url, relativeTo: url.deletingLastPathComponent()) {
                return [singleItem]
            }
            return []
        }

        // Directory traversal
        Logger.files.info("Starting analysis of folder: \(url.lastPathComponent)")
        var items: [AnalyzedFileItem] = []
        let resourceKeys: Set<URLResourceKey> = [
            .fileSizeKey,
            .contentModificationDateKey,
            .creationDateKey,
            .isDirectoryKey,
            .contentTypeKey,
            .isRegularFileKey
        ]

        guard let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else {
            Logger.files.error("Failed to create directory enumerator for \(url.path)")
            return []
        }

        var scannedCount = 0

        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: resourceKeys)

                guard resourceValues.isRegularFile == true else {
                    continue
                }

                let fileSize = Int64(resourceValues.fileSize ?? 0)
                let modDate = resourceValues.contentModificationDate
                let createDate = resourceValues.creationDate
                let utType = resourceValues.contentType ?? UTType.data
                let category = FileTypeClassifier.category(for: utType)
                let relativePath = fileURL.path.replacingOccurrences(of: url.path, with: "")

                let item = AnalyzedFileItem(
                    name: fileURL.lastPathComponent,
                    url: fileURL,
                    size: fileSize,
                    category: category,
                    contentTypeIdentifier: utType.identifier,
                    creationDate: createDate,
                    modificationDate: modDate,
                    isDirectory: false,
                    relativePath: relativePath
                )
                items.append(item)
                scannedCount += 1

                if scannedCount % 50 == 0 {
                    progressHandler?(scannedCount, fileURL.lastPathComponent)
                }
            } catch {
                Logger.files.warning("Failed to read metadata for \(fileURL.lastPathComponent): \(error.localizedDescription)")
            }
        }

        Logger.files.info("Folder analysis completed: \(items.count) files analyzed.")
        return items
    }

    private func analyzeSingleFile(at fileURL: URL, relativeTo baseURL: URL) -> AnalyzedFileItem? {
        do {
            let resourceValues = try fileURL.resourceValues(forKeys: [
                .fileSizeKey,
                .contentModificationDateKey,
                .creationDateKey,
                .contentTypeKey
            ])

            let fileSize = Int64(resourceValues.fileSize ?? 0)
            let modDate = resourceValues.contentModificationDate
            let createDate = resourceValues.creationDate
            let utType = resourceValues.contentType ?? UTType.data
            let category = FileTypeClassifier.category(for: utType)

            return AnalyzedFileItem(
                name: fileURL.lastPathComponent,
                url: fileURL,
                size: fileSize,
                category: category,
                contentTypeIdentifier: utType.identifier,
                creationDate: createDate,
                modificationDate: modDate,
                isDirectory: false,
                relativePath: fileURL.lastPathComponent
            )
        } catch {
            Logger.files.error("Error analyzing file \(fileURL.lastPathComponent): \(error.localizedDescription)")
            return nil
        }
    }
}
