//
//  PhotoAssetItem.swift
//  Storage Detective
//
//  Lightweight metadata container for PhotoKit assets with zero unnecessary full-image memory caching.
//

import Foundation

public enum PhotoMediaType: String, Codable, Sendable {
    case image = "Image"
    case video = "Video"
    case audio = "Audio"
    case unknown = "Unknown"
}

public struct PhotoAssetItem: Identifiable, Hashable, Codable, Sendable {
    public let id: String // PHAsset.localIdentifier
    public let filename: String
    public let mediaType: PhotoMediaType
    public let pixelWidth: Int
    public let pixelHeight: Int
    public let creationDate: Date?
    public let duration: TimeInterval
    public let estimatedSizeBytes: Int64
    public let isScreenshot: Bool
    public let isScreenRecording: Bool
    public let isFavorite: Bool
    public var perceptualHash: String?

    public init(
        id: String,
        filename: String,
        mediaType: PhotoMediaType,
        pixelWidth: Int = 0,
        pixelHeight: Int = 0,
        creationDate: Date? = nil,
        duration: TimeInterval = 0,
        estimatedSizeBytes: Int64 = 0,
        isScreenshot: Bool = false,
        isScreenRecording: Bool = false,
        isFavorite: Bool = false,
        perceptualHash: String? = nil
    ) {
        self.id = id
        self.filename = filename
        self.mediaType = mediaType
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.creationDate = creationDate
        self.duration = duration
        self.estimatedSizeBytes = estimatedSizeBytes
        self.isScreenshot = isScreenshot
        self.isScreenRecording = isScreenRecording
        self.isFavorite = isFavorite
        self.perceptualHash = perceptualHash
    }

    public var formattedSize: String {
        ByteFormatter.string(fromByteCount: estimatedSizeBytes)
    }

    public var formattedDuration: String {
        guard duration > 0 else { return "" }
        let totalSeconds = Int(duration.rounded())
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        if minutes >= 60 {
            let hours = minutes / 60
            let remMinutes = minutes % 60
            return String(format: "%d:%02d:%02d", hours, remMinutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    public var resolutionString: String {
        guard pixelWidth > 0 && pixelHeight > 0 else { return "" }
        return "\(pixelWidth) × \(pixelHeight)"
    }
}
