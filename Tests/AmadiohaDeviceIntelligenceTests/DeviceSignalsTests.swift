import XCTest
@testable import AmadiohaDeviceIntelligence

final class DeviceSignalsTests: XCTestCase {
    func testCollectReturnsContractFields() {
        AmadiohaDeviceIntelligence.start()
        let signals = AmadiohaDeviceIntelligence.collect()

        XCTAssertFalse(signals.deviceId.isEmpty)
        XCTAssertEqual(signals.deviceId.count, 64, "hashed device_id should be sha256 hex")
        XCTAssertFalse(signals.deviceType.isEmpty)
        XCTAssertFalse(signals.os.isEmpty)
        XCTAssertFalse(signals.osVersion.isEmpty)
        XCTAssertFalse(signals.model.isEmpty)
        XCTAssertEqual(signals.sdkVersion, AmadiohaDeviceIntelligence.version)
        XCTAssertFalse(signals.collectedAt.isEmpty)
    }

    func testDeviceIdStableAcrossCollectCalls() {
        let a = AmadiohaDeviceIntelligence.collect().deviceId
        let b = AmadiohaDeviceIntelligence.collect().deviceId
        XCTAssertEqual(a, b)
    }

    func testAsDictionaryUsesSnakeCaseKeys() {
        let signals = AmadiohaDeviceIntelligence.collect()
        let dict = signals.asDictionary()
        XCTAssertNotNil(dict["device_id"])
        XCTAssertNotNil(dict["device_type"])
        XCTAssertNotNil(dict["os_version"])
        XCTAssertNotNil(dict["sdk_version"])
        XCTAssertNotNil(dict["collected_at"])
    }

    func testJSONEncodingUsesSnakeCase() throws {
        let signals = AmadiohaDeviceIntelligence.collect()
        let data = try signals.jsonData()
        let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        XCTAssertNotNil(obj?["device_id"])
        XCTAssertNil(obj?["deviceId"])
    }
}
