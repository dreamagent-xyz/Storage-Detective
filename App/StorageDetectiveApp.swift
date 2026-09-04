//
//  StorageDetectiveApp.swift
//  Storage Detective
//
//  Main application entry point configuring tab navigation, privacy lock, and theme.
//

import SwiftUI

@main
struct StorageDetectiveApp: App {
    @StateObject private var env = AppEnvironment.shared
    @StateObject private var authService = AuthenticationService.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            ZStack {
                if !env.hasCompletedOnboarding {
                    OnboardingView()
                        .environmentObject(env)
                } else if env.isPrivacyLockEnabled && !authService.isUnlocked {
                    BiometricLockView(authService: authService)
                } else {
                    MainTabView()
                        .environmentObject(env)
                }
            }
            .preferredColorScheme(colorScheme)
            .task {
                await env.refreshAll()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background && env.isPrivacyLockEnabled {
                    authService.lock()
                }
            }
        }
    }

    private var colorScheme: ColorScheme? {
        switch env.selectedAppearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}

// MARK: - Main Tab Navigation

struct MainTabView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "gauge.with.needle.fill")
                }
                .tag(0)

            AnalyzeView()
                .tabItem {
                    Label("Analyze", systemImage: "magnifyingglass")
                }
                .tag(1)

            PhotoAnalyzerView()
                .tabItem {
                    Label("Photos", systemImage: "photo.on.rectangle.angled")
                }
                .tag(2)

            FileAnalyzerView()
                .tabItem {
                    Label("Files", systemImage: "folder.fill")
                }
                .tag(3)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(4)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(5)
        }
    }
}

// MARK: - Biometric Lock Screen

struct BiometricLockView: View {
    @ObservedObject var authService: AuthenticationService

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(.blue.gradient)

            VStack(spacing: 8) {
                Text("Storage Detective Locked")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Biometric protection is enabled to safeguard your storage diagnostics and audit history.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()

            Button {
                Task {
                    _ = await authService.authenticate()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: authService.biometryType == .faceID ? "faceid" : "touchid")
                    Text("Unlock with \(authService.biometryType == .faceID ? "Face ID" : "Biometrics")")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .task {
            _ = await authService.authenticate()
        }
    }
}
