//
//  ContainerLabDiagnosticsView.swift
//  LiveContainerSwiftUI
//
//  Safe, synthetic-data diagnostics for ContainerLab.
//

import Foundation
import SwiftUI
import Security
import UIKit

struct ContainerLabDiagnosticsView: View {
    @State private var storageResult = "Not run"
    @State private var keychainResult = "Not run"
    @State private var lastRun: Date?

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
        return "\(version) (\(build))"
    }

    var body: some View {
        Form {
            Section("Runtime") {
                diagnosticRow("App version", value: appVersion)
                diagnosticRow("iOS version", value: UIDevice.current.systemVersion)
                diagnosticRow("Device class", value: UIDevice.current.model)
                diagnosticRow("Bundle identifier", value: Bundle.main.bundleIdentifier ?? "Unavailable")
            }

            Section {
                diagnosticRow("UserDefaults round-trip", value: storageResult)
                diagnosticRow("Synthetic Keychain round-trip", value: keychainResult)

                Button("Run local checks", action: runChecks)
                    .fontWeight(.semibold)

                if let lastRun {
                    diagnosticRow("Last run", value: lastRun.formatted(date: .abbreviated, time: .standard))
                }
            } header: {
                Text("Synthetic-data checks")
            } footer: {
                Text("Checks write temporary test values created by ContainerLab and remove them afterward. No existing credentials, app data, or Keychain entries are read.")
            }

            Section {
                Label("Read-only runtime information", systemImage: "info.circle")
                Label("Temporary test values only", systemImage: "checkmark.shield")
                Label("No identity or referral manipulation", systemImage: "hand.raised")
            } header: {
                Text("Scope")
            }
        }
        .navigationTitle("ContainerLab")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func diagnosticRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
    }

    private func runChecks() {
        storageResult = checkUserDefaults() ? "Passed" : "Failed"
        keychainResult = checkSyntheticKeychain() ? "Passed" : "Failed"
        lastRun = Date()
    }

    private func checkUserDefaults() -> Bool {
        let key = "ContainerLab.synthetic.\(UUID().uuidString)"
        let value = UUID().uuidString
        let defaults = UserDefaults.standard
        defer { defaults.removeObject(forKey: key) }

        defaults.set(value, forKey: key)
        return defaults.string(forKey: key) == value
    }

    private func checkSyntheticKeychain() -> Bool {
        let account = UUID().uuidString
        let service = "org.livecontainer.containerlab.synthetic-test"
        let value = UUID().uuidString.data(using: .utf8)!

        let item: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: value,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let addStatus = SecItemAdd(item as CFDictionary, nil)
        guard addStatus == errSecSuccess else { return false }

        defer {
            let cleanup: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account
            ]
            SecItemDelete(cleanup as CFDictionary)
        }

        let lookup: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: CFTypeRef?
        let readStatus = SecItemCopyMatching(lookup as CFDictionary, &result)
        return readStatus == errSecSuccess && (result as? Data) == value
    }
}
