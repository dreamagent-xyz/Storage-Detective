//
//  DuplicateDetectionTests.swift
//  StorageDetectiveTests
//
//  Unit tests for clustering duplicates, keeper selection priority, and savings calculations.
//

import XCTest
@testable import Storage_Detective

final class DuplicateDetectionTests: XCTestCase {

    func testClusteringExactDuplicates() {
        let asset1 = PhotoAssetItem(
            id: "photo_1",
            filename: "IMG_001.JPG",
            mediaType: .image,
            pixelWidth: 3000,
            pixelHeight: 2000,
            estimatedSizeBytes: 5_000_000,
            perceptualHash: "1111222233334444"
        )

        let asset2 = PhotoAssetItem(
            id: "photo_2",
            filename: "IMG_001_copy.JPG",
            mediaType: .image,
            pixelWidth: 3000,
            pixelHeight: 2000,
            estimatedSizeBytes: 5_000_000,
            perceptualHash: "1111222233334444"
        )

        let assetUnique = PhotoAssetItem(
            id: "photo_3",
            filename: "IMG_002.JPG",
            mediaType: .image,
            pixelWidth: 4000,
            pixelHeight: 3000,
            estimatedSizeBytes: 8_000_000,
            perceptualHash: "ffffaaaabbbbcccc"
        )

        let groups = DuplicateDetectionService.shared.clusterDuplicates(from: [asset1, asset2, assetUnique])

        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.items.count, 2)
        XCTAssertEqual(groups.first?.confidence, .exact)
        XCTAssertEqual(groups.first?.potentialSavingsBytes, 5_000_000)
    }

    func testKeeperSelectionPrioritizesResolutionAndFavorite() {
        let lowRes = PhotoAssetItem(
            id: "low",
            filename: "small.jpg",
            mediaType: .image,
            pixelWidth: 800,
            pixelHeight: 600,
            estimatedSizeBytes: 500_000,
            isFavorite: false,
            perceptualHash: "aaaa0000aaaa0000"
        )

        let highResFavorite = PhotoAssetItem(
            id: "high_fav",
            filename: "master.heic",
            mediaType: .image,
            pixelWidth: 4032,
            pixelHeight: 3024,
            estimatedSizeBytes: 3_500_000,
            isFavorite: true,
            perceptualHash: "aaaa0000aaaa0001" // 1 bit diff
        )

        let groups = DuplicateDetectionService.shared.clusterDuplicates(from: [lowRes, highResFavorite], maxHammingDistance: 4)

        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.suggestedKeeperId, "high_fav")
        XCTAssertEqual(groups.first?.potentialSavingsBytes, 500_000)
    }

    func testNoDuplicatesWhenDistancesExceedThreshold() {
        let itemA = PhotoAssetItem(id: "a", filename: "a.jpg", mediaType: .image, perceptualHash: "0000000000000000")
        let itemB = PhotoAssetItem(id: "b", filename: "b.jpg", mediaType: .image, perceptualHash: "ffffffffffffffff")

        let groups = DuplicateDetectionService.shared.clusterDuplicates(from: [itemA, itemB], maxHammingDistance: 4)
        XCTAssertTrue(groups.isEmpty)
    }
}
