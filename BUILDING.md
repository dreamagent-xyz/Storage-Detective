# Building & Packaging Storage Detective

This document details how to build, test, archive, and export a release IPA for **Storage Detective**.

---

## 1. System Requirements

- **macOS**: Sonoma 14.0 or later
- **Xcode**: 15.0 or later (Xcode 15.2+ recommended)
- **Command Line Tools**: Installed via `xcode-select --install`
- **Target OS**: iOS 17.0 or later

---

## 2. Opening the Project

1. Clone the repository to your local Mac:
   ```bash
   git clone https://github.com/example/storage-detective.git
   cd "storage-detective"
   ```
2. Open `StorageDetective.xcodeproj` in Xcode:
   ```bash
   open StorageDetective.xcodeproj
   ```

---

## 3. Code Signing Configuration

1. In Xcode's Project Navigator, select the root **StorageDetective** project.
2. Under **Targets**, select **StorageDetective**.
3. Open the **Signing & Capabilities** tab.
4. Check **Automatically manage signing**.
5. Select your active **Apple Developer Team** in the Team dropdown.
6. Verify or adjust the **Bundle Identifier** (e.g. `com.yourcompany.storagedetective`).
7. Repeat the team selection for **StorageDetectiveTests** and **StorageDetectiveUITests**.

> [!CAUTION]
> Never commit private signing certificates, `.p12` files, or provisioning profiles to Git.

---

## 4. Building for Debugging

To compile and launch on a simulator:
- Scheme: `StorageDetective`
- Destination: `iPhone 15 Pro` (or any iOS 17+ device/simulator)
- Shortcut: `Cmd + R` (or `Product > Run`)

Via CLI:
```bash
xcodebuild build \
  -project StorageDetective.xcodeproj \
  -scheme StorageDetective \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=latest' \
  -configuration Debug
```

---

## 5. Running the Test Suite

To run all unit and UI test plans:
- Shortcut: `Cmd + U` (or `Product > Test`)

Via CLI:
```bash
xcodebuild test \
  -project StorageDetective.xcodeproj \
  -scheme StorageDetective \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=latest'
```

---

## 6. Archiving a Release Build

1. Set the destination to **Any iOS Device (arm64)**.
2. Select **Product > Archive**.
3. Once the build completes, Xcode's **Organizer** window will appear with your archive.

Via CLI:
```bash
xcodebuild archive \
  -project StorageDetective.xcodeproj \
  -scheme StorageDetective \
  -configuration Release \
  -archivePath ./build/StorageDetective.xcarchive
```

---

## 7. Exporting an IPA

### Via Xcode Organizer GUI:
1. In Organizer, select the newly generated archive.
2. Click **Distribute App**.
3. Choose your distribution method (**App Store Connect**, **Ad Hoc**, **Enterprise**, or **Development**).
4. Follow the signing prompts and choose an export directory to receive the `.ipa` package.

### Via Command Line (`xcodebuild -exportArchive`):
Create an `ExportOptions.plist` with:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>signingStyle</key>
    <string>automatic</string>
</dict>
</plist>
```

Then run:
```bash
xcodebuild -exportArchive \
  -archivePath ./build/StorageDetective.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath ./build/IPA
```
The resulting `StorageDetective.ipa` will be generated in `./build/IPA`.
