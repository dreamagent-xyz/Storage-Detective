//
//  TrendChartView.swift
//  Storage Detective
//
//  Visualizes historical analyzed storage measurements using Apple Charts.
//

import SwiftUI
import Charts

public struct TrendChartView: View {
    public let snapshots: [StorageSnapshot]

    public init(snapshots: [StorageSnapshot]) {
        self.snapshots = snapshots
    }

    private var sortedSnapshots: [StorageSnapshot] {
        snapshots.sorted { $0.timestamp < $1.timestamp }
    }

    private var deltaSummary: (deltaBytes: Int64, days: Int, isIncrease: Bool) {
        guard sortedSnapshots.count >= 2,
              let first = sortedSnapshots.first,
              let last = sortedSnapshots.last else {
            return (0, 0, false)
        }
        let delta = last.analyzedBytes - first.analyzedBytes
        let days = max(1, Calendar.current.dateComponents([.day], from: first.timestamp, to: last.timestamp).day ?? 1)
        return (abs(delta), days, delta >= 0)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Analyzed Storage Trend")
                        .font(.headline)

                    if sortedSnapshots.count >= 2 {
                        let summary = deltaSummary
                        HStack(spacing: 4) {
                            Image(systemName: summary.isIncrease ? "arrow.up.right" : "arrow.down.right")
                                .font(.caption)
                                .foregroundStyle(summary.isIncrease ? .orange : .green)

                            Text("\(summary.isIncrease ? "+" : "-")\(ByteFormatter.string(fromByteCount: summary.deltaBytes)) over \(summary.days) \(summary.days == 1 ? "day" : "days")")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(summary.isIncrease ? .orange : .green)
                        }
                    } else {
                        Text("Snapshot recorded on each analysis")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()
            }

            if sortedSnapshots.count >= 2 {
                Chart {
                    ForEach(sortedSnapshots) { snapshot in
                        LineMark(
                            x: .value("Date", snapshot.timestamp),
                            y: .value("Analyzed Storage (GB)", Double(snapshot.analyzedBytes) / 1_000_000_000.0)
                        )
                        .foregroundStyle(Color.blue.gradient)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", snapshot.timestamp),
                            y: .value("Analyzed Storage (GB)", Double(snapshot.analyzedBytes) / 1_000_000_000.0)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", snapshot.timestamp),
                            y: .value("Analyzed Storage (GB)", Double(snapshot.analyzedBytes) / 1_000_000_000.0)
                        )
                        .foregroundStyle(Color.blue)
                    }
                }
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let doubleValue = value.as(Double.self) {
                                Text("\(doubleValue, specifier: "%.1f") GB")
                                    .font(.caption2)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.month().day())
                    }
                }
                .accessibilityLabel("Analyzed storage trend chart. \(deltaSummary.isIncrease ? "Increased" : "Decreased") by \(ByteFormatter.string(fromByteCount: deltaSummary.deltaBytes)) over \(deltaSummary.days) days.")
            } else {
                VStack(spacing: 8) {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("More snapshots needed for trend analysis")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
