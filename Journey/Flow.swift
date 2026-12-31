import XCTest

final class Flow: XCTestCase {
  @MainActor func testJourney() {
    continueAfterFailure = false
    let app = XCUIApplication()
    let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    func confirmLink() {
      let prompt = springboard.alerts.matching(
        NSPredicate(format: "label CONTAINS %@", "EventPass")
      ).firstMatch
      if prompt.waitForExistence(timeout: 3) { prompt.buttons["Open"].tap() }
    }
    func capture(_ name: String) {
      let shot = XCTAttachment(screenshot: app.screenshot())
      shot.name = name
      shot.lifetime = .keepAlways
      add(shot)
    }
    confirmLink()
    app.launch()
    let cell = app.cells["pulse"]
    XCTAssertTrue(cell.waitForExistence(timeout: 15))
    capture("feed")
    app.buttons["Sat 16"].tap()
    XCTAssertTrue(app.cells["form"].waitForExistence(timeout: 5))
    XCTAssertFalse(cell.exists)
    app.buttons["All"].tap()
    cell.tap()
    func book() -> String {
      let button = app.buttons["booking"]
      XCTAssertTrue(button.waitForExistence(timeout: 8))
      button.tap()
      XCTAssertTrue(app.descendants(matching: .any)["qr"].waitForExistence(timeout: 8))
      return app.staticTexts["reference"].label
    }
    XCTAssertTrue(app.buttons["booking"].waitForExistence(timeout: 8))
    capture("detail")
    let original = book()
    capture("ticket")
    app.descendants(matching: .any)["qr"].tap()
    app.buttons["Done"].tap()
    app.terminate()
    app.open(URL(string: "eventpass://event/pulse")!)
    XCTAssertTrue(app.staticTexts["Midnight Pulse"].waitForExistence(timeout: 10))
    capture("cold")
    XCTAssertEqual(app.buttons["booking"].label, "View my ticket")
    XCTAssertEqual(original, book())
    XCUIDevice.shared.system.open(URL(string: "eventpass://event/form")!)
    confirmLink()
    XCTAssertTrue(app.staticTexts["Form & Field"].waitForExistence(timeout: 10))
    capture("warm")
    app.navigationBars.buttons.firstMatch.tap()
    app.tabBars.buttons["Tickets"].tap()
    XCTAssertTrue(cell.waitForExistence(timeout: 5))
    cell.tap()
    XCTAssertTrue(app.descendants(matching: .any)["qr"].waitForExistence(timeout: 5))
    XCTAssertEqual(original, app.staticTexts["reference"].label)
  }
}
