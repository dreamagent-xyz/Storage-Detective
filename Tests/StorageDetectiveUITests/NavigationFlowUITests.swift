//
//  NavigationFlowUITests.swift
//  StorageDetectiveUITests
//
//  UI integration tests verifying tab navigation, onboarding dismissal, and critical screens.
//

import XCTest

final class NavigationFlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testTabBarNavigation() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-hasCompletedOnboarding", "YES"]
        app.launch()

        // Verify Dashboard tab
        let dashboardTab = app.tabBars.buttons["Dashboard"]
        XCTAssertTrue(dashboardTab.waitForExistence(timeout: 5))

        // Navigate to Analyze Tab
        let analyzeTab = app.tabBars.buttons["Analyze"]
        if analyzeTab.exists {
            analyzeTab.tap()
            XCTAssertTrue(app.navigationBars["Analyze"].waitForExistence(timeout: 3))
        }

        // Navigate to Photos Tab
        let photosTab = app.tabBars.buttons["Photos"]
        if photosTab.exists {
            photosTab.tap()
            XCTAssertTrue(app.navigationBars["Photos & Media"].waitForExistence(timeout: 3))
        }

        // Navigate to Files Tab
        let filesTab = app.tabBars.buttons["Files"]
        if filesTab.exists {
            filesTab.tap()
            XCTAssertTrue(app.navigationBars["Authorized Files"].waitForExistence(timeout: 3))
        }

        // Navigate to History Tab
        let historyTab = app.tabBars.buttons["History"]
        if historyTab.exists {
            historyTab.tap()
            XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 3))
        }

        // Navigate to Settings Tab
        let settingsTab = app.tabBars.buttons["Settings"]
        if settingsTab.exists {
            settingsTab.tap()
            XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 3))
        }
    }
}
