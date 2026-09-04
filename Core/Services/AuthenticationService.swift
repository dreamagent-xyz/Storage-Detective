//
//  AuthenticationService.swift
//  Storage Detective
//
//  Integrates with LocalAuthentication for Face ID / Touch ID biometric lock.
//

import Foundation
import LocalAuthentication
import os

public final class AuthenticationService: ObservableObject {
    public static let shared = AuthenticationService()

    @Published public var isUnlocked: Bool = false
    @Published public var biometryType: LABiometryType = .none

    public init() {
        checkBiometryType()
    }

    public func checkBiometryType() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            self.biometryType = context.biometryType
        } else {
            self.biometryType = .none
        }
    }

    public func authenticate(reason: String = "Unlock Storage Detective to view analyzed storage data") async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Cancel"

        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            Logger.security.warning("Biometric/Passcode evaluation unavailable: \(error?.localizedDescription ?? "unknown")")
            // If device has no passcode or biometrics, permit unlock
            await MainActor.run { self.isUnlocked = true }
            return true
        }

        do {
            let success = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
            await MainActor.run {
                self.isUnlocked = success
            }
            return success
        } catch {
            Logger.security.error("Authentication failed: \(error.localizedDescription)")
            await MainActor.run {
                self.isUnlocked = false
            }
            return false
        }
    }

    public func lock() {
        isUnlocked = false
    }
}
