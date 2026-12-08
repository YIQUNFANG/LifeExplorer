import XCTest

final class FlowUITests: XCTestCase {
    private func shot(_ app: XCUIApplication, _ name: String) {
        let a = XCTAttachment(screenshot: app.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a)
    }

    func testDrawAndLight() throws {
        let app = XCUIApplication()
        app.launch()
        if app.buttons["重置全部数据"].exists { app.buttons["重置全部数据"].tap() }
        app.buttons["去抽牌"].tap()
        sleep(1)
        let w = app.windows.firstMatch
        for _ in 0..<3 { w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
        sleep(2)
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        sleep(2)
        app.buttons["接受指引"].tap()
        sleep(1)
        shot(app, "1_active")
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.60)).press(forDuration: 2.0)
        sleep(1)
        app.buttons["😌 治愈"].tap()
        app.buttons["点亮"].tap()
        usleep(1_200_000)
        shot(app, "2_glow")
        sleep(4)
        shot(app, "3_done")
    }
}
