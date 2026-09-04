//
//  PhotoThumbnailView.swift
//  Storage Detective
//
//  Async thumbnail view for PhotoKit media assets with caching and video duration badges.
//

import SwiftUI
import Photos

public struct PhotoThumbnailView: View {
    public let asset: PhotoAssetItem
    public let size: CGFloat
    public let isSelected: Bool
    public let isSuggestedKeeper: Bool

    @State private var uiImage: UIImage?
    private static let imageManager = PHCachingImageManager()

    public init(
        asset: PhotoAssetItem,
        size: CGFloat = 80,
        isSelected: Bool = false,
        isSuggestedKeeper: Bool = false
    ) {
        self.asset = asset
        self.size = size
        self.isSelected = isSelected
        self.isSuggestedKeeper = isSuggestedKeeper
    }

    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Group {
                if let uiImage = uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .overlay(
                            Image(systemName: asset.mediaType == .video ? "video.fill" : "photo")
                                .foregroundStyle(.secondary)
                        )
                }
            }
            .frame(width: size, height: size)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            // Video duration overlay
            if asset.mediaType == .video && !asset.formattedDuration.isEmpty {
                Text(asset.formattedDuration)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(Color.black.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .padding(4)
            }

            // Suggested keeper badge
            if isSuggestedKeeper {
                VStack {
                    HStack {
                        Text("KEEPER")
                            .font(.system(size: 8, weight: .black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 2)
                            .background(Color.green)
                            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                        Spacer()
                    }
                    Spacer()
                }
                .padding(4)
            }

            // Selection indicator
            if isSelected {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.blue, lineWidth: 3)
                    .overlay(
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.blue)
                                    .background(Circle().fill(.white))
                                    .padding(4)
                            }
                            Spacer()
                        }
                    )
            }
        }
        .frame(width: size, height: size)
        .task {
            loadThumbnail()
        }
    }

    private func loadThumbnail() {
        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [asset.id], options: nil)
        guard let phAsset = fetchResult.firstObject else { return }

        let targetSize = CGSize(width: size * 2, height: size * 2)
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = false
        options.deliveryMode = .fastFormat
        options.resizeMode = .fast

        Self.imageManager.requestImage(
            for: phAsset,
            targetSize: targetSize,
            contentMode: .aspectFill,
            options: options
        ) { image, _ in
            if let image = image {
                self.uiImage = image
            }
        }
    }
}
