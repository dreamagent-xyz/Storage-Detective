//
//  PermissionNoticeCard.swift
//  Storage Detective
//
//  Transparent permission status disclosure card supporting full, limited, and denied states.
//

import SwiftUI
import Photos

public struct PermissionNoticeCard: View {
    public let status: PhotoAccessLevel
    public let onRequestAccess: () -> Void
    public let onManageLimitedAccess: () -> Void

    public init(
        status: PhotoAccessLevel,
        onRequestAccess: @escaping () -> Void,
        onManageLimitedAccess: @escaping () -> Void
    ) {
        self.status = status
        self.onRequestAccess = onRequestAccess
        self.onManageLimitedAccess = onManageLimitedAccess
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundStyle(iconColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(titleText)
                        .font(.headline)

                    Text(descriptionText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            if status == .notDetermined {
                Button(action: onRequestAccess) {
                    Text("Authorize Photo Library")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.blue)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            } else if status == .limited {
                Button(action: onManageLimitedAccess) {
                    Text("Select More Photos…")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.12))
                        .foregroundStyle(.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            } else if status == .denied || status == .restricted {
                Button(action: openSettings) {
                    Text("Open iOS Settings")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.secondary.opacity(0.15))
                        .foregroundStyle(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(14)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var iconName: String {
        switch status {
        case .authorized: return "checkmark.shield.fill"
        case .limited: return "exclamationmark.shield.fill"
        case .denied, .restricted: return "xmark.shield.fill"
        case .notDetermined: return "photo.on.rectangle.angled"
        }
    }

    private var iconColor: Color {
        switch status {
        case .authorized: return .green
        case .limited: return .orange
        case .denied, .restricted: return .red
        case .notDetermined: return .blue
        }
    }

    private var titleText: String {
        switch status {
        case .authorized: return "Photos Access Granted"
        case .limited: return "Limited Photos Access"
        case .denied: return "Photos Access Denied"
        case .restricted: return "Photos Access Restricted"
        case .notDetermined: return "Photo Library Analysis"
        }
    }

    private var descriptionText: String {
        switch status {
        case .authorized:
            return "All photo and video metadata is accessible for offline storage diagnostics."
        case .limited:
            return "Storage Detective currently has access to selected photos only. Total library storage cannot be evaluated."
        case .denied, .restricted:
            return "Photo permissions are disabled in iOS Settings. Storage Detective cannot analyze your photo storage."
        case .notDetermined:
            return "Grant read-only access to analyze media size, detect duplicate photos, and find large videos locally."
        }
    }

    private var backgroundColor: Color {
        Color(.secondarySystemBackground)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
