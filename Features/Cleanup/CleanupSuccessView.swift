//
//  CleanupSuccessView.swift
//  Storage Detective
//
//  Celebratory, accurate summary of freed space following an authorized cleanup action.
//

import SwiftUI

public struct CleanupSuccessView: View {
    public let itemsRemoved: Int
    public let bytesFreed: Int64
    public let category: StorageCategory
    public let onDismiss: () -> Void

    public init(
        itemsRemoved: Int,
        bytesFreed: Int64,
        category: StorageCategory,
        onDismiss: @escaping () -> Void
    ) {
        self.itemsRemoved = itemsRemoved
        self.bytesFreed = bytesFreed
        self.category = category
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.green.gradient)

            VStack(spacing: 8) {
                Text("Cleanup Complete")
                    .font(.title)
                    .fontWeight(.bold)

                Text("You freed approximately \(ByteFormatter.string(fromByteCount: bytesFreed)) from your analyzed data.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            // Summary Card
            VStack(spacing: 12) {
                HStack {
                    Text("Items Removed")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(itemsRemoved)")
                        .fontWeight(.semibold)
                }

                Divider()

                HStack {
                    Text("Category")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(category.rawValue)
                        .fontWeight(.semibold)
                }

                Divider()

                HStack {
                    Text("Reclaimed Space")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(ByteFormatter.string(fromByteCount: bytesFreed))
                        .fontWeight(.bold)
                        .foregroundStyle(.green)
                }
            }
            .padding(16)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)

            Spacer()

            Button(action: onDismiss) {
                Text("Done")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
    }
}
