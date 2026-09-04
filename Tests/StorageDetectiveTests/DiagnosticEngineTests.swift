//
//  DiagnosticEngineTests.swift
//  StorageDetectiveTests
//
//  Unit tests for the independent DiagnosticEngine finding evaluations.
//

import XCTest
@testable import Storage_Detective

final class DiagnosticEngineTests: XCTestCase {

    func testEvaluatesLargeVideos() {
        let video = PhotoAssetItem(
            id: "vid_1",
            filename: "drone_4k.mov",
            mediaType: .video,
            pixelWidth: 3840,
            pixelHeight: 2160,
            estimatedSizeBytes: 1_200_000_000 // 1.2 GB
        )

        let findings = DiagnosticEngine.shared.evaluate(
            photos: [video],
            files: [],
            duplicates: []
        )

        XCTAssertTrue(findings.contains(where: { $0.actionType == .reviewVideos }))
        let videoFinding = findings.first(where: { $0.actionType == .reviewVideos })
        XCTAssertEqual(videoFinding?.itemCount, 1)
        XCTAssertEqual(videoFinding?.potentialSavingsBytes, 1_200_000_000)
    }

    func testEvaluatesLargeUserFiles() {
        let file = AnalyzedFileItem(
            name: "archive.zip",
            url: URL(fileURLWithPath: "/path/archive.zip"),
            size: 250_000_000, // 250 MB
            category: .archives
        )

        let findings = DiagnosticEngine.shared.evaluate(
            photos: [],
            files: [file],
            duplicates: []
        )

        XCTAssertTrue(findings.contains(where: { $0.actionType == .reviewLargeFiles }))
        XCTAssertTrue(findings.contains(where: { $0.actionType == .reviewArchives }))
    }

    func testSeverityOrdering() {
        let highVideo = PhotoAssetItem(
            id: "v",
            filename: "huge.mov",
            mediaType: .video,
            estimatedSizeBytes: 4_000_000_000 // 4 GB -> High severity
        )

        let archiveFile = AnalyzedFileItem(
            name: "small_zip.zip",
            url: URL(fileURLWithPath: "/path/small_zip.zip"),
            size: 60_000_000,
            category: .archives
        )

        let findings = DiagnosticEngine.shared.evaluate(
            photos: [highVideo],
            files: [archiveFile],
            duplicates: []
        )

        guard findings.count >= 2 else {
            XCTFail("Expected at least 2 findings")
            return
        }

        XCTAssertGreaterThanOrEqual(findings[0].severity, findings[1].severity)
    }
}
