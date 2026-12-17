import Foundation

/// Native device-intelligence contract shared across Amadioha SDKs.
/// Partners attach this payload (or its dictionary form) to `/get-risk`.
/// IP geo / ASN / VPN enrichment is performed server-side — not by this SDK.
public struct DeviceSignals: Codable, Equatable, Sendable {
    /// Stable install-backed ID (hashed). Persists across sessions.
    public var deviceId: String

    /// `mobile` | `tablet` | `web` | `pos`
    public var deviceType: String

    /// e.g. `iOS`
    public var os: String

    /// e.g. `17.2`
    public var osVersion: String

    /// Marketing or raw model, e.g. `iPhone 14` / `iPhone15,2`
    public var model: String

    /// CFBundleShortVersionString
    public var appVersion: String

    /// CFBundleVersion
    public var appBuild: String

    /// SDK release constant
    public var sdkVersion: String

    /// ISO-8601 UTC collect time
    public var collectedAt: String

    /// `wifi` | `cellular` | `wired` | `unknown` | nil
    public var connectionType: String?

    /// Carrier name when available
    public var carrier: String?

    public init(
        deviceId: String,
        deviceType: String,
        os: String,
        osVersion: String,
        model: String,
        appVersion: String,
        appBuild: String,
        sdkVersion: String,
        collectedAt: String,
        connectionType: String? = nil,
        carrier: String? = nil
    ) {
        self.deviceId = deviceId
        self.deviceType = deviceType
        self.os = os
        self.osVersion = osVersion
        self.model = model
        self.appVersion = appVersion
        self.appBuild = appBuild
        self.sdkVersion = sdkVersion
        self.collectedAt = collectedAt
        self.connectionType = connectionType
        self.carrier = carrier
    }

    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case deviceType = "device_type"
        case os
        case osVersion = "os_version"
        case model
        case appVersion = "app_version"
        case appBuild = "app_build"
        case sdkVersion = "sdk_version"
        case collectedAt = "collected_at"
        case connectionType = "connection_type"
        case carrier
    }

    /// Snake_case dictionary for easy merge into risk request bodies.
    public func asDictionary() -> [String: Any] {
        var dict: [String: Any] = [
            "device_id": deviceId,
            "device_type": deviceType,
            "os": os,
            "os_version": osVersion,
            "model": model,
            "app_version": appVersion,
            "app_build": appBuild,
            "sdk_version": sdkVersion,
            "collected_at": collectedAt,
        ]
        if let connectionType { dict["connection_type"] = connectionType }
        if let carrier { dict["carrier"] = carrier }
        return dict
    }

    public func jsonData(pretty: Bool = false) throws -> Data {
        let encoder = JSONEncoder()
        if pretty { encoder.outputFormatting = [.prettyPrinted, .sortedKeys] }
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(self)
    }
}
