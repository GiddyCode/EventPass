#!/bin/bash
set -euo pipefail
xcrun swift-format lint --strict -r App Tests Journey
device=${DEVICE_ID:-$(xcrun simctl list devices available -j | python3 -c 'import json,sys
print(next(d["udid"] for k,devices in sorted(json.load(sys.stdin)["devices"].items(),reverse=True) if "iOS" in k for d in devices if d["name"].startswith("iPhone")))')}
xcodebuild -scheme EventPass -destination "platform=iOS Simulator,id=$device" -derivedDataPath DerivedData -parallel-testing-enabled NO test
