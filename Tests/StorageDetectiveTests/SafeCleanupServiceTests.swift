//
//  SafeCleanupServiceTests.swift
//  StorageDetectiveTests
//
//  Unit tests for cleanup execution plans and safety assertions.
//

import XCTest
@testable import Storage_Detective

final class SafeCleanupServiceTests: XCTestCase {

    func testCleanupExecutionPlanCalculations() {
        let plan = CleanupExecutionPlan(
            photoIdentifiersToDelete: ["id_1", "id_2", "id_3"],
            photoBytes: 45_000_000,
            fileURLsToDelete: [URL(fileURLWithPath: "/tmp/file1.pdf"), URL(fileURLWithPath: "/tmp/file2.zip")],
            fileBytes: 120_000_000,
            category: .documents
        )

        XCTAssertEqual(plan.totalItemCount, 5)
        XCTAssertEqual(plan.totalBytes, 165_000_000)
        XCTAssertEqual(plan.formattedTotalBytes, ByteFormatter.string(fromByteCount: 165_000_000))
    }

    func testEmptyCleanupPlan() {
        let emptyPlan = CleanupExecutionPlan(
            photoIdentifiersToDelete: [],
            photoBytes: 0,
            fileURLsToDelete: [],
            fileBytes: 0,
            category: .other
        )

        XCTAssertEqual(emptyPlan.totalItemCount, 0)
        XCTAssertEqual(emptyPlan.totalBytes, 0)
        XCTAssertEqual(emptyPlan.formattedTotalBytes, "0 B")
    }
}
