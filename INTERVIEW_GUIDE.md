# Explaining EventPass

“I built an independent UIKit ticketing demo where the same event can be reached by browsing or by launching a URL. Both paths recover a locally issued ticket. I verified the QR payload by decoding it in XCTest.”

## Walkthrough and discussion

1. Start at Scene.swift. Trace willConnectTo and openURLContexts through open and resolve. Why queue a slug? Loading is asynchronous and may fail. A single pending route makes the newest intent win after retry.
2. Open Catalog.swift. Explain how refresh cancels work, why checking cancellation before publishing still matters, and how a URLProtocol stub exercises URLSession without live DNS. An empty array is a valid response. HTTP 503 is recoverable failure.
3. Show Views.swift. Why a diffable snapshot? UIKit computes changes and manages cell reuse. Whole-event hashing is simple here but changing text replaces an item. For pagination use stable IDs and reconfigure changed cells.
4. Show Tickets.swift. What if two tasks book together? Serialized actor calls and Keychain uniqueness converge on one UUID. A failed QR render leaves a recoverable reservation. A distributed inventory service would need a transaction and an idempotency key.
5. Open Tests/Checks.swift and Journey/Flow.swift. Explain why QR existence alone cannot prove payload correctness. Discuss the limits of simulator measurements in PERFORMANCE.md.

## Debugging evidence

Xcode initially classified events.json as source. Moving it into Copy Bundle Resources removed the build warning and the bundle contract test passed. Vision returned error 9 when creating an inference context on the simulator. Switching the test reader to CIDetector preserved exact UUID verification and passed.

## Before presenting

Rehearse Combine publication timing, actor isolation, weak capture ownership, accessibility labels, URL canonicalization and QR quiet zones. Be ready to explain why a copied UUID does not prove admission and why HTTPS alone cannot guarantee valid event data.

## Design review

Why did a persistence feature need a UX change? The original booking action could recover a stored UUID, yet the user had no way to see that before tapping. Compare model.saved, Tickets.existing and the two routes into openTicket. Explain why a saved ticket still depends on the current catalog in remote mode.

A redesigned pass crashed when its QR height constraint referenced an unrelated view hierarchy. The simulator exception pointed to PassPage.init. The fix inserts the image into the stack before activating its constraint. Flow exercises the pass, enlargement and reopening paths.
