# Catalog processing

Xcode 27.0, Debug, iPhone 17 simulator, iOS 26.0, arm64. Run ./verify.sh and locate testDecodePerformance. XCTest wall-clock measurement averaged 0.008 seconds per batch of 500 decodes and validations of the four-event fixture across ten iterations (0.43% relative standard deviation). An earlier run averaged 0.010 seconds with 24.7% variation. No code change to decoding occurred between samples.

File reads occur outside measurement. These results exclude HTTP, UI work and QR rendering. They establish a small-data baseline only. The collection reuses registered cells and applies snapshots without animations. No measured rendering speedup is claimed. For larger catalogs, profile scrolling in Instruments on hardware and compare stable slug plus reconfiguration against whole-value snapshot identity.

The final run including screenshot attachments measured 0.010 seconds per batch with 30% relative standard deviation. Report the observed 8–10 ms range of run averages, not a regression threshold.

On 31 December 2026, the redesigned app's iPhone 17 simulator run averaged 0.009 seconds for the same 500-iteration batch (8.227% relative standard deviation). This is a catalog measurement, not a benchmark of the new artwork or animation.
