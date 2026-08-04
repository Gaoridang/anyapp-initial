//
//  SmokeUITests.swift
//  anyappUITests
//
//  Crash / navigation smoke. Tuned for NavigationSplitView on iPhone simulator.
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

        let addButton = waitForAddButton(timeout: 20)
        // Toolbar buttons can report isHittable=false on some SplitView layouts; still require existence + frame.
        assertElementOnScreen(addButton, in: app, requireHittable: false)

        addButton.tap()

        let row = app.descendants(matching: .any).matching(identifier: "home.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 12), "Row did not appear after add")
        assertElementOnScreen(row, in: app, requireHittable: false)
    }

    @MainActor
    func testLaunchPopulatedState_listAndDetailReachable() throws {
        app.launchForUITest(state: .populated)

        let list = app.descendants(matching: .any)["home.list"]
        XCTAssertTrue(
            list.waitForExistence(timeout: 20) ||
                app.descendants(matching: .any).matching(identifier: "home.row").firstMatch.waitForExistence(timeout: 5),
            "Home list/rows missing"
        )

        let row = app.descendants(matching: .any).matching(identifier: "home.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 12), "Expected seeded rows")
        assertElementOnScreen(row, in: app, requireHittable: false)

        row.tap()

        let detail = app.staticTexts["home.detail"]
        let placeholder = app.staticTexts["home.detailPlaceholder"]
        let ok = detail.waitForExistence(timeout: 8) || placeholder.waitForExistence(timeout: 2)
        XCTAssertTrue(ok, "Neither detail nor placeholder appeared after selecting a row")
    }

    private func waitForAddButton(timeout: TimeInterval) -> XCUIElement {
        let candidates = [
            app.buttons["home.addButton"],
            app.navigationBars.buttons["home.addButton"],
            app.toolbars.buttons["home.addButton"],
            app.descendants(matching: .any)["home.addButton"]
        ]
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            for el in candidates where el.exists {
                return el
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        }
        // Return first for clearer failure message
        let fallback = app.buttons["home.addButton"]
        XCTAssertTrue(fallback.waitForExistence(timeout: 1), "Add button never appeared")
        return fallback
    }
}
