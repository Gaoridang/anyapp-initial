//
//  ScreenshotDir.swift
//  anyappUITests
//
//  Fastlane rewrites `path` before screenshot lanes so PNG output works even when
//  TEST_RUNNER_* env injection fails. Keep default nil for normal builds.
//

enum ScreenshotDir {
    /// Absolute directory for PNG capture. Nil → use UI_SCREENSHOT_DIR env only.
    static let path: String? = nil
}
