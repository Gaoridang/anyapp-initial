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
    /// Output directory resolution order:
    /// 1) UI_SCREENSHOT_DIR env (from TEST_RUNNER_UI_SCREENSHOT_DIR / shell)
    /// 2) ScreenshotDir.path (injected by Fastlane before screenshot lane)
    static var outputDirectory: URL? {
        if let path = ProcessInfo.processInfo.environment["UI_SCREENSHOT_DIR"], !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        if let path = ScreenshotDir.path, !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        return nil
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
        guard ScreenshotCapture.outputDirectory != nil else {
            XCTFail(
                "No screenshot output dir. Set UI_SCREENSHOT_DIR or ScreenshotDir.path (Fastlane ui_screenshots).",
                file: file,
                line: line
            )
            return
        }

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "\(screen.rawValue)_\(state.rawValue)"
        attachment.lifetime = .keepAlways
        add(attachment)

        do {
            guard let url = try ScreenshotCapture.writePNG(screenshot, screen: screen, state: state) else {
                XCTFail("writePNG returned nil for \(screen.rawValue)_\(state.rawValue)", file: file, line: line)
                return
            }
            NSLog("Wrote screenshot \(url.path)")
        } catch {
            XCTFail("Failed to write screenshot \(screen.rawValue)_\(state.rawValue): \(error)", file: file, line: line)
        }
    }

    /// Soft layout guard: element exists and frame is mostly within the app bounds.
    /// Toolbar / SplitView chrome often reports `isHittable == false` even when usable.
    func assertElementOnScreen(
        _ element: XCUIElement,
        in app: XCUIApplication,
        requireHittable: Bool = false,
        tolerance: CGFloat = 4,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(element.waitForExistence(timeout: 8), "Missing element \(element)", file: file, line: line)
        if requireHittable {
            XCTAssertTrue(element.isHittable, "Element not hittable (possible clip/overflow): \(element)", file: file, line: line)
        }

        let frame = element.frame
        let bounds = app.frame
        guard frame.width > 0, frame.height > 0 else {
            XCTFail("Zero-size frame for \(element): \(frame)", file: file, line: line)
            return
        }

        // Intersect with app bounds (allow small toolbar/safe-area bleed).
        let intersects =
            frame.maxX >= bounds.minX - tolerance &&
            frame.minX <= bounds.maxX + tolerance &&
            frame.maxY >= bounds.minY - tolerance &&
            frame.minY <= bounds.maxY + tolerance
        XCTAssertTrue(intersects, "Element frame outside app bounds: \(frame) vs \(bounds)", file: file, line: line)
    }

    /// Backward-compatible name used by screenshot tests.
    func assertNoObviousOverflow(
        _ element: XCUIElement,
        in app: XCUIApplication,
        tolerance: CGFloat = 4,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        assertElementOnScreen(element, in: app, requireHittable: false, tolerance: tolerance, file: file, line: line)
    }
}
