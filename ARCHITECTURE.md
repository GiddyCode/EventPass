# Runtime boundaries

```mermaid
flowchart LR
 Scene --> Coordinator
 Coordinator --> FeedModel
 FeedModel --> Catalog
 Catalog --> JSON[Bundle or URLSession]
 FeedModel -->|Combine| Coordinator
 Coordinator --> Feed
 Feed -->|selection| Coordinator
 Coordinator --> PassPage
 Coordinator --> Tickets
 Tickets --> Keychain
 Tickets --> CoreImage
```

The scene owns one coordinator and navigation stack. FeedModel publishes loading, ready (including empty) or failed on the main actor. Refresh cancels the prior task and checks cancellation before publication. The subscription consumes the emitted value directly because @Published sends before storage changes. Feed renders an immutable snapshot with self-sizing reusable cells. Event identity includes content, so edits become replacements. Duplicate slugs are rejected before snapshot construction.

Catalog.load accepts a bundled array or HTTPS GET returning HTTP 200 with the same UTF-8 JSON. Each record needs a unique lowercase ASCII slug (letters, digits and hyphens, 1–48 characters) and nonblank name, category, time, venue and about fields up to 500 characters. Time is display text. Order comes from the source.

## ADR 1 — Navigation during startup

An event URL can arrive before data. Instead of letting views fetch and push independently, the coordinator holds the latest valid slug until ready, including across a failed fetch and retry. Unknown IDs show an alert. This keeps Back predictable but requires the full catalog for every cold launch. Custom schemes are easy to demo without hosting a domain.

## ADR 2 — Reservation identity

A small demo needs one durable UUID per event. A Keychain insert keyed by service and account avoids a read-before-write race and a database migration. A duplicate triggers a read. An actor serializes storage and owns the reusable rendering context. The coordinator checks the active page after awaiting work so an old result cannot cover a newer route. Leaving mid-booking may still save the pass. There is no inventory or cross-device synchronization.

## ADR 3 — Deployment

One application target with separate unit and UI bundles keeps the dependency graph small. A bundled catalog makes demonstrations reproducible compared with requiring a live host. Injecting a session enables protocol-level tests. Remote mode deliberately surfaces errors to avoid silently displaying stale inventory.

## ADR 4 — Returning to a pass

The original single-stack demo required tapping Book again. A tab controller now sits at the navigation root. Discover and Tickets share Feed and derive snapshots from FeedModel's catalog, date selection and saved ID set. Tickets intersects the current catalog with Keychain account names. Selecting a saved item calls existing, which cannot issue a new pass. The actor reads the UUID only when needed. The date filter operates on the Toronto fixture's display format. A larger catalog should use structured dates and a paginated selector.

UIKit zoom transitions on iOS 18+ connect the tapped poster to details and the pass. Reduce Motion skips the custom zoom and QR fade. Older systems keep standard navigation. A full-screen presentation isolates the QR image without changing display brightness. A custom scheme returns to Discover and clears the stack before resolving the requested ID.
