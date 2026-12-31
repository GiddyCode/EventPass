# EventPass maintenance

Use Swift, two-space swift-format defaults and focused commits such as fix(routes) or test(ticket). App contains source and fixtures. Register added files with the Xcode target. Keep navigation in Scene.swift, view state in FeedModel, UIKit on MainActor and storage in Tickets. Preserve the cold launch and retry paths.

Build with xcodebuild -scheme EventPass -destination 'generic/platform=iOS Simulator' build. Run ./verify.sh (Tests and Journey) before reporting results. Update PROGRESS.md and affected evidence when behavior or measurements change. Keep fixtures synthetic. Never commit secrets or invent working features, test runs or performance metrics.
