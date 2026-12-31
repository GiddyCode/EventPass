# Gideon Ogbonna · EventPass

## Independent project for résumé

Native iPhone event discovery and simulated ticket booking with persistent, scannable demo passes.

- Built a programmatic UIKit discovery feed with self-sizing UICollectionView cells and diffable snapshots backed by a Combine view model.
- Designed a scene coordinator that defers incoming event links until data is available and restores a predictable navigation stack.
- Implemented idempotent local reservations using a Swift actor and Keychain, then verified Core Image QR payloads through automated decoding.
- Automated booking and relaunch checks in XCUITest and exercised URLSession failures through URLProtocol stubs.

ATS terms include Swift, UIKit, iOS, Combine, MVVM, Coordinator, UICollectionView, URLSession, Keychain, Core Image, Swift Concurrency, XCTest, XCUITest and GitHub Actions.

Relevant Canadian role searches include iOS Developer, UIKit Developer, Swift Developer, Mobile Software Engineer and Senior iOS Engineer. This sample demonstrates design and testing judgment. Commercial delivery, leadership and tenure require separate employment evidence.

## Portfolio entry

**EventPass** — Browse Toronto events and retrieve a saved demo ticket from a shared event link.

I built an iPhone app that combines a UIKit discovery feed, event details and local QR ticketing. The challenge was handling a launch link while the event catalog was still loading. I used a scene coordinator to wait for the Combine state update and a Keychain record to preserve the reservation across launches. On an iPhone 17 simulator, automated tests verified reference reuse and decoded the generated QR payload.

Stack and features are listed above. Repository [EventPass](https://github.com/GiddyCode/EventPass) · Demo [insert recording URL]. Show the discovery feed, linked detail and synthetic QR pass with its demo label visible.

## GitHub

Description — Native UIKit event discovery with deep links, Keychain-backed demo bookings and Core Image QR passes.

Topics — swift, ios, uikit, combine, mvvm, xctest, deep-linking, github-actions

Suggested v0.1 release notes — Includes four offline fixtures, optional HTTPS catalog, direct event navigation, repeatable demo reservations and automated simulator checks. No payment or venue redemption. Use the platform badge in README. The README links to the iOS workflow.

## 45-second recording

- 0–10s — “Here is EventPass, a native UIKit app. These four fictional events load locally so I can demonstrate it offline.”
- 10–22s — Open Midnight Pulse and book. “Core Image generates this demo pass from a UUID stored in Keychain.”
- 22–35s — Terminate and open the pulse link. “The coordinator waits for the catalog. View my ticket shows the same reference. I can also open it from Tickets.”
- 35–45s — Show Checks.swift. “These tests exercise offline requests, duplicate reservations and the actual encoded QR value.”
