//
//  stukTests.swift
//  stukTests
//
//  Created by Axel Langenskiöld on 2024-09-02.
//

import XCTest
import Combine
@testable import stuk

final class stukTests: XCTestCase {
    func testSettingsPublishImmediatelyAndSurviveReload() throws {
        let suiteName = "stukTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let profile = Shared(defaults: defaults)
        XCTAssertTrue(profile.isHost)
        XCTAssertTrue(profile.autoAlignCardText)
        let published = expectation(description: "Views receive the edited name")
        let subscription = profile.$name.dropFirst().sink { name in
            XCTAssertEqual(name, "Test Person")
            published.fulfill()
        }

        profile.name = "Test Person"
        profile.personNbr = "000101-0000"
        profile.email = "test@example.com"
        profile.initials = "TP"
        profile.isLangs = false
        profile.isHost = false
        profile.autoAlignCardText = false
        profile.firstPadding = 0
        profile.secondPadding = 78.5

        wait(for: [published], timeout: 1)
        withExtendedLifetime(subscription) {}

        let reloaded = Shared(defaults: defaults)
        XCTAssertEqual(reloaded.name, "Test Person")
        XCTAssertEqual(reloaded.personNbr, "000101-0000")
        XCTAssertEqual(reloaded.email, "test@example.com")
        XCTAssertEqual(reloaded.initials, "TP")
        XCTAssertFalse(reloaded.isLangs)
        XCTAssertFalse(reloaded.isHost)
        XCTAssertFalse(reloaded.autoAlignCardText)
        XCTAssertEqual(reloaded.firstPadding, 0)
        XCTAssertEqual(reloaded.secondPadding, 78.5)
    }
}
