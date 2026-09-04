//
//  AnalyzeView.swift
//  Storage Detective
//
//  Dedicated analysis center supporting user-authorized folder scans,
//  PhotoKit scanning, and deep perceptual duplicate detection.
//

import SwiftUI
import PhotosUI

public struct AnalyzeView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var showingFilePicker = false
    @State private var showingLimitedPicker = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Active Progress Card (if analyzing)
                    if env.isAnalyzing {
                        VStack(spacing: 12) {
                            HStack {
                                ProgressView()
                                    .controlSize(.regular)
                                Text(env.statusMessage)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text(ByteFormatter.formatPercentage(env.analysisProgress, decimalPlaces: 0))
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.blue)
                            }

                            ProgressView(value: env.analysisProgress, total: 1.0)
                                .tint(.blue)
                        }
                        .padding(16)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    // Section 1: Photos & Media Analysis
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Photo Library Diagnostics")
                            .font(.headline)

                        PermissionNoticeCard(
                            status: env.photoAccessLevel,
                            onRequestAccess: {
                                Task { await env.requestPhotoAccess() }
                            },
                            onManageLimitedAccess: {
                                showingLimitedPicker = true
                            }
                        )

                        if env.photoAccessLevel.isAccessible {
                            Button {
                                Task { await env.scanPhotos(computeHashes: true) }
                            } label: {
                                HStack {
                                    Image(systemName: "sparkles")
                                    Text(env.isAnalyzing ? "Scanning..." : "Deep Scan Photo Library")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.blue)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .disabled(env.isAnalyzing)
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Section 2: User Authorized Folders & Files
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Authorized File & Folder Import")
                            .font(.headline)

                        Text("Apple's sandbox prevents third-party apps from scanning system or other apps' folders. Select any folder (such as Downloads or iCloud Drive) to analyze its contents locally.")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Button {
                            showingFilePicker = true
                        } label: {
                            HStack {
                                Image(systemName: "folder.badge.plus")
                                Text("Choose Folder to Analyze…")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.indigo)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(env.isAnalyzing)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    // Section 3: Summary of Current Authorized Data
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Current Scope of Analysis")
                            .font(.headline)

                        HStack {
                            VStack(alignment: .leading) {
                                Text("Photo Assets")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(env.photoAssets.count)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            VStack(alignment: .leading) {
                                Text("Files & Documents")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(env.analyzedFiles.count)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                            }
                            Spacer()
                            VStack(alignment: .leading) {
                                Text("Total Analyzed")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(env.analyzedSummary.totalAnalyzedBytes.formattedBytes)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(16)
            }
            .navigationTitle("Analyze")
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.folder, .item],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let firstUrl = urls.first {
                        Task {
                            await env.importAndAnalyzeURL(firstUrl)
                        }
                    }
                case .failure(let error):
                    print("File picker cancelled or failed: \(error.localizedDescription)")
                }
            }
        }
    }
}
