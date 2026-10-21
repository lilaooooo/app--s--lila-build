# Settle

iOS app. The full build spec is **[SPEC.md](SPEC.md)** — read it before changing anything.

- Build in the phases in SPEC.md section 13. Stop at the end of each phase and run its checks.
- Section 8 (privacy and security rules) is a hard requirement. If a task seems to need one changed, stop and ask.
- Sample data is in SPEC.md section 12. No real AI service before phase 4.
- Prefer Apple frameworks. No new package without asking.

## Commands

```sh
open Settle.xcodeproj            # Xcode 16+ required

# build and test from the terminal
xcodebuild -scheme Settle -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
xcodebuild -scheme Settle -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test

# syntax-only check, works without Xcode (no type checking, no SDK)
find Settle -name '*.swift' -print0 | xargs -0 swiftc -parse
```

## State

Phase 1 written but **never compiled** — this machine has Command Line Tools only, no Xcode,
no iOS SDK, no simulators. Everything has passed `swiftc -parse` and nothing more.
Install Xcode, then build and fix before trusting any of it.
