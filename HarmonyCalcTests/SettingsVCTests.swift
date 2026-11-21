//
//  SettingsVCTests.swift
//  HarmonyCalcTests
//
//  Created by ASM on 11/20/26.
//  Copyright © 2026 ASM. All rights reserved.
//

@testable import HarmonyCalc
import XCTest

final class SettingsVCTests: XCTestCase {
    var defaults: Defaults!
    var sut: SettingsViewController!

    override func setUp() {
        super.setUp()
        defaults = Defaults(defaultsObj: FakeUserDefaults())
        sut = SettingsViewController(defaults: defaults)
        sut.loadViewIfNeeded()
    }

    func testTitleIsSettings() {
        XCTAssertEqual(sut.title, "Settings")
        XCTAssertEqual(sut.navigationItem.largeTitleDisplayMode, .never)
    }

    func testUsesInsetGroupedTable() {
        XCTAssertEqual(sut.tableView.style, .insetGrouped)
    }

    func testStartsEmpty() {
        XCTAssertEqual(sut.numberOfSections(in: sut.tableView), 0)
    }

    func testShowsNavigationBarWhenAppearing() {
        let navigationController = UINavigationController(rootViewController: sut)
        navigationController.setNavigationBarHidden(true, animated: false)

        sut.beginAppearanceTransition(true, animated: false)
        sut.endAppearanceTransition()

        XCTAssertFalse(navigationController.isNavigationBarHidden)
    }
}
