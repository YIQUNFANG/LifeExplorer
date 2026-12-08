import XCTest

final class SettingsUITests: XCTestCase {
    func testSettings() throws {
        let app = XCUIApplication()
        app.launch()
        app.tabBars.buttons["设置"].tap()
        sleep(1)
        var a = XCTAttachment(screenshot: app.screenshot()); a.name = "settings"; a.lifetime = .keepAlways; add(a)
        app.buttons["隐私政策"].tap()
        sleep(1)
        a = XCTAttachment(screenshot: app.screenshot()); a.name = "privacy"; a.lifetime = .keepAlways; add(a)
    }
}
