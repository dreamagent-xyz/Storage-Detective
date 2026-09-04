//
//  LargeFilesView.swift
//  Storage Detective
//
//  Dedicated large file finder with size tier filters, sorting, and deletion workflows.
//

import SwiftUI

public struct LargeFilesView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedSizeFilter: SizeFilter = .medium
    @State private var selectedSort: SortOrderOption = .largestFirst
    @State private var selectedFileIds: Set<UUID> = []
    @State private var showingConfirmation = false

    public init() {}

    private var filteredFiles: [AnalyzedFileItem] {
        let matching = env.analyzedFiles.filter { selectedSizeFilter.matches(bytes: $0.size) }
        switch selectedSort {
        case .largestFirst:
            return matching.sorted { $0.size > $1.size }
        case .smallestFirst:
            return matching.sorted { $0.size < $1.size }
        case .newestFirst:
            return matching.sorted { $0.effectiveDate > $1.effectiveDate }
        case .oldestFirst:
            return matching.sorted { $0.effectiveDate < $1.effectiveDate }
        case .nameAscending:
            return matching.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    private var selectedBytes: Int64 {
        env.analyzedFiles
            .filter { selectedFileIds.contains($0.id) }
            .reduce(0) { $0 + $1.size }
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Size Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([SizeFilter.medium, SizeFilter.large, SizeFilter.huge, SizeFilter.massive, SizeFilter.all]) { filter in
                        FilterPill(
                            title: filter.rawValue,
                            isSelected: selectedSizeFilter == filter
                        ) {
                            selectedSizeFilter = filter
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .background(Color(.secondarySystemBackground))

            // iOS Sandbox Notice
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lock.shield")
                    .foregroundStyle(.secondary)
                    .font(.caption)
                Text("iOS does not allow third-party apps to scan arbitrary files outside their permitted locations. Large files shown here come from user-authorized folders.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemBackground))

            if filteredFiles.isEmpty {
                EmptyStateView(
                    systemImage: "doc.text.magnifyingglass",
                    title: "No Large Files Found",
                    message: "No files matching \(selectedSizeFilter.rawValue) were found in your authorized folders."
                )
            } else {
                List {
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
                }
                .listStyle(.plain)

                // Bottom Action Bar
                if !selectedFileIds.isEmpty {
                    VStack(spacing: 8) {
                        Divider()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(selectedFileIds.count) Files Selected")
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
        .navigationTitle("Large Files")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Picker("Sort By", selection: $selectedSort) {
                        ForEach(SortOrderOption.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
        }
        .sheet(isPresented: $showingConfirmation) {
            SafeDeletionConfirmationSheet(
                itemCount: selectedFileIds.count,
                totalBytes: selectedBytes,
                category: .documents,
                isPhotos: false,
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
