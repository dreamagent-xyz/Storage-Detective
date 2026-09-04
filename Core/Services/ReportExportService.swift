//
//  ReportExportService.swift
//  Storage Detective
//
//  Exports comprehensive, privacy-honest storage audit reports in JSON, CSV, and Markdown.
//

import Foundation

public struct StorageReportData: Codable {
    public let generatedDate: Date
    public let appVersion: String
    public let deviceStorage: DeviceStorageInfo
    public let analyzedSummary: AnalyzedStorageSummary
    public let healthScore: Int
    public let findings: [DiagnosticFinding]
    public let cleanupHistory: [CleanupRecord]
    public let disclaimer: String

    public init(
        deviceStorage: DeviceStorageInfo,
        analyzedSummary: AnalyzedStorageSummary,
        healthScore: Int,
        findings: [DiagnosticFinding],
        cleanupHistory: [CleanupRecord]
    ) {
        self.generatedDate = Date()
        self.appVersion = "1.0.0"
        self.deviceStorage = deviceStorage
        self.analyzedSummary = analyzedSummary
        self.healthScore = healthScore
        self.findings = findings
        self.cleanupHistory = cleanupHistory
        self.disclaimer = "This report contains only information that Storage Detective was permitted to analyze. It is not Apple's complete system storage report."
    }
}

public struct ReportExportService {
    /// Generates structured JSON string
    public static func generateJSON(from data: StorageReportData) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        if let jsonData = try? encoder.encode(data), let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        return "{}"
    }

    /// Generates CSV report of analyzed files and categories
    public static func generateCSV(from data: StorageReportData) -> String {
        var csv = "Category,Metric,Value\n"
        csv += "Device,Total Storage,\(ByteFormatter.string(fromByteCount: data.deviceStorage.totalCapacityBytes))\n"
        csv += "Device,Available Storage,\(ByteFormatter.string(fromByteCount: data.deviceStorage.availableCapacityBytes))\n"
        csv += "Device,Used Storage,\(ByteFormatter.string(fromByteCount: data.deviceStorage.usedCapacityBytes))\n"
        csv += "Detective,Total Analyzed,\(ByteFormatter.string(fromByteCount: data.analyzedSummary.totalAnalyzedBytes))\n"
        csv += "Detective,Photo Assets Count,\(data.analyzedSummary.photoAssetCount)\n"
        csv += "Detective,User Files Count,\(data.analyzedSummary.userFileCount)\n"
        csv += "Detective,Duplicate Potential Savings,\(ByteFormatter.string(fromByteCount: data.analyzedSummary.duplicateCandidateBytes))\n"
        csv += "Detective,Health Score,\(data.healthScore)/100\n"

        for (category, bytes) in data.analyzedSummary.categoryBreakdown {
            csv += "Breakdown,\(category.rawValue),\(ByteFormatter.string(fromByteCount: bytes))\n"
        }

        csv += "\nFindings,Severity,Potential Savings,Recommendation\n"
        for finding in data.findings {
            let escapedRec = "\"\(finding.recommendation.replacingOccurrences(of: "\"", with: "\"\""))\""
            csv += "\"\(finding.title)\",\(finding.severity.rawValue),\(ByteFormatter.string(fromByteCount: finding.potentialSavingsBytes)),\(escapedRec)\n"
        }

        return csv
    }

    /// Generates formatted Markdown report ready for printing or reading
    public static func generateMarkdown(from data: StorageReportData) -> String {
        var md = "# Storage Detective Diagnostic Report\n\n"
        md += "**Generated:** \(data.generatedDate.mediumDateTime)\n"
        md += "**App Version:** \(data.appVersion)\n"
        md += "**Health Score:** \(data.healthScore) / 100\n\n"

        md += "> [!IMPORTANT]\n"
        md += "> \(data.disclaimer)\n\n"

        md += "## Device Storage Overview\n\n"
        md += "- **Total Capacity:** \(ByteFormatter.string(fromByteCount: data.deviceStorage.totalCapacityBytes))\n"
        md += "- **Available Capacity:** \(ByteFormatter.string(fromByteCount: data.deviceStorage.availableCapacityBytes))\n"
        md += "- **Used Storage:** \(ByteFormatter.string(fromByteCount: data.deviceStorage.usedCapacityBytes))\n\n"

        md += "## Legitimate Data Analyzed by Storage Detective\n\n"
        md += "- **Total Analyzed:** \(ByteFormatter.string(fromByteCount: data.analyzedSummary.totalAnalyzedBytes))\n"
        md += "- **Photo & Video Assets:** \(data.analyzedSummary.photoAssetCount) (\(ByteFormatter.string(fromByteCount: data.analyzedSummary.photoLibraryBytes)))\n"
        md += "- **User-Authorized Files:** \(data.analyzedSummary.userFileCount) (\(ByteFormatter.string(fromByteCount: data.analyzedSummary.userFilesBytes)))\n"
        md += "- **Duplicate Candidates Savings:** \(ByteFormatter.string(fromByteCount: data.analyzedSummary.duplicateCandidateBytes))\n\n"

        md += "### Category Breakdown\n\n"
        md += "| Category | Analyzed Size |\n"
        md += "| :--- | :--- |\n"
        for (category, bytes) in data.analyzedSummary.categoryBreakdown.sorted(by: { $0.value > $1.value }) {
            md += "| \(category.rawValue) | \(ByteFormatter.string(fromByteCount: bytes)) |\n"
        }
        md += "| System / Other Apps | *Not accessible to third-party apps* |\n\n"

        md += "## Diagnostic Recommendations\n\n"
        for finding in data.findings {
            md += "### \(finding.title) [\(finding.severity.rawValue)]\n"
            md += "- **Evidence:** \(finding.evidence)\n"
            md += "- **Potential Savings:** \(ByteFormatter.string(fromByteCount: finding.potentialSavingsBytes))\n"
            md += "- **Action:** \(finding.recommendation)\n\n"
        }

        if !data.cleanupHistory.isEmpty {
            md += "## Cleanup Audit History\n\n"
            md += "| Date | Items | Space Freed | Description |\n"
            md += "| :--- | :--- | :--- | :--- |\n"
            for record in data.cleanupHistory {
                md += "| \(record.formattedDate) | \(record.itemCount) | \(record.formattedBytes) | \(record.summary) |\n"
            }
        }

        return md
    }
}
