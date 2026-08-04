//
//  SmokeUITests.swift
//  anyappUITests
//
//  Interaction smoke for the simple todo app.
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

        let input = firstExisting(
            app.textFields["home.input"],
            app.textFields["할 일 입력"],
            timeout: 25
        )
        XCTAssertTrue(input.exists, "Todo input not found")
        input.tap()
        input.typeText("테스트 할 일")

        let add = firstExisting(
            app.buttons["home.addButton"],
            app.buttons["Add Item"],
            timeout: 10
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

        // Toggle first row if the toggle control is available.
        let toggle = app.descendants(matching: .any).matching(identifier: "home.toggle").firstMatch
        if toggle.waitForExistence(timeout: 5) {
            toggle.tap()
        }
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
