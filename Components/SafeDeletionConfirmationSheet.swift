//
//  SafeDeletionConfirmationSheet.swift
//  Storage Detective
//
//  Mandatory pre-deletion verification dialog displaying exact item counts, total bytes,
//  and system safety guarantees before any destructive action.
//

import SwiftUI

public struct SafeDeletionConfirmationSheet: View {
    public let itemCount: Int
    public let totalBytes: Int64
    public let category: StorageCategory
    public let isPhotos: Bool
    public let onConfirm: () -> Void
    public let onCancel: () -> Void

    public init(
        itemCount: Int,
        totalBytes: Int64,
        category: StorageCategory,
        isPhotos: Bool = false,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.itemCount = itemCount
        self.totalBytes = totalBytes
        self.category = category
        self.isPhotos = isPhotos
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: 24) {
            // Warning Icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.red)
                .padding(.top, 16)

            VStack(spacing: 8) {
                Text("Confirm Cleanup")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Delete \(itemCount) selected \(itemCount == 1 ? "item" : "items")?")
                    .font(.headline)
                    .foregroundStyle(.primary)

                Text("Reclaiming approximately \(ByteFormatter.string(fromByteCount: totalBytes))")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.blue)
            }

            // Safety Guarantee Callout
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(.green)
                    Text(isPhotos
                         ? "Apple PhotoKit will prompt an official system alert to confirm this deletion. Deleted photos are kept in Recently Deleted for 30 days."
                         : "These files will be permanently deleted from the authorized folder. Make sure you have backups if needed.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()

            // Actions
            VStack(spacing: 12) {
                Button(role: .destructive, action: onConfirm) {
                    Text("Delete \(itemCount) \(itemCount == 1 ? "Item" : "Items")")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                Button(action: onCancel) {
                    Text("Cancel")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.systemGray5))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
        }
        .padding(24)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
