//
//  SmokeUITests.swift
//  anyappUITests
//
//  Crash / navigation smoke. No product feature coverage beyond "app stays usable".
//

import XCTest

final class SmokeUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    @MainActor
    func testLaunchEmptyState_primaryControlsUsable() throws {
        app.launchForUITest(state: .empty)

        let root = app.descendants(matching: .any)["home.root"]
        XCTAssertTrue(root.waitForExistence(timeout: 8), "Home root did not appear")

        let addButton = app.buttons["home.addButton"]
        assertNoObviousOverflow(addButton, in: app)

        // Add one item without crashing
        addButton.tap()

        let rows = app.descendants(matching: .any).matching(identifier: "home.row")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5), "Row did not appear after add")
        assertNoObviousOverflow(rows.firstMatch, in: app)
    }

    @MainActor
    func testLaunchPopulatedState_listAndDetailReachable() throws {
        app.launchForUITest(state: .populated)

        let list = app.descendants(matching: .any)["home.list"]
        XCTAssertTrue(list.waitForExistence(timeout: 8), "Home list missing")

        let rows = app.descendants(matching: .any).matching(identifier: "home.row")
        XCTAssertTrue(rows.firstMatch.waitForExistence(timeout: 5), "Expected seeded rows")
        assertNoObviousOverflow(rows.firstMatch, in: app)

        rows.firstMatch.tap()

        // Compact (iPhone): detail may push; regular width: split detail.
        // Either detail content or placeholder should exist without crash.
        let detail = app.staticTexts["home.detail"]
        let placeholder = app.staticTexts["home.detailPlaceholder"]
        let detailAppeared = detail.waitForExistence(timeout: 5)
        let placeholderAppeared = placeholder.waitForExistence(timeout: 1)
        XCTAssertTrue(
            detailAppeared || placeholderAppeared,
            "Neither detail nor placeholder appeared after selecting a row"
        )
    }
}
