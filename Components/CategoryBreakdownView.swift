//
//  CategoryBreakdownView.swift
//  Storage Detective
//
//  Visual horizontal stacked bar and itemized list of legitimately analyzed categories,
//  with explicit labeling for system-restricted data.
//

import SwiftUI

public struct CategoryBreakdownView: View {
    public let breakdown: [StorageCategory: Int64]
    public let totalAnalyzedBytes: Int64

    public init(breakdown: [StorageCategory: Int64], totalAnalyzedBytes: Int64) {
        self.breakdown = breakdown
        self.totalAnalyzedBytes = totalAnalyzedBytes
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Analyzed Category Distribution")
                .font(.headline)

            // Horizontal Stacked Bar
            GeometryReader { proxy in
                HStack(spacing: 2) {
                    if totalAnalyzedBytes > 0 {
                        ForEach(StorageCategory.allCases) { category in
                            let bytes = breakdown[category] ?? 0
                            if bytes > 0 {
                                let fraction = Double(bytes) / Double(totalAnalyzedBytes)
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(category.color)
                                    .frame(width: max(4, proxy.size.width * fraction))
                            }
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemGray5))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .frame(height: 12)
            .clipShape(Capsule())

            // Category rows
            VStack(spacing: 10) {
                ForEach(StorageCategory.allCases) { category in
                    let bytes = breakdown[category] ?? 0
                    if bytes > 0 {
                        HStack(spacing: 12) {
                            Circle()
                                .fill(category.color)
                                .frame(width: 10, height: 10)

                            Image(systemName: category.systemImage)
                                .font(.subheadline)
                                .foregroundStyle(category.color)
                                .frame(width: 20)

                            Text(category.rawValue)
                                .font(.subheadline)
                                .foregroundStyle(.primary)

                            Spacer()

                            Text(ByteFormatter.string(fromByteCount: bytes))
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 2)
                    }
                }

                // Apple Sandbox restriction disclosure row
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(.systemGray4))
                        .frame(width: 10, height: 10)

                    Image(systemName: "lock.shield.fill")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(width: 20)

                    Text("System & Other Apps")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Spacer()

                    Text("Not accessible to third-party apps")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .italic()
                }
                .padding(.vertical, 4)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
