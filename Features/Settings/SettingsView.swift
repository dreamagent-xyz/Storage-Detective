//
//  SettingsView.swift
//  Storage Detective
//
//  Application settings covering appearance, LocalAuthentication privacy lock,
//  photo permissions, reports, and about disclosures.
//

import SwiftUI
import LocalAuthentication

public struct SettingsView: View {
    @EnvironmentObject private var env: AppEnvironment
    @StateObject private var authService = AuthenticationService.shared
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @State private var showingResetConfirmation = false

    public init() {}

    public var body: some View {
        NavigationStack {
            List {
                // Appearance
                Section("Appearance") {
                    Picker("Theme", selection: $env.selectedAppearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.menu)
                }

                // Privacy & Security
                Section("Privacy & Security") {
                    NavigationLink(destination: PrivacyCenterView()) {
                        Label("Privacy Center", systemImage: "hand.raised.shield.fill")
                    }

                    Toggle(isOn: $env.isPrivacyLockEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Biometric App Lock")
                                Text(authService.biometryType == .faceID ? "Require Face ID on open" : "Require Touch ID or Passcode")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: authService.biometryType == .faceID ? "faceid" : "touchid")
                        }
                    }
                    .onChange(of: env.isPrivacyLockEnabled) { _, enabled in
                        if enabled {
                            Task {
                                let success = await authService.authenticate(reason: "Enable Biometric App Lock")
                                if !success {
                                    env.isPrivacyLockEnabled = false
                                }
                            }
                        }
                    }
                }

                // Permissions & Media
                Section("Permissions & Access") {
                    HStack {
                        Label("Photo Library", systemImage: "photo")
                        Spacer()
                        Text(env.photoAccessLevel.rawValue)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Text("Manage in iOS Settings")
                            .foregroundStyle(.blue)
                    }

                    Toggle(isOn: $notificationsEnabled) {
                        Label("Cleanup Reminders", systemImage: "bell.badge")
                    }
                }

                // Diagnostics & Reports
                Section("Diagnostics & Reports") {
                    NavigationLink(destination: ReportGeneratorView()) {
                        Label("Export Storage Report", systemImage: "doc.text.fill")
                    }

                    Button(role: .destructive) {
                        showingResetConfirmation = true
                    } label: {
                        Label("Reset Local Analysis Cache", systemImage: "arrow.counterclockwise")
                    }
                }

                // About
                Section("About Storage Detective") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Compatibility")
                        Spacer()
                        Text("iOS 17.0+")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Sandbox Policy")
                        Spacer()
                        Text("100% Apple Compliant")
                            .foregroundStyle(.green)
                    }

                    Link(destination: URL(string: "https://github.com/example/storage-detective")!) {
                        HStack {
                            Text("GitHub Repository")
                            Spacer()
                            Image(systemName: "arrow.up.forward.app")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog(
                "Reset Analysis Data?",
                isPresented: $showingResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset Cache", role: .destructive) {
                    env.resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This resets cached file scans and snapshot history. It does not delete any files on your device.")
            }
        }
    }
}
