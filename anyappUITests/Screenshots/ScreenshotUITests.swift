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

        let addButton = app.buttons["home.addButton"]
        XCTAssertTrue(
            addButton.waitForExistence(timeout: 20) ||
                app.descendants(matching: .any)["home.addButton"].waitForExistence(timeout: 5),
            "Add button missing on empty home"
        )
        assertNoObviousOverflow(addButton.exists ? addButton : app.descendants(matching: .any)["home.addButton"], in: app)

        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        captureScreen(.home, state: .empty, app: app)
    }

    @MainActor
    func testScreenshot_home_populated() throws {
        app.launchForUITest(state: .populated)

        let rows = app.descendants(matching: .any).matching(identifier: "home.row")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 20), "Seeded rows missing")
        assertNoObviousOverflow(rows.firstMatch, in: app)

        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        captureScreen(.home, state: .populated, app: app)
    }
}
