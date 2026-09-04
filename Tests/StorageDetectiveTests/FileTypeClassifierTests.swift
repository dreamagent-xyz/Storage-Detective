//
//  FileTypeClassifierTests.swift
//  StorageDetectiveTests
//
//  Unit tests for UniformTypeIdentifiers classification and storage categories.
//

import XCTest
@testable import Storage_Detective

final class FileTypeClassifierTests: XCTestCase {

    func testCategoryClassification() {
        XCTAssertEqual(FileTypeClassifier.category(for: "vacation.heic"), .photos)
        XCTAssertEqual(FileTypeClassifier.category(for: "raw_photo.DNG"), .photos)
        XCTAssertEqual(FileTypeClassifier.category(for: "clip.mp4"), .videos)
        XCTAssertEqual(FileTypeClassifier.category(for: "movie.MOV"), .videos)
        XCTAssertEqual(FileTypeClassifier.category(for: "financial_report.pdf"), .documents)
        XCTAssertEqual(FileTypeClassifier.category(for: "notes.txt"), .documents)
        XCTAssertEqual(FileTypeClassifier.category(for: "backup.zip"), .archives)
        XCTAssertEqual(FileTypeClassifier.category(for: "archive.7z"), .archives)
        XCTAssertEqual(FileTypeClassifier.category(for: "song.mp3"), .audio)
        XCTAssertEqual(FileTypeClassifier.category(for: "podcast.m4a"), .audio)
        XCTAssertEqual(FileTypeClassifier.category(for: "unknown.xyz123"), .other)
        XCTAssertEqual(FileTypeClassifier.category(for: "no_extension"), .other)
    }

    func testLocalizedDescriptions() {
        let pdfDesc = FileTypeClassifier.localizedDescription(for: "document.pdf")
        XCTAssertFalse(pdfDesc.isEmpty)

        let zipDesc = FileTypeClassifier.localizedDescription(for: "archive.zip")
        XCTAssertFalse(zipDesc.isEmpty)
    }
}
