//
//  FileRowView.swift
//  Storage Detective
//
//  Row rendering a single user-authorized file with selection support.
//

import SwiftUI

public struct FileRowView: View {
    public let file: AnalyzedFileItem
    public let isSelected: Bool
    public let onSelect: (() -> Void)?

    public init(
        file: AnalyzedFileItem,
        isSelected: Bool = false,
        onSelect: (() -> Void)? = nil
    ) {
        self.file = file
        self.isSelected = isSelected
        self.onSelect = onSelect
    }

    public var body: some View {
        HStack(spacing: 12) {
            if let onSelect = onSelect {
                Button(action: onSelect) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(isSelected ? Color.blue : Color(.systemGray3))
                }
                .buttonStyle(.plain)
            }

            Image(systemName: file.category.systemImage)
                .font(.title3)
                .foregroundStyle(file.category.color)
                .frame(width: 36, height: 36)
                .background(file.category.color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(file.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                    .truncationMode(.middle)

                HStack(spacing: 6) {
                    FileTypeBadge(text: file.fileExtension.isEmpty ? file.category.rawValue : file.fileExtension, color: file.category.color)

                    if let modDate = file.modificationDate {
                        Text(modDate.shortFormatted)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            Text(file.formattedSize)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 4)
    }
}
