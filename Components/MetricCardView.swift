//
//  MetricCardView.swift
//  Storage Detective
//
//  Standard rounded metric display card with Dynamic Type and accessibility support.
//

import SwiftUI

public struct MetricCardView: View {
    public let title: String
    public let value: String
    public let unit: String
    public let subtitle: String
    public let systemIcon: String
    public let iconColor: Color

    public init(
        title: String,
        value: String,
        unit: String = "",
        subtitle: String,
        systemIcon: String,
        iconColor: Color = .blue
    ) {
        self.title = title
        self.value = value
        self.unit = unit
        self.subtitle = subtitle
        self.systemIcon = systemIcon
        self.iconColor = iconColor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: systemIcon)
                    .font(.headline)
                    .foregroundStyle(iconColor)
                    .frame(width: 32, height: 32)
                    .background(iconColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Spacer()

                Text(title)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                if !unit.isEmpty {
                    Text(unit)
                        .font(.footnote)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                }
            }

            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value) \(unit). \(subtitle)")
    }
}
