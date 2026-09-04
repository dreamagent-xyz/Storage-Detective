//
//  HistoryView.swift
//  Storage Detective
//
//  Historical trend analysis and persistent audit log of authorized cleanup actions.
//

import SwiftUI

public struct HistoryView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var showingClearConfirmation = false

    public init() {}

    private var totalReclaimedAllTime: Int64 {
        env.cleanupHistory.reduce(0) { $0 + $1.bytesFreed }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // All-Time Space Reclaimed Card
                    HStack(spacing: 12) {
                        MetricCardView(
                            title: "Total Reclaimed",
                            value: ByteFormatter.splitValueAndUnit(fromByteCount: totalReclaimedAllTime).value,
                            unit: ByteFormatter.splitValueAndUnit(fromByteCount: totalReclaimedAllTime).unit,
                            subtitle: "\(env.cleanupHistory.count) Cleanup Actions",
                            systemIcon: "arrow.triangle.2.circlepath",
                            iconColor: .green
                        )

                        MetricCardView(
                            title: "Snapshots Stored",
                            value: "\(env.snapshots.count)",
                            subtitle: "Saved Locally",
                            systemIcon: "clock.badge.checkmark.fill",
                            iconColor: .blue
                        )
                    }

                    // Analyzed Storage Trend Chart
                    TrendChartView(snapshots: env.snapshots)

                    // Cleanup Audit History
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Cleanup Audit History")
                                .font(.headline)
                            Spacer()
                            if !env.cleanupHistory.isEmpty {
                                Button("Clear History") {
                                    showingClearConfirmation = true
                                }
                                .font(.caption)
                                .foregroundStyle(.red)
                            }
                        }

                        if env.cleanupHistory.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "tray")
                                    .font(.title)
                                    .foregroundStyle(.secondary)
                                Text("No Cleanups Recorded")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text("When you delete photos or files through Storage Detective, a privacy audit log will appear here.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(24)
                            .background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(env.cleanupHistory) { record in
                                    HStack(spacing: 12) {
                                        Image(systemName: record.category.systemImage)
                                            .font(.headline)
                                            .foregroundStyle(record.category.color)
                                            .frame(width: 36, height: 36)
                                            .background(record.category.color.opacity(0.12))
                                            .clipShape(RoundedRectangle(cornerRadius: 8))

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(record.summary)
                                                .font(.subheadline)
                                                .fontWeight(.medium)

                                            Text(record.formattedDate)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Text(record.formattedBytes)
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundStyle(.green)
                                    }
                                    .padding(12)
                                    .background(Color(.secondarySystemBackground))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .navigationTitle("History")
            .confirmationDialog(
                "Clear Cleanup History?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Clear History", role: .destructive) {
                    HistoryRepository.shared.clearAllStoredData()
                    env.loadPersistedState()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove past audit entries from this device. It will not restore any deleted files.")
            }
        }
    }
}
