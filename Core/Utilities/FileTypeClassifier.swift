//
//  FileTypeClassifier.swift
//  Storage Detective
//
//  Classifies files and URLs into storage categories using UniformTypeIdentifiers.
//

import Foundation
import UniformTypeIdentifiers
import SwiftUI

public enum StorageCategory: String, CaseIterable, Identifiable, Codable {
    case photos = "Photos"
    case videos = "Videos"
    case documents = "Documents"
    case archives = "Archives"
    case audio = "Audio"
    case other = "Other"

    public var id: String { rawValue }

    public var systemImage: String {
        switch self {
        case .photos: return "photo.fill"
        case .videos: return "video.fill"
        case .documents: return "doc.text.fill"
        case .archives: return "archivebox.fill"
        case .audio: return "music.note"
        case .other: return "questionmark.folder.fill"
        }
    }

    public var color: Color {
        switch self {
        case .photos: return .blue
        case .videos: return .purple
        case .documents: return .orange
        case .archives: return .brown
        case .audio: return .pink
        case .other: return .gray
        }
    }
}

public struct FileTypeClassifier {
    /// Determines category based on file extension or UTType
    public static func category(for filename: String) -> StorageCategory {
        let ext = (filename as NSString).pathExtension.lowercased()
        guard !ext.isEmpty else { return .other }

        if let utType = UTType(filenameExtension: ext) {
            return category(for: utType)
        }

        // Fallback extension matching
        switch ext {
        case "jpg", "jpeg", "png", "heic", "heif", "gif", "tiff", "webp", "raw", "dng":
            return .photos
        case "mp4", "mov", "m4v", "avi", "mkv", "webm":
            return .videos
        case "pdf", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "txt", "rtf", "md", "csv", "json":
            return .documents
        case "zip", "rar", "7z", "tar", "gz", "bz2", "xz":
            return .archives
        case "mp3", "m4a", "wav", "flac", "aac", "ogg", "aiff":
            return .audio
        default:
            return .other
        }
    }

    /// Determines category based on UTType
    public static func category(for utType: UTType) -> StorageCategory {
        if utType.conforms(to: .image) {
            return .photos
        } else if utType.conforms(to: .movie) || utType.conforms(to: .video) {
            return .videos
        } else if utType.conforms(to: .audio) {
            return .audio
        } else if utType.conforms(to: .archive) || utType.conforms(to: .zip) {
            return .archives
        } else if utType.conforms(to: .text) || utType.conforms(to: .pdf) || utType.conforms(to: .spreadsheet) || utType.conforms(to: .presentation) {
            return .documents
        } else {
            return .other
        }
    }

    /// Returns human-readable label for a file extension (e.g. "PDF Document", "QuickTime Video")
    public static func localizedDescription(for filename: String) -> String {
        let ext = (filename as NSString).pathExtension.lowercased()
        if let utType = UTType(filenameExtension: ext), let desc = utType.localizedDescription {
            return desc
        }
        return ext.uppercased() + " File"
    }
}
