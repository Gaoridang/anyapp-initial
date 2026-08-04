//
//  UITestSupport.swift
//  anyappUITests
//
//  Shared helpers for smoke tests, layout checks, and screenshot capture.
//  Screenshots are written to a host path when UI_SCREENSHOT_DIR / ScreenshotDir
//  is provided by CI/Fastlane.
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
        // Faster / quieter CI launches.
        launchArguments += ["-AppleLanguages", "(en)"]
        launchArguments += ["-AppleLocale", "en_US"]
        launchEnvironment["UITEST_RUNNING"] = "1"
        launch()
    }
}

enum ScreenshotCapture {
    /// Resolution order:
    /// 1) UI_SCREENSHOT_DIR env (from TEST_RUNNER_UI_SCREENSHOT_DIR)
    /// 2) ScreenshotDir.path (injected by Fastlane before screenshot lane)
    static var outputDirectory: URL? {
        let env = ProcessInfo.processInfo.environment
        if let path = env["UI_SCREENSHOT_DIR"], !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        // Some runners forward the prefixed key as-is.
        if let path = env["TEST_RUNNER_UI_SCREENSHOT_DIR"], !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        if let path = ScreenshotDir.path, !path.isEmpty {
            return URL(fileURLWithPath: path, isDirectory: true)
        }
        return nil
    }

    /// Optional phase label from SCREENSHOT_PHASE / TEST_RUNNER_SCREENSHOT_PHASE.
    static var phase: String {
        let env = ProcessInfo.processInfo.environment
        let value = env["SCREENSHOT_PHASE"]
            ?? env["TEST_RUNNER_SCREENSHOT_PHASE"]
            ?? "raw"
        return value.isEmpty ? "raw" : value
    }

    /// Write PNG as `{screenId}_{state}.png` into the resolved output directory.
    @discardableResult
    static func writePNG(
        _ screenshot: XCUIScreenshot,
        screen: UITestScreenID,
        state: UITestState
    ) throws -> URL {
        guard let dir = outputDirectory else {
            throw NSError(
                domain: "ScreenshotCapture",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "No screenshot output dir. Set UI_SCREENSHOT_DIR or ScreenshotDir.path."
                ]
            )
        }

        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        let fileName = "\(screen.rawValue)_\(state.rawValue).png"
        let url = dir.appendingPathComponent(fileName)
        let data = screenshot.pngRepresentation
        guard !data.isEmpty else {
            throw NSError(
                domain: "ScreenshotCapture",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "Empty PNG data for \(fileName)"]
            )
        }
        try data.write(to: url, options: .atomic)
        return url
    }
}

extension XCTestCase {
    /// Attach screenshot to the test result bundle and write PNG to output dir.
    func captureScreen(
        _ screen: UITestScreenID,
        state: UITestState,
        app: XCUIApplication,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let resolved = ScreenshotCapture.outputDirectory?.path ?? "(nil)"
        NSLog(
            "ScreenshotCapture phase=%@ dir=%@ envUI=%@ envTEST=%@ compilePath=%@",
            ScreenshotCapture.phase,
            resolved,
            ProcessInfo.processInfo.environment["UI_SCREENSHOT_DIR"] ?? "(nil)",
            ProcessInfo.processInfo.environment["TEST_RUNNER_UI_SCREENSHOT_DIR"] ?? "(nil)",
            ScreenshotDir.path ?? "(nil)"
        )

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
            let url = try ScreenshotCapture.writePNG(screenshot, screen: screen, state: state)
            NSLog("Wrote screenshot \(url.path) bytes=\(screenshot.pngRepresentation.count)")
            // Prove the file is visible to the host immediately.
            XCTAssertTrue(
                FileManager.default.fileExists(atPath: url.path),
                "PNG missing on disk after write: \(url.path)",
                file: file,
                line: line
            )
        } catch {
            XCTFail(
                "Failed to write screenshot \(screen.rawValue)_\(state.rawValue): \(error)",
                file: file,
                line: line
            )
        }
    }

    /// Soft layout guard: element exists and frame is mostly within the app bounds.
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
            XCTAssertTrue(
                element.isHittable,
                "Element not hittable (possible clip/overflow): \(element)",
                file: file,
                line: line
            )
        }

        let frame = element.frame
        let bounds = app.frame
        guard frame.width > 0, frame.height > 0 else {
            XCTFail("Zero-size frame for \(element): \(frame)", file: file, line: line)
            return
        }

        let intersects =
            frame.maxX >= bounds.minX - tolerance &&
            frame.minX <= bounds.maxX + tolerance &&
            frame.maxY >= bounds.minY - tolerance &&
            frame.minY <= bounds.maxY + tolerance
        XCTAssertTrue(
            intersects,
            "Element frame outside app bounds: \(frame) vs \(bounds)",
            file: file,
            line: line
        )
    }

    func assertNoObviousOverflow(
        _ element: XCUIElement,
        in app: XCUIApplication,
        tolerance: CGFloat = 4,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        assertElementOnScreen(
            element,
            in: app,
            requireHittable: false,
            tolerance: tolerance,
            file: file,
            line: line
        )
    }
}
