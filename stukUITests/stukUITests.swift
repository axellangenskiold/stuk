//
//  stukUITests.swift
//  stukUITests
//
//  Created by Axel Langenskiöld on 2024-09-02.
//

import XCTest

final class stukUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testSettingsApplyWhenLeavingFocusedFieldAndSurviveRelaunch() throws {
        let app = XCUIApplication()
        app.launch()

        openSettings(in: app)
        replaceText(in: app.textFields["settings.email"], with: "settings@example.com")
        replaceText(in: app.textFields["settings.name"], with: "Settings Test")
        app.buttons["Tillbaka"].tap()
        XCTAssertTrue(app.staticTexts["Settings Test"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["settings@example.com"].exists)

        app.buttons["Inställningar"].tap()
        let autoAlign = app.switches["settings.autoAlign"]
        if autoAlign.value as? String == "1" { autoAlign.tap() }
        replaceText(in: app.textFields["settings.firstPadding"], with: "79.5")
        app.buttons["Tillbaka"].tap()
        app.terminate()
        app.launch()

        openSettings(in: app)
        XCTAssertEqual(app.textFields["settings.name"].value as? String, "Settings Test")
        XCTAssertEqual(app.textFields["settings.email"].value as? String, "settings@example.com")
        let padding = (app.textFields["settings.firstPadding"].value as? String)?
            .replacingOccurrences(of: ",", with: ".")
        XCTAssertEqual(padding, "79.5")
    }

    private func openSettings(in app: XCUIApplication) {
        let profileTab = app.buttons["tab.profile"]
        XCTAssertTrue(profileTab.waitForExistence(timeout: 10))
        profileTab.tap()
        app.buttons["Inställningar"].tap()
        XCTAssertTrue(app.textFields["settings.name"].waitForExistence(timeout: 5))
    }

    private func replaceText(in field: XCUIElement, with text: String) {
        field.tap()
        let count = (field.value as? String)?.count ?? 0
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: count) + text)
    }

    private func visibleCard(in app: XCUIApplication, mode: String = "custom") throws -> XCUIElement {
        try XCTUnwrap(app.images.matching(identifier: "card.artwork.\(mode)")
            .allElementsBoundByIndex.max { $0.frame.width < $1.frame.width })
    }

    func testHostToggleAndEditableDetailsOnEveryCard() throws {
        let app = XCUIApplication()
        app.launch()
        openSettings(in: app)
        let host = app.switches["settings.isHost"]
        if host.value as? String != "1" { host.tap() }
        let autoAlign = app.switches["settings.autoAlign"]
        if autoAlign.value as? String != "1" { autoAlign.tap() }
        replaceText(in: app.textFields["settings.name"], with: "Annabelle Dersén")
        app.buttons["Tillbaka"].tap()
        app.buttons["tab.card"].tap()
        XCTAssertTrue(app.images["card.artwork.host"].firstMatch.waitForExistence(timeout: 5))
        var hostNamePositions: [Int: CGFloat] = [:]
        for index in 1...3 {
            if index > 1 { app.buttons[String(index)].tap() }
            let name = app.staticTexts["card.name"]
            XCTAssertTrue(name.waitForExistence(timeout: 5))
            XCTAssertEqual(app.otherElements["card.faces"].value as? String, "Namnsida")
            XCTAssertEqual(name.label, "Axel Langenskiöld")
            XCTAssertEqual(app.staticTexts["card.personNbr"].label, "020117-3713")
            let card = try visibleCard(in: app, mode: "host")
            XCTAssertEqual(name.frame.minY, card.frame.minY + 36, accuracy: 1)
            hostNamePositions[index] = name.frame.minY
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Aligned host card \(index)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            card.tap()
            XCTAssertEqual(app.otherElements["card.faces"].value as? String, "Bildsida")
        }
        app.buttons["Stäng"].tap()

        openSettings(in: app)
        host.tap()
        XCTAssertEqual(app.textFields["settings.name"].value as? String, "Annabelle Dersén")
        let paddingField = app.textFields["settings.secondPadding"]
        app.buttons["Tillbaka"].tap()
        app.buttons["tab.card"].tap()
        let custom = app.images["card.artwork.custom"].firstMatch
        XCTAssertTrue(custom.waitForExistence(timeout: 5))
        var nationNameY: CGFloat = 0
        for index in 1...3 {
            if index > 1 { app.buttons[String(index)].tap() }
            let name = app.staticTexts["card.name"]
            XCTAssertTrue(name.waitForExistence(timeout: 5))
            XCTAssertEqual(name.label, "Annabelle Dersén")
            // The reverse face is slightly larger than the front; compare with the visible face.
            let card = try visibleCard(in: app)
            XCTAssertEqual(name.frame.minY, card.frame.minY + 36, accuracy: 1)
            XCTAssertEqual(name.frame.minY, try XCTUnwrap(hostNamePositions[index]), accuracy: 1)
            XCTAssertTrue(app.staticTexts["card.personNbr"].exists)
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Editable card \(index)"
            screenshot.lifetime = .keepAlways
            add(screenshot)
            if index == 2 { nationNameY = name.frame.minY }
        }
        try visibleCard(in: app).tap()
        XCTAssertEqual(app.otherElements["card.faces"].value as? String, "Bildsida")
        try visibleCard(in: app).swipeRight()
        XCTAssertTrue(app.staticTexts["card.name"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["2"].isEnabled)
        try visibleCard(in: app).tap()
        try visibleCard(in: app).swipeLeft()
        XCTAssertTrue(app.staticTexts["card.name"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["3"].isEnabled)
        app.buttons["Stäng"].tap()
        openSettings(in: app)
        XCTAssertEqual(host.value as? String, "0")
        autoAlign.tap()
        replaceText(in: paddingField, with: "10")
        app.buttons["Tillbaka"].tap()
        app.buttons["tab.card"].tap()
        app.buttons["2"].tap()
        XCTAssertEqual(app.staticTexts["card.name"].frame.minY, nationNameY + 10, accuracy: 1)
        app.buttons["Stäng"].tap()
        openSettings(in: app)
        host.tap()
        app.buttons["Tillbaka"].tap()
        app.buttons["tab.card"].tap()
        app.buttons["2"].tap()
        XCTAssertEqual(app.staticTexts["card.name"].label, "Axel Langenskiöld")
        XCTAssertEqual(app.staticTexts["card.name"].frame.minY, nationNameY + 10, accuracy: 1)
        app.buttons["Stäng"].tap()
        openSettings(in: app)
        autoAlign.tap()
        app.buttons["Tillbaka"].tap()
    }

    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            // This measures how long it takes to launch your application.
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }
}
