//
//  SmokeUITests.swift
//  anyappUITests
//
//  Interaction smoke (separate CI job). Non-blocking for screenshot pipeline.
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
    func testLaunchEmptyState_canAddItem() throws {
        app.launchForUITest(state: .empty)
        XCTAssertEqual(app.state, .runningForeground)

        let add = firstExisting(
            app.buttons["home.addButton"],
            app.navigationBars.buttons["Add Item"],
            app.buttons["Add Item"],
            app.descendants(matching: .any)["home.addButton"],
            timeout: 25
        )
        XCTAssertTrue(add.exists, "Add control not found")
        add.tap()

        let row = app.descendants(matching: .any).matching(identifier: "home.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 15), "Row missing after add")
    }

    @MainActor
    func testLaunchPopulatedState_hasRows() throws {
        app.launchForUITest(state: .populated)
        XCTAssertEqual(app.state, .runningForeground)

        let row = app.descendants(matching: .any).matching(identifier: "home.row").firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 25), "Seeded rows missing")
        row.tap()
        // Detail or placeholder is enough — do not require specific layout.
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
    }

    private func firstExisting(_ elements: XCUIElement..., timeout: TimeInterval) -> XCUIElement {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            for el in elements where el.exists {
                return el
            }
            RunLoop.current.run(until: Date().addingTimeInterval(0.25))
        }
        return elements[0]
    }
}
