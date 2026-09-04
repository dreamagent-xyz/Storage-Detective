//
//  StorageCalculationTests.swift
//  StorageDetectiveTests
//
//  Unit tests for ByteCountFormatter extensions, edge cases (0 bytes, 1 byte, 1 TB),
//  and storage overview math.
//

import XCTest
@testable import Storage_Detective

final class StorageCalculationTests: XCTestCase {

    func testByteFormattingEdgeCases() {
        // 0 Bytes
        XCTAssertEqual(ByteFormatter.string(fromByteCount: 0), "0 B")
        XCTAssertEqual(ByteFormatter.string(fromByteCount: -50), "0 B")

        // 1 Byte
        let oneByte = ByteFormatter.string(fromByteCount: 1)
        XCTAssertTrue(oneByte.contains("1") && oneByte.contains("B"))

        // 1 Kilobyte
        let oneKB = ByteFormatter.string(fromByteCount: 1_000)
        XCTAssertTrue(oneKB.contains("kB") || oneKB.contains("KB"))

        // 1 Megabyte
        let oneMB = ByteFormatter.string(fromByteCount: 1_000_000)
        XCTAssertTrue(oneMB.contains("MB"))

        // 1 Gigabyte
        let oneGB = ByteFormatter.string(fromByteCount: 1_000_000_000)
        XCTAssertTrue(oneGB.contains("GB"))

        // 1 Terabyte
        let oneTB = ByteFormatter.string(fromByteCount: 1_000_000_000_000)
        XCTAssertTrue(oneTB.contains("TB"))
    }

    func testSplitValueAndUnit() {
        let (valZero, unitZero) = ByteFormatter.splitValueAndUnit(fromByteCount: 0)
        XCTAssertEqual(valZero, "0")
        XCTAssertEqual(unitZero, "B")

        let (valGB, unitGB) = ByteFormatter.splitValueAndUnit(fromByteCount: 128_000_000_000)
        XCTAssertFalse(valGB.isEmpty)
        XCTAssertEqual(unitGB, "GB")
    }

    func testPercentageFormatting() {
        XCTAssertEqual(ByteFormatter.formatPercentage(0.0), "0.0%")
        XCTAssertEqual(ByteFormatter.formatPercentage(0.5), "50.0%")
        XCTAssertEqual(ByteFormatter.formatPercentage(1.0), "100.0%")
        XCTAssertEqual(ByteFormatter.formatPercentage(-0.2), "0.0%")
        XCTAssertEqual(ByteFormatter.formatPercentage(1.5), "100.0%")
    }

    func testDeviceStorageCalculations() {
        let total: Int64 = 128_000_000_000 // 128 GB
        let available: Int64 = 44_000_000_000 // 44 GB
        let info = DeviceStorageInfo(totalCapacityBytes: total, availableCapacityBytes: available)

        XCTAssertEqual(info.usedCapacityBytes, 84_000_000_000)
        XCTAssertEqual(info.totalCapacityBytes, total)
        XCTAssertEqual(info.availableCapacityBytes, available)

        let fractionUsed = info.usedFraction
        XCTAssertEqual(fractionUsed, 84.0 / 128.0, accuracy: 0.001)

        let fractionAvail = info.availableFraction
        XCTAssertEqual(fractionAvail, 44.0 / 128.0, accuracy: 0.001)
    }

    func testZeroTotalCapacityDeviceStorage() {
        let info = DeviceStorageInfo(totalCapacityBytes: 0, availableCapacityBytes: 0)
        XCTAssertEqual(info.usedCapacityBytes, 0)
        XCTAssertEqual(info.usedFraction, 0.0)
        XCTAssertEqual(info.availableFraction, 0.0)
    }
}
