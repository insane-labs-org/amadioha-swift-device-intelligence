# Amadioha Swift Device Intelligence

Native **iOS / macOS** SDK that collects the Amadioha device-intelligence contract for fraud risk scoring.

IP geo / ASN / VPN enrichment is **server-side** (integrated engine). This SDK only collects on-device signals.

## Contract (`DeviceSignals`)

| Field | JSON key | Source |
|-------|----------|--------|
| Stable device id (hashed) | `device_id` | Keychain UUID → SHA-256 |
| Device type | `device_type` | `mobile` / `tablet` / … |
| OS | `os` | UIDevice / ProcessInfo |
| OS version | `os_version` | UIDevice / ProcessInfo |
| Model | `model` | `uname` (+ marketing map) |
| App version | `app_version` | CFBundleShortVersionString |
| App build | `app_build` | CFBundleVersion |
| SDK version | `sdk_version` | `0.1.0` |
| Collected at | `collected_at` | ISO-8601 UTC |
| Connection | `connection_type` | NWPathMonitor (optional) |
| Carrier | `carrier` | CoreTelephony (optional) |

## Install (Swift Package Manager)

```swift
dependencies: [
  .package(url: "https://github.com/insane-labs-org/amadioha-swift-device-intelligence.git", from: "0.1.0")
]
```

In Xcode: **File → Add Package Dependencies…** → paste the same URL → add product `AmadiohaDeviceIntelligence`.

## Usage

```swift
import AmadiohaDeviceIntelligence

// App launch
AmadiohaDeviceIntelligence.start()

// Before POST /api/v1/get-risk (same request — no separate store API)
let signals = AmadiohaDeviceIntelligence.collect()
var body: [String: Any] = [ /* transaction fields */ ]
body["device"] = signals.asDictionary()
body["device_id"] = signals.deviceId
body["device_type"] = signals.deviceType
```

Integrated Amadioha accepts the nested `device` object, upserts `customer_devices`, and returns `device` + `network` on the risk response.

## Native contract parity

This package is the **Swift** implementation of the shared Amadioha native contract.  
Android (Kotlin) and Flutter / React Native wrappers should emit the same JSON keys.

## License

Proprietary — Insane Labs / Amadioha.
