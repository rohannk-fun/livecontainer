//
//  ContainerBridge.swift
//  LiveContainerSwiftUI
//
//  Host-side adapters exposed by ContainerBridge.
//  Events are in-memory and intentionally omit URL paths, queries, and fragments.
//

import Foundation
import Combine

struct ContainerBridgeHandoff: Identifiable {
    let id: UUID
    let summary: String
    let receivedAt: Date
}

@MainActor
final class ContainerBridge: ObservableObject {
    static let shared = ContainerBridge()

    @Published private(set) var recentHandoffs: [ContainerBridgeHandoff] = []

    private init() {}

    /// Records that the host received a URL without retaining potentially sensitive URL data.
    func recordIncomingURL(_ url: URL) {
        let summary: String
        if url.isFileURL {
            summary = "File handoff"
        } else {
            let scheme = url.scheme?.lowercased() ?? "unknown scheme"
            let host = url.host?.lowercased() ?? "no host"
            summary = "\(scheme)://\(host)"
        }

        recentHandoffs.insert(
            ContainerBridgeHandoff(id: UUID(), summary: summary, receivedAt: Date()),
            at: 0
        )
        recentHandoffs = Array(recentHandoffs.prefix(8))
    }

    func clearHandoffHistory() {
        recentHandoffs.removeAll()
    }
}
