# Verification

Run ./verify.sh on macOS with Xcode and an installed iPhone simulator. Set DEVICE_ID to a simulator UDID to override selection. The script runs strict swift-format lint and serial xcodebuild test. Use an English simulator for system dialog labels.

Tests/Checks.swift covers HTTP 200 empty data, 503, offline errors, bundled events, malformed objects, duplicate IDs, URL validation, concurrent reservation reuse and QR decoding. The test-only Keychain account persists between runs. Journey/Flow.swift books from the collection, terminates, opens a pulse URL, compares the visible reference and requests a different event. The ticket test compares the full UUID.

Manual checks remaining include VoiceOver, accessibility text sizes, dark mode, physical QR scanning and locked-device behavior. For remote testing, serve App/events.json over trusted HTTPS, then try an empty array, duplicate IDs and a dropped connection. Verify Refresh or Retry and restore the fixture. No external server, hosted Actions runner or distribution account was used.

## Local result · 30 December 2026

Xcode 27.0, iPhone 17 simulator, iOS 26.0. DEVICE_ID set to the local simulator, ./verify.sh passed strict lint, Debug build, five XCTest cases and one XCUITest with zero failures. After termination XCUIApplication.open selected Midnight Pulse. From its ticket XCUIDevice.shared.system.open selected Form & Field without an explicit relaunch. The screenshots in Screenshots are actual simulator output. Manual simctl links may require tapping Open.

## Poster redesign · 31 December 2026

The expanded UI journey changes dates, restores All, opens Midnight Pulse, reads the reference, enlarges the QR, terminates, follows the cold link and checks View my ticket. It then opens Form & Field by warm link and checks the original reference through Tickets. A simulator with an existing reservation exercises recovery on the first tap. Use a fresh simulator to cover first issuance. UI screenshots are saved as XCTest attachments.

The generic simulator build and ./verify.sh passed on an iPhone 17 simulator with iOS 26.0. Five XCTest cases and the expanded UI journey completed with zero failures. The first event had a saved pass on this simulator.
