//
//  StorageDetectiveWidget.swift
//  Storage Detective
//
//  WidgetKit implementation showing analyzed storage footprint and cleanup opportunities.
//

import WidgetKit
import SwiftUI

public struct StorageWidgetEntry: TimelineEntry {
    public let date: Date
    public let analyzedBytes: Int64
    public let duplicateSavingsBytes: Int64
    public let largeFileBytes: Int64
    public let score: Int

    public init(
        date: Date = Date(),
        analyzedBytes: Int64 = 18_700_000_000,
        duplicateSavingsBytes: Int64 = 1_100_000_000,
        largeFileBytes: Int64 = 2_400_000_000,
        score: Int = 82
    ) {
        self.date = date
        self.analyzedBytes = analyzedBytes
        self.duplicateSavingsBytes = duplicateSavingsBytes
        self.largeFileBytes = largeFileBytes
        self.score = score
    }
}

public struct StorageWidgetProvider: TimelineProvider {
    public func placeholder(in context: Context) -> StorageWidgetEntry {
        StorageWidgetEntry()
    }

    public func getSnapshot(in context: Context, completion: @escaping (StorageWidgetEntry) -> Void) {
        let entry = loadCurrentEntry()
        completion(entry)
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<StorageWidgetEntry>) -> Void) {
        let entry = loadCurrentEntry()
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }

    private func loadCurrentEntry() -> StorageWidgetEntry {
        let snapshots = HistoryRepository.shared.loadSnapshots()
        if let latest = snapshots.first {
            return StorageWidgetEntry(
                date: Date(),
                analyzedBytes: latest.analyzedBytes,
                duplicateSavingsBytes: latest.duplicateCandidateBytes,
                largeFileBytes: latest.largeFileBytes,
                score: latest.healthScore
            )
        }
        return StorageWidgetEntry()
    }
}

// MARK: - Widget Views

public struct StorageDetectiveWidgetEntryView: View {
    var entry: StorageWidgetProvider.Entry
    @Environment(\.widgetFamily) var family

    public var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct SmallWidgetView: View {
    let entry: StorageWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "magnifyingglass.circle.fill")
                    .foregroundStyle(.blue)
                    .font(.headline)
                Spacer()
                Text("\(entry.score)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.blue)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.12))
                    .clipShape(Capsule())
            }

            Spacer()

            Text("ANALYZED")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(.secondary)
                .tracking(0.8)

            Text(ByteFormatter.string(fromByteCount: entry.analyzedBytes))
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)

            Text("Storage Detective")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .containerBackground(for: .widget) {
            Color(.secondarySystemBackground)
        }
    }
}

struct MediumWidgetView: View {
    let entry: StorageWidgetEntry

    var body: some View {
        HStack(spacing: 16) {
            // Left: Analyzed Total
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass.circle.fill")
                        .foregroundStyle(.blue)
                    Text("Storage Detective")
                        .font(.caption)
                        .fontWeight(.semibold)
                }

                Spacer()

                Text("ANALYZED DATA")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.secondary)
                    .tracking(0.8)

                Text(ByteFormatter.string(fromByteCount: entry.analyzedBytes))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.blue)

                Text("Score: \(entry.score)/100")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Divider()

            // Right: Opportunities
            VStack(alignment: .leading, spacing: 8) {
                Text("OPPORTUNITIES")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.secondary)
                    .tracking(0.8)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Large Files")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(ByteFormatter.string(fromByteCount: entry.largeFileBytes))
                        .font(.caption)
                        .fontWeight(.semibold)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Potential Cleanup")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(ByteFormatter.string(fromByteCount: entry.duplicateSavingsBytes))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .containerBackground(for: .widget) {
            Color(.secondarySystemBackground)
        }
    }
}

// MARK: - Widget Configuration

public struct StorageDetectiveWidget: Widget {
    public let kind: String = "StorageDetectiveWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: StorageWidgetProvider()) { entry in
            StorageDetectiveWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Storage Detective")
        .description("Monitor analyzed storage usage and cleanup opportunities at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
