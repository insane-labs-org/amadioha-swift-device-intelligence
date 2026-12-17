import Foundation
#if canImport(UIKit)
import UIKit
#endif
#if canImport(Network)
import Network
#endif
#if canImport(CoreTelephony)
import CoreTelephony
#endif

/// Collects the Amadioha native device-intelligence contract on Apple platforms.
public final class DeviceCollector: @unchecked Sendable {
    public static let shared = DeviceCollector()

    public static let sdkVersion = "0.1.0"

    private let pathMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "io.amadioha.device-intelligence.path")
    private var latestConnectionType: String = "unknown"
    private var started = false

    public init() {}

    /// Start optional path monitoring for connection_type. Safe to call once at app launch.
    public func startNetworkMonitoring() {
        guard !started else { return }
        started = true
        pathMonitor.pathUpdateHandler = { [weak self] path in
            guard let self else { return }
            if path.usesInterfaceType(.wifi) {
                self.latestConnectionType = "wifi"
            } else if path.usesInterfaceType(.cellular) {
                self.latestConnectionType = "cellular"
            } else if path.usesInterfaceType(.wiredEthernet) {
                self.latestConnectionType = "wired"
            } else if path.status == .satisfied {
                self.latestConnectionType = "unknown"
            } else {
                self.latestConnectionType = "unknown"
            }
        }
        pathMonitor.start(queue: monitorQueue)
    }

    /// Collect current device signals. Call `startNetworkMonitoring()` earlier for better connection_type.
    public func collect() -> DeviceSignals {
        if !started {
            startNetworkMonitoring()
            // Brief sync window is best-effort; path may still be "unknown" on first call.
        }

        return DeviceSignals(
            deviceId: DeviceIDStore.hashedDeviceId(),
            deviceType: Self.resolveDeviceType(),
            os: Self.resolveOSName(),
            osVersion: Self.resolveOSVersion(),
            model: Self.resolveModel(),
            appVersion: Self.resolveAppVersion(),
            appBuild: Self.resolveAppBuild(),
            sdkVersion: Self.sdkVersion,
            collectedAt: Self.iso8601Now(),
            connectionType: latestConnectionType,
            carrier: Self.resolveCarrier()
        )
    }

    // MARK: - Platform helpers

    private static func resolveDeviceType() -> String {
        #if os(iOS)
        switch UIDevice.current.userInterfaceIdiom {
        case .phone: return "mobile"
        case .pad: return "tablet"
        case .mac: return "web"
        case .tv, .carPlay, .vision: return "mobile"
        @unknown default: return "mobile"
        }
        #elseif os(macOS)
        return "web"
        #else
        return "mobile"
        #endif
    }

    private static func resolveOSName() -> String {
        #if os(iOS)
        return UIDevice.current.systemName
        #elseif os(macOS)
        return "macOS"
        #else
        return "Unknown"
        #endif
    }

    private static func resolveOSVersion() -> String {
        #if os(iOS)
        return UIDevice.current.systemVersion
        #elseif os(macOS)
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
        #else
        return "0"
        #endif
    }

    private static func resolveModel() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        let identifier = mirror.children.reduce(into: "") { result, element in
            guard let value = element.value as? Int8, value != 0 else { return }
            result.append(Character(UnicodeScalar(UInt8(value))))
        }
        return mapMarketingName(identifier) ?? (identifier.isEmpty ? "Unknown" : identifier)
    }

    /// Minimal marketing-name map; unknown identifiers fall back to raw machine id.
    private static func mapMarketingName(_ identifier: String) -> String? {
        let map: [String: String] = [
            "iPhone14,7": "iPhone 14",
            "iPhone14,8": "iPhone 14 Plus",
            "iPhone15,2": "iPhone 14 Pro",
            "iPhone15,3": "iPhone 14 Pro Max",
            "iPhone15,4": "iPhone 15",
            "iPhone15,5": "iPhone 15 Plus",
            "iPhone16,1": "iPhone 15 Pro",
            "iPhone16,2": "iPhone 15 Pro Max",
            "iPad13,18": "iPad (10th generation)",
            "iPad14,1": "iPad mini (6th generation)",
        ]
        return map[identifier]
    }

    private static func resolveAppVersion() -> String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
    }

    private static func resolveAppBuild() -> String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "0"
    }

    private static func resolveCarrier() -> String? {
        #if canImport(CoreTelephony) && os(iOS)
        let info = CTTelephonyNetworkInfo()
        if let providers = info.serviceSubscriberCellularProviders {
            let names = providers.values.compactMap { $0.carrierName }.filter { !$0.isEmpty }
            return names.first
        }
        return info.subscriberCellularProvider?.carrierName
        #else
        return nil
        #endif
    }

    private static func iso8601Now() -> String {
        ISO8601DateFormatter().string(from: Date())
    }
}
