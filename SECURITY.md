# Demo trust boundaries

The app requests no personal data or protected permissions. No secrets belong in the repository or EVENTS_URL. Use only a trusted HTTPS catalog. Platform transport security applies. The response is buffered before validation, so a large response can exhaust memory. Production should cap streamed bytes and restrict redirects.

Custom schemes are claimable by other apps. The canonical route only selects an existing event and cannot book. The shared demo service keys on event ID, so reusing IDs across catalogs can retrieve the same reservation. Keychain items are available when unlocked on this device and can persist across reinstall. No recovery or deletion UI exists.

QR data contains a version marker and a random UUID. Screen captures can copy it. Anyone can construct or replay a demo code. Real admission would need authoritative issuance and atomic redemption with explicit expiry and revocation policies. Do not share real tickets or credentials in screenshots or logs.

The Tickets tab queries account names for the dedicated demo Keychain service. Only events in the current catalog are displayed. Opening a listed pass reads its stored value without issuing another. Enlarging the QR does not adjust device brightness or send the payload off device.
