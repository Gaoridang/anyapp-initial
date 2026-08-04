//
//  ScreenshotUITests.swift
//  anyappUITests
//
//  Captures stable screen PNGs for before/after review.
//  Output files (when UI_SCREENSHOT_DIR is set): home_empty.png, home_populated.png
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

        let root = app.descendants(matching: .any)["home.root"]
        XCTAssertTrue(root.waitForExistence(timeout: 8))

        let addButton = app.buttons["home.addButton"]
        assertNoObviousOverflow(addButton, in: app)

        // Allow layout to settle before capture
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        captureScreen(.home, state: .empty, app: app)
    }

    @MainActor
    func testScreenshot_home_populated() throws {
        app.launchForUITest(state: .populated)

        let list = app.descendants(matching: .any)["home.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 8))

        let rows = app.descendants(matching: .any).matching(identifier: "home.row")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5))
        assertNoObviousOverflow(rows.firstMatch, in: app)

        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        captureScreen(.home, state: .populated, app: app)
    }
}
