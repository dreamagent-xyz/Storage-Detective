//
//  DuplicatePhotoReviewView.swift
//  Storage Detective
//
//  Interactive review center for duplicate and similar photos.
//  The user remains in full control: no automated deletions.
//

import SwiftUI

public struct DuplicatePhotoReviewView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedPhotoIds: Set<String> = []
    @State private var showingConfirmation = false

    public init() {}

    private var selectedBytes: Int64 {
        env.photoAssets
            .filter { selectedPhotoIds.contains($0.id) }
            .reduce(0) { $0 + $1.estimatedSizeBytes }
    }

    public var body: some View {
        VStack(spacing: 0) {
            if env.duplicateGroups.isEmpty {
                EmptyStateView(
                    systemImage: "checkmark.circle.fill",
                    title: "No Duplicates Found",
                    message: "Storage Detective did not detect any duplicate or near-identical images in the analyzed photos.",
                    buttonTitle: "Rescan Photos"
                ) {
                    Task { await env.scanPhotos(computeHashes: true) }
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 20) {
                        // Header guidance
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "info.circle.fill")
                                .foregroundStyle(.blue)
                            Text("Storage Detective suggests the best quality candidate to keep based on resolution and favorite status. You decide which duplicates to delete.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .background(Color.blue.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                        // Duplicate Groups List
                        ForEach(env.duplicateGroups) { group in
                            DuplicateGroupCard(
                                group: group,
                                selectedPhotoIds: $selectedPhotoIds
                            )
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 90)
                }

                // Bottom Action Bar (if items selected)
                if !selectedPhotoIds.isEmpty {
                    VStack(spacing: 8) {
                        Divider()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(selectedPhotoIds.count) Selected")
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
                                    Text("Delete Selected")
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
        .navigationTitle("Duplicate Photos")
        .sheet(isPresented: $showingConfirmation) {
            SafeDeletionConfirmationSheet(
                itemCount: selectedPhotoIds.count,
                totalBytes: selectedBytes,
                category: .photos,
                isPhotos: true,
                onConfirm: {
                    showingConfirmation = false
                    executeSelectedDeletion()
                },
                onCancel: {
                    showingConfirmation = false
                }
            )
        }
    }

    private func executeSelectedDeletion() {
        let plan = CleanupExecutionPlan(
            photoIdentifiersToDelete: Array(selectedPhotoIds),
            photoBytes: selectedBytes,
            fileURLsToDelete: [],
            fileBytes: 0,
            category: .photos
        )
        Task {
            _ = await env.executeCleanup(plan: plan)
            selectedPhotoIds.removeAll()
        }
    }
}

// MARK: - Duplicate Group Card

struct DuplicateGroupCard: View {
    let group: DuplicateGroup
    @Binding var selectedPhotoIds: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(group.confidence.rawValue)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)

                Spacer()

                Text("Savings: \(group.formattedSavings)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.12))
                    .clipShape(Capsule())
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(group.items) { item in
                        let isKeeper = item.id == group.suggestedKeeperId
                        let isSelected = selectedPhotoIds.contains(item.id)

                        VStack(spacing: 6) {
                            Button {
                                if isSelected {
                                    selectedPhotoIds.remove(item.id)
                                } else {
                                    selectedPhotoIds.insert(item.id)
                                }
                            } label: {
                                PhotoThumbnailView(
                                    asset: item,
                                    size: 100,
                                    isSelected: isSelected,
                                    isSuggestedKeeper: isKeeper
                                )
                            }
                            .buttonStyle(.plain)

                            Text(item.formattedSize)
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // Quick Selection Helpers
            HStack {
                Button {
                    // Select all except keeper
                    for item in group.items {
                        if item.id != group.suggestedKeeperId {
                            selectedPhotoIds.insert(item.id)
                        } else {
                            selectedPhotoIds.remove(item.id)
                        }
                    }
                } label: {
                    Text("Select Non-Keepers")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.blue)
                }

                Spacer()

                Button {
                    for item in group.items {
                        selectedPhotoIds.remove(item.id)
                    }
                } label: {
                    Text("Deselect All")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
