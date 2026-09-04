//
//  OnboardingView.swift
//  Storage Detective
//
//  Transparent 4-step onboarding flow establishing sandbox boundaries and privacy guarantees.
//

import SwiftUI

public struct OnboardingView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var currentStep = 0

    public init() {}

    private let steps: [(icon: String, title: String, subtitle: String, color: Color)] = [
        (
            icon: "magnifyingglass.circle.fill",
            title: "Meet Storage Detective",
            subtitle: "Find what's actually taking up your space, identify duplicates, and safely organize your device.",
            color: .blue
        ),
        (
            icon: "hand.raised.square.fill",
            title: "Analyze What You Choose",
            subtitle: "Storage Detective strictly analyzes only files and photos that you explicitly authorize via Apple's standard pickers.",
            color: .indigo
        ),
        (
            icon: "shield.lefthalf.filled",
            title: "Privacy First & Offline",
            subtitle: "100% of calculations, image fingerprints, and reports stay entirely on your device. Zero cloud uploads and zero analytics.",
            color: .green
        ),
        (
            icon: "checkmark.seal.fill",
            title: "No Fake Numbers",
            subtitle: "Some iOS categories cannot be inspected by third-party apps. Storage Detective will always be honest and tell you when information is restricted.",
            color: .orange
        )
    ]

    public var body: some View {
        VStack(spacing: 32) {
            HStack {
                Spacer()
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()

            TabView(selection: $currentStep) {
                ForEach(0..<steps.count, id: \.self) { index in
                    let step = steps[index]
                    VStack(spacing: 24) {
                        Image(systemName: step.icon)
                            .font(.system(size: 80))
                            .foregroundStyle(step.color.gradient)

                        VStack(spacing: 12) {
                            Text(step.title)
                                .font(.title)
                                .fontWeight(.bold)
                                .multilineTextAlignment(.center)

                            Text(step.subtitle)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 32)
                        }
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(height: 380)

            Spacer()

            // Next / Finish Button
            Button {
                if currentStep < steps.count - 1 {
                    withAnimation { currentStep += 1 }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(currentStep == steps.count - 1 ? "Start Analysis" : "Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private func completeOnboarding() {
        env.hasCompletedOnboarding = true
        Task {
            await env.refreshAll()
        }
    }
}
