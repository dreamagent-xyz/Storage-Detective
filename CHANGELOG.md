# Changelog

All notable changes to **Storage Detective** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-09-04

### Added
- **Storage Overview**: Legitimate hardware-level total, used, and available space queried via Foundation `URLResourceValues` and `FileManager`.
- **PhotoKit Diagnostics**: Zero-RAM metadata querying for images, large videos (>100MB, >500MB, >1GB), and screenshots.
- **Duplicate & Similar Photo Finder**: Local 64-bit dHash perceptual fingerprinting with Hamming distance clustering and suggested keeper tags.
- **Security-Scoped Folder Scanner**: Recursive folder and document analysis via Document Picker with automatic resource access deallocation.
- **Large & Dormant File Analysis**: Comprehensive size-tier filters (>10MB to >1GB) and age-tier filters (>30d, >90d, >180d, >1y).
- **Storage Detective Health Score**: Transparent 0-100 score with deterministic "Why this score?" factor explanations.
- **Safe Cleanup Center**: Two-step deletion verification with PhotoKit system alerts and on-device audit logging.
- **Historical Trends**: Swift Charts tracking analyzed storage over time and space reclaimed.
- **Privacy Center & Lock**: LocalAuthentication Face ID/Touch ID App Lock and complete data erasure controls.
- **Diagnostic Export**: Multi-format export in Markdown, JSON, and CSV via iOS ShareLink.
- **WidgetKit**: Small and medium Home Screen widgets for analyzed footprint and cleanup opportunities.
- **Automated Test Suite**: Unit tests covering byte math, hashing, duplicate clustering, score bounds, and UI navigation tests.
