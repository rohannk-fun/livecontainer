# Project status

Last updated: 2026-12-26

## Goal

Build ContainerLab, a safe diagnostics and testing workstream on top of LiveContainer.

## Repository

- Fork: https://github.com/rohannk-fun/livecontainer
- Upstream: https://github.com/LiveContainer/LiveContainer
- Working branch: `containerlab/bootstrap`
- Base: `main`
- License: AGPL-3.0

## Scope guardrails

Allowed: read-only runtime diagnostics; synthetic local storage/Keychain isolation tests; container metadata and lifecycle tests; compatibility reporting.

Out of scope: identity/device-fingerprint spoofing, referral/reward farming, eligibility manipulation, anti-fraud evasion, credential extraction, or accessing another app's private data.

## Current state

- [x] Confirmed fork exists and authenticated GitHub connection has push access.
- [x] Inspected upstream README, SwiftUI tab structure, Xcode project, and existing archive/IPA workflow.
- [x] Created `containerlab/bootstrap`.
- [x] Added ContainerLab scope/engineering notes.
- [x] Added compact project handoff file.
- [x] Added a lightweight scope/project validation workflow.
- [x] Add a read-only ContainerLab diagnostics screen to Settings with runtime metadata and synthetic UserDefaults/Keychain round-trip checks.
- [x] Add ContainerBridge phase-one capability registry to Settings, documenting available, partial, and iOS-restricted integrations.
- [x] Add an in-memory URL/file handoff observer that records only scheme/host and timestamp; paths, queries, fragments, and file contents are excluded.
- [ ] Add supported local-notification compatibility diagnostics and further host-side adapters.
- [ ] Expand diagnostics into cross-container isolation tests; current checks only verify safe synthetic-data round trips.
- [ ] Run Xcode archive/IPA workflow and inspect results.
- [ ] Test installation using a supported signing/sideloading route.

## Build notes

The repo already has `.github/workflows/build.yml`, which archives the `LiveContainer` scheme and creates IPA artifacts. Do not add a duplicate archive workflow without a concrete reason. An IPA artifact is not equivalent to a signed, installable app. The lightweight ContainerLab validation workflow passed. ContainerLab diagnostics, the ContainerBridge capability registry, and the first privacy-safe URL/file handoff observer have been pushed. Xcode archive/build verification is still pending. A fallback `containerlab-ipa.yml` workflow now targets GitHub-hosted `macos-15` with Xcode 16.4 and packages an explicitly unsigned IPA. Do not describe it as tested or installable until the artifact exists.

## Context handoff

Read this file and `ContainerLab/README.md` first. ContainerBridge phase 1 includes a capability registry and a host-side handoff observer; it is not a general guest API proxy. The fallback IPA workflow packages the archived app without signing; installation still requires a compatible signing/sideloading tool. Keep future updates short: report only the latest commit, current task, blockers, and next action. Avoid reposting repository history or full source files unless debugging requires them.
