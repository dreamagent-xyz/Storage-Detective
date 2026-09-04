//
//  FileTypeBadge.swift
//  Storage Detective
//
//  Compact pill badge representing file extensions or categories.
//

import SwiftUI

public struct FileTypeBadge: View {
    public let text: String
    public let color: Color

    public init(text: String, color: Color = .blue) {
        self.text = text
        self.color = color
    }

    public var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }
}
