# Storage Detective Architecture & Technical Design

## Architectural Overview

Storage Detective follows a decoupled, feature-based **MVVM (Model-View-ViewModel)** architecture built with Swift 5.9/6 Concurrency. The core objective of the architecture is to provide high-performance, non-blocking media analysis on iOS devices without exhausting system memory or battery.

```
                  ┌────────────────────────────────────────┐
                  │          SwiftUI Presentation          │
                  │ (Dashboard, Analyze, Photos, Files...) │
                  └───────────────────▲────────────────────┘
                                      │ @EnvironmentObject
                  ┌───────────────────┴────────────────────┐
                  │             AppEnvironment             │
                  │    (Central Reactive State Manager)    │
                  └──────▲────────────▲────────────▲───────┘
                         │            │            │
         ┌───────────────┴──┐  ┌──────┴─────────┐  └────────────────┐
         │ SystemStorageSvc │  │ PhotoLibrarySvc│  │DocAnalysisSvc  │
         │ (URLResourceVals)│  │ (PhotoKit Fast)│  │(Sec-Scoped URL)│
         └──────────────────┘  └───────▲────────┘  └────────────────┘
                                       │
                        ┌──────────────┴──────────────┐
                        │   DuplicateDetectionService │
                        │  (64-bit dHash & Hamming)   │
                        └──────────────┬──────────────┘
                                       │
                        ┌──────────────▼──────────────┐
                        │      DiagnosticEngine       │
                        │ & StorageScoreCalculator    │
                        └─────────────────────────────┘
```

---

## 1. Zero-RAM PhotoKit Processing Pipeline

Loading hundreds or thousands of high-resolution images simultaneously causes immediate memory warnings and process terminations on iOS. Storage Detective prevents this through a multi-tiered pipeline:

1. **Lightweight Metadata Fetch**:
   `PHAsset.fetchAssets(with:options:)` returns lightweight pointers.
2. **Resource Size Querying**:
   Rather than loading image data, `PHAssetResource.assetResources(for: asset)` is inspected directly to extract the exact file size from disk.
3. **Downscaled Thumbnail Fingerprinting**:
   `PHCachingImageManager` requests an 80x80 pixel downscaled thumbnail with `.fastFormat` and `.isNetworkAccessAllowed = false`.
4. **Immediate Deallocation**:
   The thumbnail is converted into a compact 64-bit hexadecimal dHash string and discarded immediately.

---

## 2. Perceptual Hashing (dHash) Algorithm

The duplicate detector employs **Difference Hashing (dHash)**, an algorithm designed for rapid perceptual similarity matching:

1. **Scale**: The image is rendered into a $9 \times 8$ grayscale bitmap (72 pixels total).
2. **Compute Gradients**: For each of the 8 rows, adjacent horizontal pixels are compared ($P[x] > P[x+1]$).
3. **Bit Vector**: 8 rows $\times$ 8 comparisons produce exactly 64 bits ($8$ bytes).
4. **Hamming Distance Comparison**:
   The difference between two image hashes is calculated using bitwise XOR and popcount:
   $$\text{Distance} = \text{popcount}(\text{Hash}_A \oplus \text{Hash}_B)$$
   - $\text{Distance} = 0$: Exact duplicate.
   - $\text{Distance} \le 4$: High perceptual similarity.
   - $\text{Distance} \le 8$: Similar composition.

---

## 3. Security-Scoped Document Traversal

When the user selects an external folder or file using `.fileImporter`:
- Storage Detective accesses the security scope via `url.startAccessingSecurityScopedResource()`.
- A Swift `defer` block ensures `url.stopAccessingSecurityScopedResource()` is called deterministically upon exit.
- `FileManager.default.enumerator(at:includingPropertiesForKeys:options:)` traverses the directory hierarchy safely, skipping hidden files and package internals.

---

## 4. Deterministic Storage Health Score

The **Storage Detective Health Score** ($0 \dots 100$) evaluates analyzed data transparently:
- **Base Score**: $100$
- **Duplicate Penalties**: Deductions scaled from $-3$ to $-18$ points based on duplicate candidate volume.
- **Large File Penalties**: Deductions up to $-20$ points when single files $>100$ MB occupy substantial space.
- **Dormant File Penalties**: Deductions for unaccessed files $>180$ days old.
- **Maintenance Bonus**: Up to $+10$ bonus points awarded for recent user-authorized cleanups.
- **Clamped Range**: $10 \le \text{Score} \le 100$.
