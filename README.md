# Storage Detective

**Find What's Taking Your Space**

[![iOS](https://img.shields.io/badge/iOS-17.0%2B-blue.svg?style=flat&logo=apple)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9%20%7C%206.0-orange.svg?style=flat&logo=swift)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Native-purple.svg?style=flat)](https://developer.apple.com/xcode/swiftui/)
[![Privacy First](https://img.shields.io/badge/Privacy-100%25%20Offline-success.svg?style=flat&logo=icloud)](PRIVACY.md)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Storage Detective** is a professional, native iOS diagnostic utility designed to help iPhone and iPad users understand, analyze, organize, and reclaim storage usage honestly.

Unlike deceptive "cleaner" apps that fabricate system storage numbers or promise impossible cache clearing, Storage Detective operates in **strict compliance with Apple's sandbox architecture**. It relies only on public Apple APIs, analyzes only user-authorized media and files, and never makes destructive modifications without explicit, step-by-step user confirmation.

---

## Key Features

### 1. Legitimate Device Storage Overview
- Real physical device capacity and available free space queried directly through Foundation's `URLResourceValues` (`.volumeTotalCapacityKey`, `.volumeAvailableCapacityForImportantUsageKey`) and `FileManager`.
- **Zero Fabricated Data**: Clear, transparent distinction between whole-device hardware numbers and user-authorized analyzed data.

### 2. Photo & Video Storage Diagnostics
- **PhotoKit Integration**: Lightweight metadata scanning with zero unnecessary RAM overhead. Reads media dimensions, capture dates, and exact resource file sizes without loading high-resolution assets into memory.
- **Large Video Discovery**: Identify high-bitrate and 4K video clips exceeding 100 MB, 500 MB, or 1 GB.
- **Screenshot Organizer**: Chronologically groups transient screenshots with bulk review and monthly filters.

### 3. Perceptual Duplicate Photo Finder
- **64-bit dHash (Difference Hash)**: Local, privacy-preserving perceptual fingerprinting. Compares pixel gradients on tiny thumbnails to group exact and near-duplicate photos regardless of minor recompression or edits.
- **Suggested Keepers**: Suggests preserving the highest resolution or favorite photo, while keeping the user in full control. **No automated deletions.**

### 4. User-Authorized Document & Folder Scanner
- **Security-Scoped Folder Traversal**: Select any directory (e.g., Downloads, iCloud Drive, or local app documents) via iOS Document Picker.
- **Recursive Metadata Scan**: Inspects file sizes, modification dates, and Uniform Type Identifiers (`UTType`).

### 5. Large & Dormant File Analysis
- **Large File Finder**: Tiers (>10 MB, >50 MB, >100 MB, >500 MB, >1 GB) with sorting by size, age, or type.
- **Old Files Scanner**: Discovers files unaccessed for >30 days, >90 days, >180 days, or >1 year.

### 6. Storage Detective Score (0 – 100)
- Explainable storage health score calculated from deterministic factors (duplicate accumulation, dormant downloads, large archives) with a detailed **"Why this score?"** breakdown.

### 7. Safe Cleanup Center
- **Two-Step Verification**: Every cleanup shows the exact file count, filenames, and byte sum.
- **PhotoKit Trash Safety**: Photo deletions trigger Apple's official system confirmation dialog and move items to "Recently Deleted" for 30-day safety.
- **Audit Logging**: Every completed cleanup is recorded in a persistent on-device audit trail.

### 8. Storage History & Trend Charts
- Interactive Swift Charts displaying analyzed storage trends over time.
- Space reclaimed tracking across past cleanup actions.

### 9. Privacy Center & Biometric Lock
- Optional **Face ID / Touch ID App Lock** using `LocalAuthentication`.
- Full data wipe control: delete all snapshots and cached metadata in one tap.

### 10. Multi-Format Report Export
- Export comprehensive storage audit summaries in **Markdown (PDF-ready)**, **JSON**, and **CSV** via native iOS ShareLink.

### 11. WidgetKit Integration
- Small and medium Home Screen widgets tracking analyzed storage, score, and potential cleanup opportunities.

---

## Important: iOS Platform Limitations & Sandbox Policy

Third-party applications on iOS operate strictly within Apple's security sandbox. In accordance with App Store Review Guidelines:

> **Storage Detective NEVER:**
> - Accesses other applications' private sandboxes or system application containers.
> - Scrapes or automates Apple's Settings app.
> - Claims to measure Apple's internal "System Data" or "Other" categories.
> - Fabricates storage metrics or presents fake cleanup animations.
> - Uses private or undocumented APIs.

Categories that iOS does not expose to third-party applications are explicitly labeled:
`"Not accessible to third-party apps"`.

---

## Technical Stack

| Area | Technology |
| :--- | :--- |
| **Platform** | iOS 17.0+ (iPhone & iPad) |
| **Language** | Swift 5.9 / Swift 6 Concurrency (`@MainActor`, `actor`, `Sendable`) |
| **User Interface** | SwiftUI, SF Symbols, Dynamic Type |
| **Visualizations** | Swift Charts |
| **Media & Files** | PhotoKit (`PHPhotoLibrary`, `PHCachingImageManager`), UniformTypeIdentifiers (`UTType`) |
| **Biometrics** | LocalAuthentication (`LAContext` for Face ID / Touch ID) |
| **Widgets** | WidgetKit (`StaticConfiguration`, `TimelineProvider`) |
| **Logging** | OSLog (`Logger`) |
| **Persistence** | Secure local atomic file persistence & UserDefaults |

---

## Project Structure

```
StorageDetective/
├── StorageDetective.xcodeproj/     # Native Xcode project file & shared schemes
├── App/
│   ├── StorageDetectiveApp.swift   # Main SwiftUI App lifecycle & tab view
│   ├── AppEnvironment.swift        # Central observable state coordinator
│   ├── Info.plist                  # Privacy descriptions (Photos, Face ID)
│   └── StorageDetective.entitlements
├── Core/
│   ├── Models/                     # Core data structures (Snapshots, Assets, Groups)
│   ├── Services/                   # PhotoKit, Filesystem, Duplicate Hashing, Diagnostics
│   ├── Storage/                    # History repository and snapshot persistence
│   ├── Diagnostics/                # Storage Detective 0-100 Score Calculator
│   └── Utilities/                  # ByteCountFormatter, Date extensions, UTType classifier
├── Components/                     # Reusable UI components (StorageRing, Cards, Sheets)
├── Features/
│   ├── Dashboard/                  # Storage Overview, quick actions, score breakdown
│   ├── Analyze/                    # Deep PhotoKit scanner and folder importer
│   ├── Photos/                     # Media browser, duplicate photo review, screenshots
│   ├── Files/                      # Large file finder, dormant files, type explorer
│   ├── Cleanup/                    # Safe Cleanup Center and success summaries
│   ├── History/                    # Swift Charts trend analysis and audit log
│   ├── Reports/                    # Markdown/JSON/CSV report generator
│   ├── Settings/                   # Appearance, Face ID lock, Privacy Center
│   └── Onboarding/                 # 4-step transparency onboarding flow
├── Widgets/                        # WidgetKit small and medium widgets
├── Resources/                      # Assets.xcassets, LaunchScreen.storyboard
├── Tests/
│   ├── StorageDetectiveTests/      # Extensive unit tests (calculations, hashing, scoring)
│   └── StorageDetectiveUITests/    # UI automated navigation tests
└── Documentation/                  # Architecture, Privacy, Security, and Build guides
```

---

## Building and Running

### Prerequisites
- Mac running macOS Sonoma 14.0 or later
- Xcode 15.0 or later
- iOS 17.0+ device or simulator

### Steps
1. Clone the repository:
   ```bash
   git clone https://github.com/example/storage-detective.git
   cd "storage-detective"
   ```
2. Open `StorageDetective.xcodeproj` in Xcode:
   ```bash
   open StorageDetective.xcodeproj
   ```
3. Select the `StorageDetective` scheme and target device (iPhone 15/16 Simulator or physical device).
4. Press `Cmd + B` to build, or `Cmd + R` to run.
5. Press `Cmd + U` to execute the unit and UI test suite.

For archiving and IPA creation, see [BUILDING.md](Documentation/BUILDING.md).

---

## Privacy Policy

Storage Detective is **privacy-first and offline-first**:
- No user accounts, registration, or logins required.
- No analytics or tracking SDKs.
- Zero network requests for core storage analysis.
- PhotoKit analysis reads only metadata locally on device.

Read our complete policy at [PRIVACY.md](Documentation/PRIVACY.md).

---

## Contributing

Contributions that adhere to Apple's Human Interface Guidelines and Sandbox compliance are welcome. Please read [CONTRIBUTING.md](Documentation/CONTRIBUTING.md) for details on code style and testing requirements.

---

## License

Storage Detective is open-source software released under the [MIT License](LICENSE).
