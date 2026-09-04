//
//  PhotoLibraryService.swift
//  Storage Detective
//
//  PhotoKit integration for legitimate media storage analysis and authorized cleanup.
//

import Foundation
import Photos
import UIKit
import os

public enum PhotoAccessLevel: String, Sendable {
    case notDetermined = "Not Determined"
    case restricted = "Restricted"
    case denied = "Denied"
    case authorized = "Full Access"
    case limited = "Limited Access"

    public var isAccessible: Bool {
        self == .authorized || self == .limited
    }
}

public actor PhotoLibraryService {
    public static let shared = PhotoLibraryService()

    private let imageManager = PHCachingImageManager()

    public init() {}

    /// Current photo authorization status
    public func currentAuthorizationStatus() -> PhotoAccessLevel {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .notDetermined: return .notDetermined
        case .restricted: return .restricted
        case .denied: return .denied
        case .authorized: return .authorized
        case .limited: return .limited
        @unknown default: return .notDetermined
        }
    }

    /// Requests user authorization for Photos
    public func requestAuthorization() async -> PhotoAccessLevel {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        switch status {
        case .authorized: return .authorized
        case .limited: return .limited
        case .denied: return .denied
        case .restricted: return .restricted
        case .notDetermined: return .notDetermined
        @unknown default: return .notDetermined
        }
    }

    /// Fetches all accessible assets with lightweight metadata
    public func fetchPhotoAssets(
        progressHandler: (@Sendable (Int, Int) -> Void)? = nil
    ) async -> [PhotoAssetItem] {
        let status = currentAuthorizationStatus()
        guard status.isAccessible else {
            Logger.photos.warning("Cannot fetch photos: Authorization is \(status.rawValue)")
            return []
        }

        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let fetchResult = PHAsset.fetchAssets(with: fetchOptions)
        let totalCount = fetchResult.count

        Logger.photos.info("Fetching metadata for \(totalCount) photo/video assets...")

        var items: [PhotoAssetItem] = []
        items.reserveCapacity(totalCount)

        for i in 0..<totalCount {
            let asset = fetchResult.object(at: i)

            let mediaType: PhotoMediaType
            switch asset.mediaType {
            case .image: mediaType = .image
            case .video: mediaType = .video
            case .audio: mediaType = .audio
            default: mediaType = .unknown
            }

            let isScreenshot = asset.mediaSubtypes.contains(.photoScreenshot)
            let isScreenRecording: Bool
            if #available(iOS 15.0, *) {
                isScreenRecording = asset.mediaSubtypes.contains(.videoScreenRecording)
            } else {
                isScreenRecording = false
            }

            let filename = asset.value(forKey: "filename") as? String ?? "Asset_\(i)"

            // Query resource size without loading pixel buffer into memory
            let resources = PHAssetResource.assetResources(for: asset)
            let estimatedBytes: Int64 = resources.compactMap { res in
                (res.value(forKey: "fileSize") as? NSNumber)?.int64Value
            }.reduce(0, +)

            let item = PhotoAssetItem(
                id: asset.localIdentifier,
                filename: filename,
                mediaType: mediaType,
                pixelWidth: asset.pixelWidth,
                pixelHeight: asset.pixelHeight,
                creationDate: asset.creationDate,
                duration: asset.duration,
                estimatedSizeBytes: estimatedBytes > 0 ? estimatedBytes : Int64(asset.pixelWidth * asset.pixelHeight / 4),
                isScreenshot: isScreenshot,
                isScreenRecording: isScreenRecording,
                isFavorite: asset.isFavorite
            )
            items.append(item)

            if i % 100 == 0 || i == totalCount - 1 {
                progressHandler?(i + 1, totalCount)
            }
        }

        Logger.photos.info("Successfully loaded metadata for \(items.count) items.")
        return items
    }

    /// Computes perceptual hashes on a set of image assets using thumbnail generation
    public func generatePerceptualHashes(
        for assets: [PhotoAssetItem],
        maxCount: Int = 500,
        progressHandler: (@Sendable (Int, Int) -> Void)? = nil
    ) async -> [PhotoAssetItem] {
        let imageAssets = assets.filter { $0.mediaType == .image }.prefix(maxCount)
        let hashService = PerceptualHashService.shared
        var updatedAssets = assets
        var idToIndex: [String: Int] = [:]
        for (idx, item) in updatedAssets.enumerated() {
            idToIndex[item.id] = idx
        }

        let targetSize = CGSize(width: 80, height: 80)
        let requestOptions = PHImageRequestOptions()
        requestOptions.isSynchronous = false
        requestOptions.deliveryMode = .fastFormat
        requestOptions.resizeMode = .fast
        requestOptions.isNetworkAccessAllowed = false

        var processed = 0
        let total = imageAssets.count

        for item in imageAssets {
            let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [item.id], options: nil)
            guard let asset = fetchResult.firstObject else { continue }

            await withCheckedContinuation { continuation in
                imageManager.requestImage(
                    for: asset,
                    targetSize: targetSize,
                    contentMode: .aspectFill,
                    options: requestOptions
                ) { image, _ in
                    if let image = image, let hash = hashService.computeDHash(for: image) {
                        if let index = idToIndex[item.id] {
                            updatedAssets[index].perceptualHash = hash
                        }
                    }
                    continuation.resume()
                }
            }

            processed += 1
            if processed % 20 == 0 || processed == total {
                progressHandler?(processed, total)
            }
        }

        return updatedAssets
    }

    /// Safely deletes photos using Apple's official PHPhotoLibrary deletion request.
    /// Triggers iOS's native confirmation dialog.
    public func deleteAssets(withLocalIdentifiers identifiers: [String]) async throws -> Bool {
        guard !identifiers.isEmpty else { return false }

        return try await withCheckedThrowingContinuation { continuation in
            PHPhotoLibrary.shared().performChanges({
                let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
                PHAssetChangeRequest.deleteAssets(fetchResult)
            }, completionHandler: { success, error in
                if let error = error {
                    Logger.cleanup.error("Deletion failed with error: \(error.localizedDescription)")
                    continuation.resume(throwing: error)
                } else {
                    Logger.cleanup.info("Deletion completed successfully for \(identifiers.count) assets.")
                    continuation.resume(returning: success)
                }
            })
        }
    }
}
