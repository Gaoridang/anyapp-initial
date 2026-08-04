//
//  UITestSupport.swift
//  anyappUITests
//
//  Shared helpers for smoke tests, layout checks, and screenshot capture.
//  Screenshots are written to UI_SCREENSHOT_DIR (Mac host path) when set by CI/Fastlane.
//

import XCTest

enum UITestState: String {
    case empty
    case populated
}

enum UITestScreenID: String {
    case home
}

extension XCUIApplication {
    /// Launch with deterministic UI-test store and optional seed state.
    func launchForUITest(state: UITestState = .empty) {
        launchArguments += ["-ui-testing"]
        switch state {
        case .empty:
            launchArguments += ["-ui-state-empty"]
        case .populated:
            launchArguments += ["-ui-state-populated"]
        }
        launch()
    }
}

enum ScreenshotCapture {
    /// Directory provided by Fastlane/CI via TEST_RUNNER_UI_SCREENSHOT_DIR → UI_SCREENSHOT_DIR.
    static var outputDirectory: URL? {
        guard let path = ProcessInfo.processInfo.environment["UI_SCREENSHOT_DIR"], !path.isEmpty else {
            return nil
        }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    /// Optional phase label from TEST_RUNNER_SCREENSHOT_PHASE (before|after).
    static var phase: String {
        let value = ProcessInfo.processInfo.environment["SCREENSHOT_PHASE"] ?? "raw"
        return value.isEmpty ? "raw" : value
    }

    /// Write PNG as `{screenId}_{state}.png` when UI_SCREENSHOT_DIR is set (CI/Fastlane).
    @discardableResult
    static func writePNG(
        _ screenshot: XCUIScreenshot,
        screen: UITestScreenID,
        state: UITestState
    ) throws -> URL? {
        guard let dir = outputDirectory else {
            return nil
        }

        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let fileName = "\(screen.rawValue)_\(state.rawValue).png"
        let url = dir.appendingPathComponent(fileName)
        try screenshot.pngRepresentation.write(to: url)
        return url
    }
}

extension XCTestCase {
    /// Attach screenshot to the test result bundle and optionally write PNG to UI_SCREENSHOT_DIR.
    func captureScreen(
        _ screen: UITestScreenID,
        state: UITestState,
        app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "\(screen.rawValue)_\(state.rawValue)"
        attachment.lifetime = .keepAlways
        add(attachment)

        do {
            _ = try ScreenshotCapture.writePNG(screenshot, screen: screen, state: state)
        } catch {
            XCTFail("Failed to write screenshot \(screen.rawValue)_\(state.rawValue): \(error)", file: file, line: line)
        }
    }

    /// Soft layout guard: element exists, is hittable, and frame is mostly within the app bounds.
    func assertNoObviousOverflow(
        _ element: XCUIElement,
        in app: XCUIApplication,
        tolerance: CGFloat = 2,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(element.waitForExistence(timeout: 5), "Missing element \(element)", file: file, line: line)
        XCTAssertTrue(element.isHittable, "Element not hittable (possible clip/overflow): \(element)", file: file, line: line)

        let frame = element.frame
        let bounds = app.frame

        XCTAssertGreaterThanOrEqual(frame.minX, bounds.minX - tolerance, "Overflow left: \(element)", file: file, line: line)
        XCTAssertLessThanOrEqual(frame.maxX, bounds.maxX + tolerance, "Overflow right: \(element)", file: file, line: line)
        XCTAssertGreaterThanOrEqual(frame.minY, bounds.minY - tolerance, "Overflow top: \(element)", file: file, line: line)
        XCTAssertLessThanOrEqual(frame.maxY, bounds.maxY + tolerance, "Overflow bottom: \(element)", file: file, line: line)
        XCTAssertGreaterThan(frame.width, 0, "Zero width: \(element)", file: file, line: line)
        XCTAssertGreaterThan(frame.height, 0, "Zero height: \(element)", file: file, line: line)
    }
}
