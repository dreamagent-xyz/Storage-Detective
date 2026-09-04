//
//  StorageRingView.swift
//  Storage Detective
//
//  Interactive concentric/segmented ring visualizing device storage capacity vs analyzed data.
//

import SwiftUI

public struct StorageRingView: View {
    public let deviceUsedFraction: Double
    public let analyzedFraction: Double
    public let score: Int

    @State private var animatedUsed: Double = 0.0
    @State private var animatedAnalyzed: Double = 0.0

    public init(deviceUsedFraction: Double, analyzedFraction: Double, score: Int) {
        self.deviceUsedFraction = deviceUsedFraction
        self.analyzedFraction = analyzedFraction
        self.score = score
    }

    public var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(Color(.systemGray5), lineWidth: 22)

            // Device used capacity ring (outer)
            Circle()
                .trim(from: 0, to: animatedUsed)
                .stroke(
                    LinearGradient(
                        colors: [Color.blue.opacity(0.8), Color.indigo],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 22, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            // App-analyzed storage inner ring
            Circle()
                .inset(by: 18)
                .stroke(Color(.systemGray6), lineWidth: 12)

            Circle()
                .inset(by: 18)
                .trim(from: 0, to: animatedAnalyzed)
                .stroke(
                    LinearGradient(
                        colors: [Color.cyan, Color.teal],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            // Center Content: Storage Detective Score
            VStack(spacing: 2) {
                Text("SCORE")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(.secondary)
                    .tracking(1.2)

                Text("\(score)")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)

                Text("/ 100")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Storage Health Score: \(score) out of 100")
        }
        .frame(width: 190, height: 190)
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.8)) {
                animatedUsed = max(0.01, min(1.0, deviceUsedFraction))
                animatedAnalyzed = max(0.01, min(1.0, analyzedFraction))
            }
        }
        .onChange(of: deviceUsedFraction) { _, newValue in
            withAnimation(.easeInOut(duration: 0.6)) {
                animatedUsed = max(0.01, min(1.0, newValue))
            }
        }
        .onChange(of: analyzedFraction) { _, newValue in
            withAnimation(.easeInOut(duration: 0.6)) {
                animatedAnalyzed = max(0.01, min(1.0, newValue))
            }
        }
    }

    private var scoreColor: Color {
        switch score {
        case 85...100: return .green
        case 70...84: return .blue
        case 50...69: return .orange
        default: return .red
        }
    }
}
