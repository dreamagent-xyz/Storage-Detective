//
//  PhotoAnalyzerView.swift
//  Storage Detective
//
//  Comprehensive media analyzer presenting photo/video breakdown, screenshots, and large video discovery.
//

import SwiftUI
import Photos

public struct PhotoAnalyzerView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedFilter: String = "All"

    public init() {}

    private var videoAssets: [PhotoAssetItem] {
        env.photoAssets.filter { $0.mediaType == .video }.sorted { $0.estimatedSizeBytes > $1.estimatedSizeBytes }
    }

    private var screenshotAssets: [PhotoAssetItem] {
        env.photoAssets.filter { $0.isScreenshot }.sorted { ($0.creationDate ?? .distantPast) > ($1.creationDate ?? .distantPast) }
    }

    private var screenRecordingAssets: [PhotoAssetItem] {
        env.photoAssets.filter { $0.isScreenRecording }.sorted { $0.estimatedSizeBytes > $1.estimatedSizeBytes }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Metrics
                    HStack(spacing: 12) {
                        MetricCardView(
                            title: "Photo Media",
                            value: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.photoLibraryBytes).value,
                            unit: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.photoLibraryBytes).unit,
                            subtitle: "\(env.photoAssets.count) Items",
                            systemIcon: "photo.stack.fill",
                            iconColor: .blue
                        )

                        MetricCardView(
                            title: "Potential Savings",
                            value: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.duplicateCandidateBytes).value,
                            unit: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.duplicateCandidateBytes).unit,
                            subtitle: "\(env.duplicateGroups.count) Duplicate Groups",
                            systemIcon: "sparkles",
                            iconColor: .green
                        )
                    }

                    // Navigation to Sub-features
                    VStack(spacing: 10) {
                        NavigationLink(destination: DuplicatePhotoReviewView()) {
                            SubFeatureRow(
                                title: "Duplicate & Similar Photos",
                                count: env.duplicateGroups.count,
                                sizeString: env.analyzedSummary.duplicateCandidateBytes.formattedBytes,
                                icon: "doc.on.doc.fill",
                                color: .indigo
                            )
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: ScreenshotOrganizerView()) {
                            SubFeatureRow(
                                title: "Screenshots",
                                count: screenshotAssets.count,
                                sizeString: screenshotAssets.reduce(0) { $0 + $1.estimatedSizeBytes }.formattedBytes,
                                icon: "camera.viewfinder",
                                color: .purple
                            )
                        }
                        .buttonStyle(.plain)

                        if !screenRecordingAssets.isEmpty {
                            SubFeatureRow(
                                title: "Screen Recordings",
                                count: screenRecordingAssets.count,
                                sizeString: screenRecordingAssets.reduce(0) { $0 + $1.estimatedSizeBytes }.formattedBytes,
                                icon: "record.circle.fill",
                                color: .red
                            )
                        }
                    }

                    // Large Videos Section (> 100 MB)
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Largest Videos")
                                .font(.headline)
                            Spacer()
                            Text("\(videoAssets.count) Videos")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if videoAssets.isEmpty {
                            Text("No video files detected in analyzed photos.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .padding(.vertical, 8)
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(videoAssets.prefix(15)) { video in
                                    HStack(spacing: 12) {
                                        PhotoThumbnailView(asset: video, size: 60)

                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(video.filename)
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                                .lineLimit(1)

                                            HStack(spacing: 6) {
                                                if let date = video.creationDate {
                                                    Text(date.shortFormatted)
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                }
                                                if !video.resolutionString.isEmpty {
                                                    Text("• \(video.resolutionString)")
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                        }

                                        Spacer()

                                        Text(video.formattedSize)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(8)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("Photos & Media")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: CleanupCenterView()) {
                        Text("Cleanup")
                            .fontWeight(.semibold)
                    }
                }
            }
        }
    }
}

// MARK: - Sub Feature Row

struct SubFeatureRow: View {
    let title: String
    let count: Int
    let sizeString: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)

                Text("\(count) items")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(sizeString)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
