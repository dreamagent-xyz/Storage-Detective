//
//  ReportGeneratorView.swift
//  Storage Detective
//
//  Generates and exports verifiable diagnostic storage reports in JSON, CSV, and Markdown.
//

import SwiftUI

public struct ReportGeneratorView: View {
    @EnvironmentObject private var env: AppEnvironment
    @State private var selectedFormat: ExportFormat = .markdown

    public init() {}

    public enum ExportFormat: String, CaseIterable, Identifiable {
        case markdown = "Markdown (PDF-ready)"
        case json = "JSON"
        case csv = "CSV"

        public var id: String { rawValue }
    }

    private var reportData: StorageReportData {
        StorageReportData(
            deviceStorage: env.deviceStorage,
            analyzedSummary: env.analyzedSummary,
            healthScore: env.scoreResult.score,
            findings: env.findings,
            cleanupHistory: env.cleanupHistory
        )
    }

    private var generatedContent: String {
        switch selectedFormat {
        case .markdown:
            return ReportExportService.generateMarkdown(from: reportData)
        case .json:
            return ReportExportService.generateJSON(from: reportData)
        case .csv:
            return ReportExportService.generateCSV(from: reportData)
        }
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Format Picker
                Picker("Format", selection: $selectedFormat) {
                    ForEach(ExportFormat.allCases) { format in
                        Text(format.rawValue).tag(format)
                    }
                }
                .pickerStyle(.segmented)
                .padding(16)

                // Report Preview Box
                ScrollView {
                    Text(generatedContent)
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                }
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 16)

                // Share Link Action
                ShareLink(item: generatedContent) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Export & Share Report")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(16)
            }
            .navigationTitle("Storage Report")
        }
    }
}
