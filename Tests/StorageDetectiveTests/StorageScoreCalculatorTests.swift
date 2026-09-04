//
//  StorageScoreCalculatorTests.swift
//  StorageDetectiveTests
//
//  Unit tests for the explainable 0-100 Storage Detective Score.
//

import XCTest
@testable import Storage_Detective

final class StorageScoreCalculatorTests: XCTestCase {

    func testInitialZeroAnalyzedScore() {
        let result = StorageScoreCalculator.calculate(
            analyzedBytes: 0,
            duplicateBytes: 0,
            duplicateCount: 0,
            largeFileBytes: 0,
            largeFileCount: 0,
            oldFileBytes: 0,
            oldFileCount: 0,
            archiveBytes: 0,
            archiveCount: 0,
            recentCleanupsCount: 0
        )

        XCTAssertEqual(result.score, 100)
        XCTAssertEqual(result.factors.count, 1)
        XCTAssertTrue(result.explanation.contains("Storage Detective was able to analyze"))
    }

    func testScoreDeductionsForDuplicatesAndLargeFiles() {
        let result = StorageScoreCalculator.calculate(
            analyzedBytes: 20_000_000_000,
            duplicateBytes: 1_500_000_000, // >1GB -> -18
            duplicateCount: 15,
            largeFileBytes: 6_000_000_000, // >5GB -> -20
            largeFileCount: 8,
            oldFileBytes: 0,
            oldFileCount: 0,
            archiveBytes: 0,
            archiveCount: 0,
            recentCleanupsCount: 0
        )

        // 100 - 18 - 20 = 62
        XCTAssertEqual(result.score, 62)
        XCTAssertEqual(result.statusTitle, "Fair")
        XCTAssertEqual(result.factors.count, 2)
    }

    func testBonusForRecentCleanups() {
        let resultWithCleanup = StorageScoreCalculator.calculate(
            analyzedBytes: 10_000_000_000,
            duplicateBytes: 600_000_000, // -12
            duplicateCount: 5,
            largeFileBytes: 0,
            largeFileCount: 0,
            oldFileBytes: 0,
            oldFileCount: 0,
            archiveBytes: 0,
            archiveCount: 0,
            recentCleanupsCount: 2 // +6
        )

        // 100 - 12 + 6 = 94
        XCTAssertEqual(resultWithCleanup.score, 94)
        XCTAssertEqual(resultWithCleanup.statusTitle, "Optimal")
        XCTAssertTrue(resultWithCleanup.factors.contains(where: { $0.isPositive }))
    }

    func testScoreClampedToBounds() {
        let heavyDeduction = StorageScoreCalculator.calculate(
            analyzedBytes: 100_000_000_000,
            duplicateBytes: 20_000_000_000,
            duplicateCount: 200,
            largeFileBytes: 50_000_000_000,
            largeFileCount: 50,
            oldFileBytes: 30_000_000_000,
            oldFileCount: 100,
            archiveBytes: 10_000_000_000,
            archiveCount: 30,
            recentCleanupsCount: 0
        )

        XCTAssertGreaterThanOrEqual(heavyDeduction.score, 10)
        XCTAssertLessThanOrEqual(heavyDeduction.score, 100)
    }
}
