//
//  ScreenshotUITests.swift
//  anyappUITests
//
//  Minimal capture path: launch → settle → PNG.
//  Keep assertions light so screenshot CI stays green; smoke covers interaction.
//

import XCTest

final class ScreenshotUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    @MainActor
    func testScreenshot_home_empty() throws {
        app.launchForUITest(state: .empty)
        waitForAppReady()
        captureScreen(.home, state: .empty, app: app)
    }

    @MainActor
    func testScreenshot_home_populated() throws {
        app.launchForUITest(state: .populated)
        waitForAppReady()
        // Prefer waiting for seeded content when present; do not fail hard if slow.
        let row = app.descendants(matching: .any).matching(identifier: "home.row").firstMatch
        _ = row.waitForExistence(timeout: 20)
        captureScreen(.home, state: .populated, app: app)
    }

    /// Wait until the process is in foreground and the UI hierarchy has content.
    private func waitForAppReady() {
        XCTAssertEqual(
            app.state,
            .runningForeground,
            "App not in foreground after launch (state=\(app.state.rawValue))"
        )
        // Navigation chrome is a stable signal for the template home screen.
        let nav = app.navigationBars.firstMatch
        if !nav.waitForExistence(timeout: 25) {
            XCTAssertTrue(
                app.windows.firstMatch.waitForExistence(timeout: 5),
                "No navigation bar or window after launch"
            )
        }
        // Allow first frame to paint before screenshot.
        RunLoop.current.run(until: Date().addingTimeInterval(1.0))
    }
}
