//
//  EmptyStateView.swift
//  Storage Detective
//
//  Standardized, accessible empty state component with informative guidance.
//

import SwiftUI

public struct EmptyStateView: View {
    public let systemImage: String
    public let title: String
    public let message: String
    public let buttonTitle: String?
    public let onAction: (() -> Void)?

    public init(
        systemImage: String,
        title: String,
        message: String,
        buttonTitle: String? = nil,
        onAction: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.buttonTitle = buttonTitle
        self.onAction = onAction
    }

    public var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 48))
                .foregroundStyle(.blue.gradient)
                .padding(.bottom, 4)

            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            if let buttonTitle = buttonTitle, let onAction = onAction {
                Button(action: onAction) {
                    Text(buttonTitle)
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
                .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
