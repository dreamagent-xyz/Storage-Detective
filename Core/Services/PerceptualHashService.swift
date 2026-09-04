//
//  PerceptualHashService.swift
//  Storage Detective
//
//  Computes 64-bit difference hashes (dHash) for fast, privacy-preserving
//  local duplicate photo detection without sending data over network.
//

import Foundation
import CoreGraphics
import UIKit
import os

public struct PerceptualHashService: Sendable {
    public static let shared = PerceptualHashService()

    public init() {}

    /// Computes a 64-bit dHash from a UIImage
    public func computeDHash(for image: UIImage) -> String? {
        guard let cgImage = image.cgImage else { return nil }
        return computeDHash(for: cgImage)
    }

    /// Computes a 64-bit dHash directly from a CGImage
    public func computeDHash(for cgImage: CGImage) -> String? {
        let width = 9
        let height = 8
        let bytesPerPixel = 1
        let bytesPerRow = width * bytesPerPixel
        var rawData = [UInt8](repeating: 0, count: width * height)

        let colorSpace = CGColorSpaceCreateDeviceGray()
        guard let context = CGContext(
            data: &rawData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else {
            return nil
        }

        context.interpolationQuality = .medium
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var hash: UInt64 = 0

        // 8 rows, 8 comparisons per row = 64 bits
        for row in 0..<height {
            let rowOffset = row * width
            for col in 0..<8 {
                let leftPixel = rawData[rowOffset + col]
                let rightPixel = rawData[rowOffset + col + 1]

                if leftPixel > rightPixel {
                    hash |= (UInt64(1) << (row * 8 + col))
                }
            }
        }

        return String(format: "%016llx", hash)
    }

    /// Calculates Hamming distance between two 16-hex-character hashes
    public static func hammingDistance(_ hashA: String, _ hashB: String) -> Int {
        guard hashA.count == 16, hashB.count == 16,
              let valA = UInt64(hashA, radix: 16),
              let valB = UInt64(hashB, radix: 16) else {
            return 64
        }
        return (valA ^ valB).nonzeroBitCount
    }
}
