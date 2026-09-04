//
//  ScreenshotOrganizerView.swift
//  Storage Detective
//
//  Organizes screenshots chronologically with bulk selection and safe deletion.
//

import SwiftUI

public struct ScreenshotOrganizerView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedScreenshotIds: Set<String> = []
    @State private var showingConfirmation = false

    public init() {}

    private var screenshots: [PhotoAssetItem] {
        env.photoAssets
            .filter { $0.isScreenshot }
            .sorted { ($0.creationDate ?? .distantPast) > ($1.creationDate ?? .distantPast) }
    }

    private var selectedBytes: Int64 {
        screenshots
            .filter { selectedScreenshotIds.contains($0.id) }
            .reduce(0) { $0 + $1.estimatedSizeBytes }
    }

    // Group screenshots by month
    private var groupedScreenshots: [(key: String, items: [PhotoAssetItem])] {
        let dict = Dictionary(grouping: screenshots) { item in
            item.creationDate?.monthYearString ?? "Unknown Date"
        }
        return dict.map { (key: $0.key, items: $0.value) }
            .sorted { ($0.items.first?.creationDate ?? .distantPast) > ($1.items.first?.creationDate ?? .distantPast) }
    }

    public var body: some View {
        VStack(spacing: 0) {
            if screenshots.isEmpty {
                EmptyStateView(
                    systemImage: "camera.viewfinder",
                    title: "No Screenshots Detected",
                    message: "There are no screenshots identified in your authorized photos."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 20, pinnedViews: [.sectionHeaders]) {
                        ForEach(groupedScreenshots, id: \.key) { group in
                            Section {
                                LazyVGrid(columns: [GridItem(.adaptive(minimum: 90))], spacing: 10) {
                                    ForEach(group.items) { item in
                                        let isSelected = selectedScreenshotIds.contains(item.id)
                                        Button {
                                            if isSelected {
                                                selectedScreenshotIds.remove(item.id)
                                            } else {
                                                selectedScreenshotIds.insert(item.id)
                                            }
                                        } label: {
                                            PhotoThumbnailView(
                                                asset: item,
                                                size: 90,
                                                isSelected: isSelected
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            } header: {
                                HStack {
                                    Text(group.key)
                                        .font(.subheadline)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.primary)

                                    Spacer()

                                    Text("\(group.items.count) items")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Button {
                                        let allSelected = group.items.allSatisfy { selectedScreenshotIds.contains($0.id) }
                                        for item in group.items {
                                            if allSelected {
                                                selectedScreenshotIds.remove(item.id)
                                            } else {
                                                selectedScreenshotIds.insert(item.id)
                                            }
                                        }
                                    } label: {
                                        Text("Select All")
                                            .font(.caption)
                                            .foregroundStyle(.blue)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Color(.systemBackground))
                            }
                        }
                    }
                    .padding(.bottom, 90)
                }

                // Bottom Action Bar
                if !selectedScreenshotIds.isEmpty {
                    VStack(spacing: 8) {
                        Divider()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(selectedScreenshotIds.count) Screenshots Selected")
                                    .font(.headline)
                                Text("Reclaim \(ByteFormatter.string(fromByteCount: selectedBytes))")
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                            }

                            Spacer()

                            Button {
                                showingConfirmation = true
                            } label: {
                                HStack {
                                    Image(systemName: "trash.fill")
                                    Text("Delete")
                                        .fontWeight(.semibold)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color.red)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }
                    .background(Color(.systemBackground).shadow(radius: 8))
                }
            }
        }
        .navigationTitle("Screenshots")
        .sheet(isPresented: $showingConfirmation) {
            SafeDeletionConfirmationSheet(
                itemCount: selectedScreenshotIds.count,
                totalBytes: selectedBytes,
                category: .photos,
                isPhotos: true,
                onConfirm: {
                    showingConfirmation = false
                    executeDeletion()
                },
                onCancel: {
                    showingConfirmation = false
                }
            )
        }
    }

    private func executeDeletion() {
        let plan = CleanupExecutionPlan(
            photoIdentifiersToDelete: Array(selectedScreenshotIds),
            photoBytes: selectedBytes,
            fileURLsToDelete: [],
            fileBytes: 0,
            category: .photos
        )
        Task {
            _ = await env.executeCleanup(plan: plan)
            selectedScreenshotIds.removeAll()
        }
    }
}
