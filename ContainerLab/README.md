# ContainerLab

ContainerLab is a diagnostics and testability workstream for this LiveContainer fork.

## Scope

- Inspect the host app's own runtime and OS version.
- Run clearly labeled, local-only storage and Keychain isolation checks with synthetic test values.
- Show container metadata already exposed by LiveContainer's supported APIs.
- Verify that create, duplicate, and reset operations behave predictably in a controlled test setup.
- Record compatibility results without collecting personal data.

## Explicit non-goals

ContainerLab does not implement identity spoofing, device-fingerprint manipulation, referral/reward farming, account eligibility manipulation, or anti-fraud evasion. It must not inspect, export, or display credentials or another app's private data.

## Development principles

1. Prefer read-only diagnostics.
2. Use synthetic values such as `containerlab.test.<UUID>` for storage checks.
3. Never log secrets, tokens, cookies, account identifiers, or Keychain values.
4. Make destructive tests opt-in, clearly labeled, and limited to ContainerLab-owned test data.
5. Keep changes isolated from LiveContainer's app-launch and signing paths.
6. Preserve upstream behavior unless a change is necessary for a documented diagnostic.

## Build

The upstream repository already includes an Xcode archive/IPA workflow at `.github/workflows/build.yml`. Pushes and pull requests run that workflow. Unsigned or ad-hoc artifacts are not automatically installable on a stock iPhone; installation still requires a compatible signing and sideloading path.

## License

This fork retains the upstream AGPL-3.0 license. Distributed modified builds must comply with its source and notice requirements.
