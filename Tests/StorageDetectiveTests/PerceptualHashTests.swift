//
//  PerceptualHashTests.swift
//  StorageDetectiveTests
//
//  Unit tests for dHash 64-bit perceptual hashing and Hamming distance calculations.
//

import XCTest
@testable import Storage_Detective

final class PerceptualHashTests: XCTestCase {

    func testHammingDistanceIdentical() {
        let hash = "0123456789abcdef"
        let distance = PerceptualHashService.hammingDistance(hash, hash)
        XCTAssertEqual(distance, 0, "Identical hashes must have 0 Hamming distance.")
    }

    func testHammingDistanceSingleBitDifference() {
        let hashA = "0000000000000000"
        let hashB = "0000000000000001" // diff in 1 bit
        let distance = PerceptualHashService.hammingDistance(hashA, hashB)
        XCTAssertEqual(distance, 1)
    }

    func testHammingDistanceCompletelyFlipped() {
        let hashA = "0000000000000000"
        let hashB = "ffffffffffffffff" // all 64 bits flipped
        let distance = PerceptualHashService.hammingDistance(hashA, hashB)
        XCTAssertEqual(distance, 64)
    }

    func testHammingDistanceKnownPairs() {
        let hashA = "a0f0a0f0a0f0a0f0"
        let hashB = "a0f0a0f0a0f0a0f1"
        let distance = PerceptualHashService.hammingDistance(hashA, hashB)
        XCTAssertEqual(distance, 1)
    }

    func testInvalidHashLengthGracefulFallback() {
        let invalidShort = "abc"
        let normal = "0123456789abcdef"
        let distance = PerceptualHashService.hammingDistance(invalidShort, normal)
        XCTAssertEqual(distance, 64, "Invalid hash string length should default safely to max distance.")
    }
}
