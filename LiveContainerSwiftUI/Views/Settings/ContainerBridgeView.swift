//
//  ContainerBridgeView.swift
//  LiveContainerSwiftUI
//
//  Phase-one capability registry for host-mediated guest integrations.
//  This view documents real host capabilities and iOS restrictions; it does not
//  attempt to grant entitlements or alter guest identity.
//

import SwiftUI
import UIKit

private enum ContainerBridgeStatus: Equatable {
    case available
    case partial
    case restricted

    var title: String {
        switch self {
        case .available: return "Available"
        case .partial: return "Partial"
        case .restricted: return "Restricted"
        }
    }

    var color: Color {
        switch self {
        case .available: return .green
        case .partial: return .orange
        case .restricted: return .red
        }
    }

    var symbol: String {
        switch self {
        case .available: return "checkmark.circle.fill"
        case .partial: return "minus.circle.fill"
        case .restricted: return "xmark.circle.fill"
        }
    }
}

private struct ContainerBridgeCapability: Identifiable {
    let id: String
    let title: String
    let detail: String
    let status: ContainerBridgeStatus
}

private enum ContainerBridgeCatalog {
    static let capabilities: [ContainerBridgeCapability] = [
        .init(
            id: "url-file",
            title: "URL and file handoff",
            detail: "LiveContainer can receive URLs and shared files through its host app and route them to a selected guest. Guest-specific URL handling still depends on the app.",
            status: .available
        ),
        .init(
            id: "local-data",
            title: "Local app data",
            detail: "Guest apps can use the host app's accessible storage. LiveContainer guests are not independent iOS sandboxes, so this is not a security boundary between guests.",
            status: .available
        ),
        .init(
            id: "keychain",
            title: "Keychain separation",
            detail: "LiveContainer provides limited per-container Keychain access-group separation. It is not equivalent to each guest having its own independently signed application identity.",
            status: .partial
        ),
        .init(
            id: "local-notifications",
            title: "Local notifications",
            detail: "LiveContainer includes a compatibility fix for local notifications. Behavior depends on the guest app and its settings.",
            status: .partial
        ),
        .init(
            id: "permissions",
            title: "App permissions",
            detail: "Permissions are applied at the host level and are not independently isolated for every guest app.",
            status: .partial
        ),
        .init(
            id: "background",
            title: "Background execution",
            detail: "Guest apps do not receive an independent iOS process lifecycle. Background work remains subject to the host process and iOS scheduling rules.",
            status: .restricted
        ),
        .init(
            id: "remote-push",
            title: "Remote push notifications",
            detail: "Guest apps cannot register for APNs as independent installed apps through LiveContainer.",
            status: .restricted
        ),
        .init(
            id: "extensions",
            title: "App extensions and widgets",
            detail: "Guest extensions cannot be independently registered with SpringBoard because the guest app is not installed as a separate system app.",
            status: .restricted
        ),
        .init(
            id: "entitlements",
            title: "Guest-specific entitlements",
            detail: "A guest does not automatically receive the original app's entitlements. The host's signing identity and granted entitlements determine available capabilities.",
            status: .restricted
        )
    ]
}

private struct ContainerBridgeSection: Identifiable {
    let title: String
    let capabilities: [ContainerBridgeCapability]
    var id: String { title }

    static var all: [ContainerBridgeSection] {
        [
            .init(title: "Available through LiveContainer", capabilities: ContainerBridgeCatalog.capabilities.filter { $0.status == .available }),
            .init(title: "Partially supported", capabilities: ContainerBridgeCatalog.capabilities.filter { $0.status == .partial }),
            .init(title: "Restricted by iOS", capabilities: ContainerBridgeCatalog.capabilities.filter { $0.status == .restricted })
        ]
    }
}

struct ContainerBridgeView: View {
    @ObservedObject private var bridge = ContainerBridge.shared

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label("ContainerBridge · Phase 1", systemImage: "point.3.connected.trianglepath.dotted")
                        .font(.headline)
                    Text("A capability map for integrations between guest apps, LiveContainer, and iOS. This first phase reports what is genuinely available before adding host-side adapters.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)

                HStack {
                    runtimeValue("iOS", value: UIDevice.current.systemVersion)
                    Spacer()
                    runtimeValue("LiveContainer", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
                }
            }

            ForEach(ContainerBridgeSection.all) { group in
                Section(group.title) {
                    ForEach(group.capabilities) { capability in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .firstTextBaseline) {
                                Text(capability.title)
                                    .font(.body.weight(.medium))
                                Spacer()
                                Label(capability.status.title, systemImage: capability.status.symbol)
                                    .font(.caption)
                                    .foregroundStyle(capability.status.color)
                                    .labelStyle(.titleAndIcon)
                            }
                            Text(capability.detail)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 3)
                    }
                }
            }

            Section {
                if bridge.recentHandoffs.isEmpty {
                    Text("No URL or file handoffs recorded in this session.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(bridge.recentHandoffs) { handoff in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(handoff.summary)
                                .font(.subheadline.weight(.medium))
                            Text(handoff.receivedAt.formatted(date: .omitted, time: .standard))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button("Clear session history", role: .destructive) {
                        bridge.clearHandoffHistory()
                    }
                }
            } header: {
                Text("Recent host handoffs")
            } footer: {
                Text("Only the URL scheme and host are retained in memory. Paths, query parameters, fragments, and file contents are never recorded.")
            }

            Section {
                Label("No guest executable is modified by this screen.", systemImage: "checkmark.shield")
                Label("No credentials, tokens, cookies, or account data are inspected.", systemImage: "lock.shield")
            } footer: {
                Text("Phase 1 is a capability registry only. Future adapters will be added only where iOS provides a supported host-side API.")
            }
        }
        .navigationTitle("ContainerBridge")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func runtimeValue(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.medium))
        }
    }
}
