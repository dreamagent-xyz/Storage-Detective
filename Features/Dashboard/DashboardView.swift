//
//  DashboardView.swift
//  Storage Detective
//
//  Main application dashboard providing legitimate device storage metrics,
//  Storage Detective Score, category distribution, and diagnostic recommendations.
//

import SwiftUI

public struct DashboardView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var showingScoreDetail = false
    @State private var selectedTabTag: Int? = nil

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Top: Concentric Storage Ring & Health Score
                    VStack(spacing: 16) {
                        StorageRingView(
                            deviceUsedFraction: env.deviceStorage.usedFraction,
                            analyzedFraction: env.deviceStorage.totalCapacityBytes > 0
                                ? Double(env.analyzedSummary.totalAnalyzedBytes) / Double(env.deviceStorage.totalCapacityBytes)
                                : 0.0,
                            score: env.scoreResult.score
                        )
                        .padding(.top, 8)

                        // Status subtitle
                        HStack(spacing: 6) {
                            Text(env.scoreResult.statusTitle)
                                .font(.headline)
                                .foregroundStyle(.primary)

                            Button {
                                showingScoreDetail.toggle()
                            } label: {
                                Image(systemName: "info.circle")
                                    .font(.subheadline)
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    // 1. Device Storage vs App Analyzed Comparison Cards
                    HStack(spacing: 12) {
                        MetricCardView(
                            title: "Device Storage",
                            value: ByteFormatter.splitValueAndUnit(fromByteCount: env.deviceStorage.totalCapacityBytes).value,
                            unit: ByteFormatter.splitValueAndUnit(fromByteCount: env.deviceStorage.totalCapacityBytes).unit,
                            subtitle: "\(ByteFormatter.string(fromByteCount: env.deviceStorage.availableCapacityBytes)) Free",
                            systemIcon: "iphone.gen3",
                            iconColor: .blue
                        )

                        MetricCardView(
                            title: "Analyzed Data",
                            value: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.totalAnalyzedBytes).value,
                            unit: ByteFormatter.splitValueAndUnit(fromByteCount: env.analyzedSummary.totalAnalyzedBytes).unit,
                            subtitle: "\(env.analyzedSummary.totalItemCount) Items Authorized",
                            systemIcon: "magnifyingglass",
                            iconColor: .teal
                        )
                    }

                    // Sandbox Transparency Notice
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "shield.lefthalf.filled")
                            .foregroundStyle(.blue)
                            .font(.subheadline)

                        Text("Storage Detective analyzes only data you authorize via PhotoKit and Document Picker. It does not fabricate system storage figures.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                    // 2. Quick Action Grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Diagnostics")
                            .font(.headline)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            NavigationLink(destination: PhotoAnalyzerView()) {
                                QuickActionCard(
                                    title: "Analyze Photos",
                                    subtitle: "\(env.photoAssets.count) Items",
                                    icon: "photo.stack",
                                    color: .blue
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink(destination: DuplicatePhotoReviewView()) {
                                QuickActionCard(
                                    title: "Find Duplicates",
                                    subtitle: "\(env.duplicateGroups.count) Groups",
                                    icon: "doc.on.doc.fill",
                                    color: .indigo
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink(destination: LargeFilesView()) {
                                QuickActionCard(
                                    title: "Large Files",
                                    subtitle: ByteFormatter.string(fromByteCount: env.analyzedSummary.largeFileBytes),
                                    icon: "arrow.up.left.and.arrow.down.right",
                                    color: .purple
                                )
                            }
                            .buttonStyle(.plain)

                            NavigationLink(destination: CleanupCenterView()) {
                                QuickActionCard(
                                    title: "Cleanup Center",
                                    subtitle: "Safe Deletion",
                                    icon: "trash.fill",
                                    color: .orange
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // 3. Category Distribution
                    CategoryBreakdownView(
                        breakdown: env.analyzedSummary.categoryBreakdown,
                        totalAnalyzedBytes: env.analyzedSummary.totalAnalyzedBytes
                    )

                    // 4. Diagnostic Findings & Recommendations
                    if !env.findings.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Diagnostic Opportunities")
                                    .font(.headline)
                                Spacer()
                                Text("\(env.findings.count) Findings")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            ForEach(env.findings) { finding in
                                NavigationLink(destination: destination(for: finding)) {
                                    DiagnosticFindingCard(finding: finding) {
                                        // Navigate directly
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    // 5. Analyzed Storage Trend
                    TrendChartView(snapshots: env.snapshots)
                }
                .padding(16)
            }
            .navigationTitle("Storage Detective")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await env.refreshAll()
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .foregroundStyle(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingScoreDetail) {
                ScoreExplainingSheet(result: env.scoreResult)
            }
        }
    }

    @ViewBuilder
    private func destination(for finding: DiagnosticFinding) -> some View {
        switch finding.actionType {
        case .reviewVideos, .reviewScreenshots:
            PhotoAnalyzerView()
        case .reviewDuplicates:
            DuplicatePhotoReviewView()
        case .reviewLargeFiles:
            LargeFilesView()
        case .reviewOldFiles:
            OldFilesView()
        case .reviewArchives:
            FileAnalyzerView()
        }
    }
}

// MARK: - Quick Action Card Component

struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Score Explanation Sheet

struct ScoreExplainingSheet: View {
    let result: StorageScoreResult
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .center, spacing: 8) {
                        Text("\(result.score)")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(.blue)

                        Text("Storage Detective Score")
                            .font(.headline)

                        Text(result.explanation)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                    Text("Score Factors")
                        .font(.headline)

                    ForEach(result.factors) { factor in
                        HStack(spacing: 12) {
                            Image(systemName: factor.isPositive ? "plus.circle.fill" : "minus.circle.fill")
                                .foregroundStyle(factor.isPositive ? .green : .red)
                                .font(.title3)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(factor.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(factor.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(factor.impact > 0 ? "+" : "")\(factor.impact)")
                                .font(.headline)
                                .foregroundStyle(factor.isPositive ? .green : .red)
                        }
                        .padding(12)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(20)
            }
            .navigationTitle("Score Breakdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
