# EventPass

[![iOS](https://github.com/GiddyCode/EventPass/actions/workflows/ios.yml/badge.svg)](https://github.com/GiddyCode/EventPass/actions/workflows/ios.yml)
![UIKit](https://img.shields.io/badge/UIKit-iOS%2017%2B-indigo)

An independent iPhone project by [Gideon Ogbonna](https://gideonogbonna.dev) · [GitHub](https://github.com/GiddyCode). Explore four fictional Toronto events, reserve a simulated ticket and reopen its QR code after relaunch.

## Run

Open `EventPass.xcodeproj` in Xcode (tested toolchain 27.0), select EventPass and an iOS 17+ iPhone simulator, then press ⌘R. No packages, credentials or server required. Choose Midnight Pulse → Book demo ticket. Open Tickets to retrieve the pass, or return to Midnight Pulse and tap View my ticket. Tap the QR code to enlarge it.

The January selector filters the Toronto lineup by day. The four AI-generated posters are bundled locally. Tickets displays reservations for events in the loaded catalog.

With one simulator running, try these commands from the repository root.

```sh
xcrun simctl terminate booted dev.gideonogbonna.EventPass
xcrun simctl openurl booted eventpass://event/form
xcrun simctl openurl booted eventpass://event/blue
xcrun simctl io booted screenshot detail.png
./verify.sh
```

Use the Run scheme's environment variables to optionally set EVENTS_URL to a trusted HTTPS endpoint serving the same JSON as [the fixture](App/events.json). The .env.example file documents the variable. Xcode does not load it automatically. Keep IDs stable and dates within January 2027 Toronto time. Remote failures show Retry. Remove the variable for offline mode.

Swift and UIKit power a diffable collection view. Combine connects feed state to a scene coordinator. URLSession retrieves remote data, Keychain saves local reservations and Core Image generates passes. See [architecture](ARCHITECTURE.md), [tests](TESTING.md), [performance](PERFORMANCE.md), [security](SECURITY.md) and [portfolio](CAREER.md).

## Device and distribution

Select your team and unique bundle identifier under Signing & Capabilities, connect a developer-enabled iPhone and run. Before distribution, provide icons, review privacy and signing, test hardware scanning and replace simulated issuance for any real admission use. Select Any iOS Device, Product → Archive (Release), validate in Organizer, then distribute via App Store Connect for TestFlight with an authorized developer account. No distribution configured.

Backlog includes localized dates, verified universal links and server-side redemption. All rights reserved. No open-source license selected.

## Simulator captures

<img src="Screenshots/feed.png" width="220" alt="Toronto discovery feed"> <img src="Screenshots/warm.png" width="220" alt="Form and Field details"> <img src="Screenshots/ticket.png" width="220" alt="Simulated QR ticket">

[Cold link result](Screenshots/cold.png) · [Case study](CASE_STUDY.md) · [Interview guide](INTERVIEW_GUIDE.md)
