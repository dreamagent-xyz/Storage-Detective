//
//  FileAnalyzerView.swift
//  Storage Detective
//
//  File browser and categorization interface for user-authorized files.
//

import SwiftUI

public struct FileAnalyzerView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var searchText: String = ""
    @State private var selectedCategory: StorageCategory? = nil
    @State private var selectedSort: SortOrderOption = .largestFirst
    @State private var showingImporter = false

    public init() {}

    private var filteredFiles: [AnalyzedFileItem] {
        var items = env.analyzedFiles

        if let category = selectedCategory {
            items = items.filter { $0.category == category }
        }

        if !searchText.isEmpty {
            items = items.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText) ||
                $0.fileExtension.localizedCaseInsensitiveContains(searchText)
            }
        }

        switch selectedSort {
        case .largestFirst:
            return items.sorted { $0.size > $1.size }
        case .smallestFirst:
            return items.sorted { $0.size < $1.size }
        case .newestFirst:
            return items.sorted { $0.effectiveDate > $1.effectiveDate }
        case .oldestFirst:
            return items.sorted { $0.effectiveDate < $1.effectiveDate }
        case .nameAscending:
            return items.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterPill(
                            title: "All Files",
                            isSelected: selectedCategory == nil
                        ) {
                            selectedCategory = nil
                        }

                        ForEach(StorageCategory.allCases) { category in
                            FilterPill(
                                title: category.rawValue,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .background(Color(.secondarySystemBackground))

                if filteredFiles.isEmpty {
                    if env.analyzedFiles.isEmpty {
                        EmptyStateView(
                            systemImage: "folder.badge.questionmark",
                            title: "No Authorized Files",
                            message: "Import a folder or file to inspect its storage usage and discover large or duplicate documents.",
                            buttonTitle: "Choose Folder"
                        ) {
                            showingImporter = true
                        }
                    } else {
                        EmptyStateView(
                            systemImage: "magnifyingglass",
                            title: "No Matching Files",
                            message: "Try searching with a different keyword or removing category filters."
                        )
                    }
                } else {
                    List {
                        Section {
                            ForEach(filteredFiles) { file in
                                FileRowView(file: file)
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            deleteFile(file)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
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
                }
            }
            .navigationTitle("Authorized Files")
            .searchable(text: $searchText, prompt: "Search by filename, extension, or type")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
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

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingImporter = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.folder, .item],
                allowsMultipleSelection: false
            ) { result in
                if case .success(let urls) = result, let url = urls.first {
                    Task {
                        await env.importAndAnalyzeURL(url)
                    }
                }
            }
        }
    }

    private func deleteFile(_ file: AnalyzedFileItem) {
        let plan = CleanupExecutionPlan(
            photoIdentifiersToDelete: [],
            photoBytes: 0,
            fileURLsToDelete: [file.url],
            fileBytes: file.size,
            category: file.category
        )
        Task {
            _ = await env.executeCleanup(plan: plan)
        }
    }
}

// MARK: - Filter Pill

struct FilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .fontWeight(isSelected ? .bold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.tertiarySystemBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
