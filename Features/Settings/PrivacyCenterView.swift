//
//  PrivacyCenterView.swift
//  Storage Detective
//
//  Comprehensive privacy transparency disclosure and complete local data erasure controls.
//

import SwiftUI

public struct PrivacyCenterView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var showingDeleteAllConfirmation = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header Banner
                VStack(spacing: 8) {
                    Image(systemName: "hand.raised.shield.fill")
                        .font(.system(size: 54))
                        .foregroundStyle(.blue.gradient)

                    Text("Privacy Center")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Storage Detective was built from day one to respect your privacy and Apple's security model.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                .padding(.top, 8)

                // Privacy Guarantees
                VStack(spacing: 12) {
                    PrivacyItemRow(
                        title: "100% Offline Analysis",
                        detail: "Storage calculations, perceptual photo fingerprinting, and file analysis execute entirely on your device. No cloud servers are involved.",
                        icon: "antenna.radiowaves.left.and.right.slash",
                        color: .green
                    )

                    PrivacyItemRow(
                        title: "Zero Analytics & Tracking",
                        detail: "No third-party SDKs, no behavioral telemetry, and no ad trackers. Your storage habits are private to you.",
                        icon: "eye.slash.fill",
                        color: .blue
                    )

                    PrivacyItemRow(
                        title: "No Account Required",
                        detail: "You do not need to register, provide an email address, or link any cloud account to use Storage Detective.",
                        icon: "person.crop.circle.badge.xmark",
                        color: .indigo
                    )

                    PrivacyItemRow(
                        title: "Strict Sandbox Adherence",
                        detail: "Storage Detective only accesses photos and folders you explicitly authorize. It never attempts to bypass iOS sandbox boundaries.",
                        icon: "lock.shield.fill",
                        color: .purple
                    )
                }

                // Data Stored on Device
                VStack(alignment: .leading, spacing: 12) {
                    Text("Data Stored Locally on this Device")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 6) {
                        BulletPoint(text: "Historical storage snapshots for trend charting")
                        BulletPoint(text: "Audit trail of user-completed cleanup operations")
                        BulletPoint(text: "Cached filenames and sizes of authorized documents")
                        BulletPoint(text: "UI preferences (appearance, privacy lock state)")
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }

                // Wipe All Data Button
                Button(role: .destructive) {
                    showingDeleteAllConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("Delete All App Data & History")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.red.opacity(0.12))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.top, 8)
            }
            .padding(16)
        }
        .navigationTitle("Privacy Center")
        .confirmationDialog(
            "Delete All App Data?",
            isPresented: $showingDeleteAllConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete Everything", role: .destructive) {
                env.resetAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will wipe all locally stored analysis snapshots, cached file lists, and cleanup history. This action cannot be undone.")
        }
    }
}

// MARK: - Subcomponents

struct PrivacyItemRow: View {
    let title: String
    let detail: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 32, height: 32)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)

                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct BulletPoint: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .foregroundStyle(.blue)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
