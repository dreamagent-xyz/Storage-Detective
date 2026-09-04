# Privacy Policy for Storage Detective

**Last Updated:** September 2026

At **Storage Detective**, we believe privacy is a fundamental human right. This application is engineered from the ground up to respect your personal data and Apple's security architecture.

---

## 1. Zero Cloud Uploads & 100% Offline Processing

- All storage analysis, file scanning, thumbnail generation, and duplicate detection occur **strictly on your physical device**.
- No photos, videos, filenames, file paths, or storage metrics are ever transmitted over the network or uploaded to external servers.
- The application operates with full functionality when your device is completely disconnected from the Internet (Airplane Mode).

---

## 2. Zero Telemetry & Tracking

- Storage Detective contains **zero third-party analytics SDKs, advertising frameworks, or telemetry trackers**.
- We do not track your usage habits, scan frequencies, file counts, or device identifiers.

---

## 3. No User Accounts

- Storage Detective does not require registration, email addresses, phone numbers, or cloud account logins.

---

## 4. Photo Library Access

- When you authorize access to your Photo Library, Storage Detective queries only the media metadata (dimensions, creation dates, resource sizes) required to calculate storage usage, identify large videos, and group duplicate photos.
- Photos are never modified or deleted without your explicit confirmation.
- When you approve a photo deletion, it is processed through Apple's official `PHPhotoLibrary` framework, which displays iOS's standard confirmation dialog and moves assets to your "Recently Deleted" album for 30-day recovery.

---

## 5. File & Document Access

- Storage Detective only reads folders and files that you explicitly authorize via Apple's native Document Picker.
- When access to an authorized folder is finished, security-scoped tokens are immediately released.

---

## 6. On-Device Storage & Data Deletion

- The application saves historical snapshot metrics and cleanup audit logs locally in the `Application Support` directory on your device.
- You can permanently wipe all locally saved snapshots and history at any time by navigating to **Settings > Privacy Center > Delete All App Data & History**.

---

## Contact

For privacy inquiries or technical verification, please open an issue in the public GitHub repository.
