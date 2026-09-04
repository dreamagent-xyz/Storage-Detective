//
//  CleanupCenterView.swift
//  Storage Detective
//
//  Centralized, safe hub for reviewing and reclaiming storage opportunities.
//

import SwiftUI

public struct CleanupCenterView: View {
    @EnvironmentObject private var env: AppEnvironment

    public init() {}

    private var totalOpportunityBytes: Int64 {
        env.analyzedSummary.duplicateCandidateBytes +
        env.analyzedSummary.largeFileBytes +
        env.analyzedSummary.oldFileBytes
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Top Overview Banner
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "sparkles")
                                .foregroundStyle(.blue)
                            Text("Total Opportunities")
                                .font(.headline)
                        }

                        Text(ByteFormatter.string(fromByteCount: totalOpportunityBytes))
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(.blue)

                        Text("Calculated from duplicates, large files, and dormant items in your analyzed data.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // Safe Deletion Principle Card
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundStyle(.green)
                            .font(.headline)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Safe Deletion Guarantee")
                                .font(.subheadline)
                                .fontWeight(.semibold)

                            Text("Storage Detective never deletes anything automatically. You always review items, inspect thumbnails, and confirm deletion.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))

                    // Cleanup Categories
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Cleanup Categories")
                            .font(.headline)

                        // 1. Duplicate Photos
                        NavigationLink(destination: DuplicatePhotoReviewView()) {
                            CleanupCategoryRow(
                                title: "Duplicate & Similar Photos",
                                subtitle: "\(env.duplicateGroups.count) groups detected",
                                potentialSavings: env.analyzedSummary.duplicateCandidateBytes.formattedBytes,
                                icon: "doc.on.doc.fill",
                                iconColor: .indigo
                            )
                        }
                        .buttonStyle(.plain)

                        // 2. Screenshots
                        NavigationLink(destination: ScreenshotOrganizerView()) {
                            let screenshots = env.photoAssets.filter { $0.isScreenshot }
                            let size = screenshots.reduce(0) { $0 + $1.estimatedSizeBytes }
                            CleanupCategoryRow(
                                title: "Screenshots",
                                subtitle: "\(screenshots.count) captures",
                                potentialSavings: size.formattedBytes,
                                icon: "camera.viewfinder",
                                iconColor: .purple
                            )
                        }
                        .buttonStyle(.plain)

                        // 3. Large Videos
                        NavigationLink(destination: PhotoAnalyzerView()) {
                            let largeVideos = env.photoAssets.filter { $0.mediaType == .video && $0.estimatedSizeBytes >= 500_000_000 }
                            let size = largeVideos.reduce(0) { $0 + $1.estimatedSizeBytes }
                            CleanupCategoryRow(
                                title: "Large Videos (>500 MB)",
                                subtitle: "\(largeVideos.count) video clips",
                                potentialSavings: size.formattedBytes,
                                icon: "film.fill",
                                iconColor: .red
                            )
                        }
                        .buttonStyle(.plain)

                        // 4. Large Files
                        NavigationLink(destination: LargeFilesView()) {
                            let largeFiles = env.analyzedFiles.filter { $0.size >= 100_000_000 }
                            CleanupCategoryRow(
                                title: "Large Documents (>100 MB)",
                                subtitle: "\(largeFiles.count) files",
                                potentialSavings: env.analyzedSummary.largeFileBytes.formattedBytes,
                                icon: "arrow.up.left.and.arrow.down.right",
                                iconColor: .blue
                            )
                        }
                        .buttonStyle(.plain)

                        // 5. Old Files
                        NavigationLink(destination: OldFilesView()) {
                            let oldFiles = env.analyzedFiles.filter { $0.effectiveDate.isOlderThan(days: 180) }
                            CleanupCategoryRow(
                                title: "Dormant Files (>180 days)",
                                subtitle: "\(oldFiles.count) items",
                                potentialSavings: env.analyzedSummary.oldFileBytes.formattedBytes,
                                icon: "clock.arrow.circlepath",
                                iconColor: .orange
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Cleanup Center")
        }
    }
}

// MARK: - Cleanup Category Row

struct CleanupCategoryRow: View {
    let title: String
    let subtitle: String
    let potentialSavings: String
    let icon: String
    let iconColor: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(iconColor)
                .frame(width: 40, height: 40)
                .background(iconColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(potentialSavings)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)

                HStack(spacing: 2) {
                    Text("Review")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 8))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
