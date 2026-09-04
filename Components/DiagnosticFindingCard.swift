//
//  DiagnosticFindingCard.swift
//  Storage Detective
//
//  Diagnostic finding presentation card with actionable review buttons.
//

import SwiftUI

public struct DiagnosticFindingCard: View {
    public let finding: DiagnosticFinding
    public let onReview: () -> Void

    public init(finding: DiagnosticFinding, onReview: @escaping () -> Void) {
        self.finding = finding
        self.onReview = onReview
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Image(systemName: finding.severity.systemIcon)
                    .font(.title3)
                    .foregroundStyle(finding.severity.color)

                VStack(alignment: .leading, spacing: 2) {
                    Text(finding.title)
                        .font(.headline)
                        .foregroundStyle(.primary)

                    Text(finding.evidence)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                if finding.potentialSavingsBytes > 0 {
                    Text(finding.formattedSavings)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(finding.severity.color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(finding.severity.color.opacity(0.12))
                        .clipShape(Capsule())
                }
            }

            Text(finding.recommendation)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            HStack {
                Spacer()
                Button(action: onReview) {
                    HStack(spacing: 4) {
                        Text("Review")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Image(systemName: "arrow.right")
                            .font(.footnote)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(finding.title), Severity \(finding.severity.rawValue). Potential savings: \(finding.formattedSavings). \(finding.recommendation)")
    }
}
