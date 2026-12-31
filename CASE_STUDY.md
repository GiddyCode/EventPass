# EventPass · From event link to saved pass

Gideon Ogbonna · Independent iOS engineering project

An attendee may arrive through a shared link before a catalog exists in memory. Later, they may return to the same event expecting the original ticket. This project explores how to preserve both expectations within a small UIKit app.

I separated route selection from catalog retrieval. A scene coordinator holds the requested ID while a Combine view model loads typed data. Reusable, self-sizing collection cells display the lineup. Booking inserts a UUID into Keychain under the selected event ID. A duplicate insert retrieves the existing UUID. Core Image renders the payload on demand, avoiding a second store for ticket images.

During verification the app compiled even when the fixture was missing from resources. The bundled-data test now checks a known event. A simulator limitation also prevented Vision from decoding a generated pass. A Core Image detector verified the complete payload. UI automation exercised booking, termination, reopening and reference equality.

The four-event catalog took about 8 ms per 500 decode-and-validation operations in one Debug simulator run. This narrow benchmark supports a reproducible baseline. It says little about scroll performance with remote artwork.

The work demonstrates UIKit layout, reactive state, lifecycle handling, persistence and integration testing. Real issuance would require inventory control, expiry and replay protection. My next validation step would pair physical-device QR scans with VoiceOver testing at large text sizes.

## Redesign · Poster to pass

The first interface exposed an implementation detail. A returning attendee had to book again to retrieve an existing ticket. I separated browsing from retrieval with a Tickets tab, added an explicit View my ticket state, and made saved passes open through a read-only Keychain lookup. Date filtering promotes the first matching event to a full poster. A reusable row keeps the rest of the lineup easy to compare.

Four AI-generated two-colour illustrations give each event a recognizable identity. Live labels keep event data independent from the artwork. Native zoom navigation carries that artwork across screens, while the QR has a quiet zone, an enlarged mode and a readable reference. The simulated ticket stays clearly marked even when enlarged.

![Toronto lineup](Screenshots/feed.png)
