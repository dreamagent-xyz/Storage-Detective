//
//  OldFilesView.swift
//  Storage Detective
//
//  Analyzes dormant and aged files with date threshold filters.
//

import SwiftUI

public struct OldFilesView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedAgeFilter: AgeFilter = .olderThan180Days
    @State private var selectedFileIds: Set<UUID> = []
    @State private var showingConfirmation = false

    public init() {}

    private var filteredFiles: [AnalyzedFileItem] {
        env.analyzedFiles
            .filter { selectedAgeFilter.matches(date: $0.effectiveDate) }
            .sorted { $0.size > $1.size }
    }

    private var selectedBytes: Int64 {
        env.analyzedFiles
            .filter { selectedFileIds.contains($0.id) }
            .reduce(0) { $0 + $1.size }
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Age Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(AgeFilter.allCases) { filter in
                        FilterPill(
                            title: filter.rawValue,
                            isSelected: selectedAgeFilter == filter
                        ) {
                            selectedAgeFilter = filter
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .background(Color(.secondarySystemBackground))

            if filteredFiles.isEmpty {
                EmptyStateView(
                    systemImage: "clock.badge.checkmark",
                    title: "No Old Files",
                    message: "There are no files matching \(selectedAgeFilter.rawValue) in your authorized folders."
                )
            } else {
                List {
                    Section {
                        ForEach(filteredFiles) { file in
                            FileRowView(
                                file: file,
                                isSelected: selectedFileIds.contains(file.id)
                            ) {
                                if selectedFileIds.contains(file.id) {
                                    selectedFileIds.remove(file.id)
                                } else {
                                    selectedFileIds.insert(file.id)
                                }
                            }
                        }
                    } header: {
                        HStack {
                            Text("\(filteredFiles.count) Files")
                            Spacer()
                            Text(ByteFormatter.string(fromByteCount: filteredFiles.reduce(0) { $0 + $1.size }))
                        }
                    }
                }
                .listStyle(.insetGrouped)

                // Bottom Action Bar
                if !selectedFileIds.isEmpty {
                    VStack(spacing: 8) {
                        Divider()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(selectedFileIds.count) Selected")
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
        .navigationTitle("Old Files")
        .sheet(isPresented: $showingConfirmation) {
            SafeDeletionConfirmationSheet(
                itemCount: selectedFileIds.count,
                totalBytes: selectedBytes,
                category: .documents,
                isPhotos: false,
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
        let filesToDelete = env.analyzedFiles.filter { selectedFileIds.contains($0.id) }
        let plan = CleanupExecutionPlan(
            photoIdentifiersToDelete: [],
            photoBytes: 0,
            fileURLsToDelete: filesToDelete.map(\.url),
            fileBytes: selectedBytes,
            category: .documents
        )
        Task {
            _ = await env.executeCleanup(plan: plan)
            selectedFileIds.removeAll()
        }
    }
}
