import Foundation

/// Public entry point for the Amadioha Swift device-intelligence SDK.
///
/// Usage:
/// ```swift
/// AmadiohaDeviceIntelligence.start()
/// let signals = AmadiohaDeviceIntelligence.collect()
/// // merge signals.asDictionary() into your /get-risk body
/// ```
public enum AmadiohaDeviceIntelligence {
    /// SDK semver — also embedded on every `DeviceSignals` payload.
    public static var version: String { DeviceCollector.sdkVersion }

    /// Begin path monitoring so `connection_type` is available on collect.
    public static func start() {
        DeviceCollector.shared.startNetworkMonitoring()
    }

    /// Collect the native device-intelligence contract.
    public static func collect() -> DeviceSignals {
        DeviceCollector.shared.collect()
    }
}
