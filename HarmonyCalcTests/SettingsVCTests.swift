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

    private func cell(for row: SettingsViewController.Row) throws -> UITableViewCell {
        let indexPath = try XCTUnwrap(SettingsViewController.indexPath(for: row))
        return sut.tableView(sut.tableView, cellForRowAt: indexPath)
    }

    private func control<T: UIControl>(_ type: T.Type, for row: SettingsViewController.Row) throws -> T {
        return try XCTUnwrap(try cell(for: row).accessoryView as? T, "\(row) has no \(T.self)")
    }

    private func secondaryText(for row: SettingsViewController.Row) throws -> String? {
        return (try cell(for: row).contentConfiguration as? UIListContentConfiguration)?.secondaryText
    }

    private func flip(_ toggle: UISwitch) {
        toggle.isOn.toggle()
        toggle.sendActions(for: .valueChanged)
    }

    private func select(_ index: Int, in control: UISegmentedControl) {
        control.selectedSegmentIndex = index
        control.sendActions(for: .valueChanged)
    }

    // MARK: Structure

    func testSectionsAndRowsMatchRoadmap() {
        XCTAssertEqual(sut.numberOfSections(in: sut.tableView), 4)
        XCTAssertEqual(SettingsViewController.Section.allCases.map(\.title), ["Audio", "Notation", "Theory", "Input"])
        XCTAssertEqual(SettingsViewController.Section.audio.rows, [.sound, .playbackMode])
        XCTAssertEqual(SettingsViewController.Section.notation.rows, [.accidentals, .chordSymbolStyle])
        XCTAssertEqual(SettingsViewController.Section.theory.rows, [.showsPostTonal, .maxNotes, .setClassConvention])
        // Input Method is hidden while the piano is the only input
        XCTAssertEqual(SettingsViewController.Section.input.rows, [.keyHighlightColor, .showsNoteNames])
        // Every shown row appears exactly once
        let hiddenRows: [SettingsViewController.Row] = [.inputMethod]
        let shownRows = SettingsViewController.Row.allCases.filter { !hiddenRows.contains($0) }
        let allRows = SettingsViewController.Section.allCases.flatMap(\.rows)
        XCTAssertEqual(allRows.count, shownRows.count)
        for row in shownRows {
            XCTAssertEqual(allRows.filter { $0 == row }.count, 1, "\(row)")
        }
    }

    func testTitleIsSettings() {
        XCTAssertEqual(sut.title, "Settings")
        XCTAssertEqual(sut.navigationItem.largeTitleDisplayMode, .never)
    }

    func testUsesInsetGroupedTable() {
        XCTAssertEqual(sut.tableView.style, .insetGrouped)
    }

    func testShowsNavigationBarWhenAppearing() {
        let navigationController = UINavigationController(rootViewController: sut)
        navigationController.setNavigationBarHidden(true, animated: false)

        sut.beginAppearanceTransition(true, animated: false)
        sut.endAppearanceTransition()

        XCTAssertFalse(navigationController.isNavigationBarHidden)
    }

    // MARK: Controls reflect stored values

    func testControlsShowStoredValues() throws {
        defaults.writeAudioSetting(true)
        defaults.writePlaybackMode(.arpeggio)
        defaults.writeCollectionUsesSharps(false)
        defaults.writeChordSymbolStyle(.symbolic)
        defaults.writeShowsPostTonal(false)
        defaults.writeMaxNotes(5)
        defaults.writeSetClassConvention(.forte)
        defaults.writeKeyHighlightColor(.green)
        defaults.writeShowsNoteNamesOnKeys(false)

        XCTAssertTrue(try control(UISwitch.self, for: .sound).isOn)
        XCTAssertEqual(try control(UISegmentedControl.self, for: .playbackMode).selectedSegmentIndex, 1)
        XCTAssertEqual(try control(UISegmentedControl.self, for: .accidentals).selectedSegmentIndex, 1)
        XCTAssertEqual(try control(UISegmentedControl.self, for: .chordSymbolStyle).selectedSegmentIndex, 1)
        XCTAssertFalse(try control(UISwitch.self, for: .showsPostTonal).isOn)
        XCTAssertEqual(try control(UIStepper.self, for: .maxNotes).value, 5)
        XCTAssertEqual(try secondaryText(for: .maxNotes), "5")
        XCTAssertEqual(try control(UISegmentedControl.self, for: .setClassConvention).selectedSegmentIndex, 1)
        XCTAssertEqual(try secondaryText(for: .keyHighlightColor), "Green")
        XCTAssertFalse(try control(UISwitch.self, for: .showsNoteNames).isOn)
    }

    func testChordSymbolStyleSegmentsShowSamplesFromFormatterStyles() throws {
        let segments = try control(UISegmentedControl.self, for: .chordSymbolStyle)
        XCTAssertEqual(segments.numberOfSegments, ChordSymbolStyle.allCases.count)
        XCTAssertEqual(segments.titleForSegment(at: 0), "Cmaj7")
        XCTAssertEqual(segments.titleForSegment(at: 1), "CΔ7")
    }

    // MARK: Controls write through Defaults

    func testSwitchesWriteDefaults() throws {
        flip(try control(UISwitch.self, for: .sound))
        flip(try control(UISwitch.self, for: .showsPostTonal))
        flip(try control(UISwitch.self, for: .showsNoteNames))

        XCTAssertTrue(defaults.readAudioSetting())
        XCTAssertFalse(defaults.readShowsPostTonal())
        XCTAssertFalse(defaults.readShowsNoteNamesOnKeys())
    }

    func testSegmentedControlsWriteDefaults() throws {
        select(1, in: try control(UISegmentedControl.self, for: .playbackMode))
        select(0, in: try control(UISegmentedControl.self, for: .accidentals))
        select(1, in: try control(UISegmentedControl.self, for: .chordSymbolStyle))
        select(1, in: try control(UISegmentedControl.self, for: .setClassConvention))

        XCTAssertEqual(defaults.readPlaybackMode(), .arpeggio)
        XCTAssertTrue(defaults.readCollectionUsesSharps())
        XCTAssertEqual(defaults.readChordSymbolStyle(), .symbolic)
        XCTAssertEqual(defaults.readSetClassConvention(), .forte)
    }

    func testStepperWritesMaxNotesWithinRange() throws {
        let stepper = try control(UIStepper.self, for: .maxNotes)
        XCTAssertEqual(stepper.minimumValue, Double(Defaults.maxNotesRange.lowerBound))
        XCTAssertEqual(stepper.maximumValue, Double(Defaults.maxNotesRange.upperBound))

        stepper.value = 9
        stepper.sendActions(for: .valueChanged)

        XCTAssertEqual(defaults.readMaxNotes(), 9)
    }

    // MARK: Choice lists

    func testKeyColorRowPushesChoiceListThatWritesDefaults() throws {
        let navigationController = UINavigationController(rootViewController: sut)
        let indexPath = try XCTUnwrap(SettingsViewController.indexPath(for: .keyHighlightColor))

        sut.tableView(sut.tableView, didSelectRowAt: indexPath)

        let choices = try XCTUnwrap(navigationController.topViewController as? SettingsChoiceViewController)
        XCTAssertEqual(choices.options.map(\.title), KeyHighlightColor.allCases.map(\.title))
        XCTAssertEqual(choices.selectedIndex, KeyHighlightColor.allCases.firstIndex(of: .blue))

        choices.loadViewIfNeeded()
        let purple = try XCTUnwrap(KeyHighlightColor.allCases.firstIndex(of: .purple))
        choices.tableView(choices.tableView, didSelectRowAt: IndexPath(row: purple, section: 0))

        XCTAssertEqual(defaults.readKeyHighlightColor(), .purple)
        XCTAssertEqual(choices.selectedIndex, purple)
        let checkedCell = choices.tableView(choices.tableView, cellForRowAt: IndexPath(row: purple, section: 0))
        XCTAssertEqual(checkedCell.accessoryType, .checkmark)
        XCTAssertEqual(try secondaryText(for: .keyHighlightColor), "Purple")
    }

    func testInputMethodRowPushesChoiceList() throws {
        try XCTSkipIf(SettingsViewController.indexPath(for: .inputMethod) == nil, "Input Method row is hidden while the piano is the only input")
        let navigationController = UINavigationController(rootViewController: sut)
        let indexPath = try XCTUnwrap(SettingsViewController.indexPath(for: .inputMethod))

        sut.tableView(sut.tableView, didSelectRowAt: indexPath)

        let choices = try XCTUnwrap(navigationController.topViewController as? SettingsChoiceViewController)
        XCTAssertEqual(choices.options.map(\.title), ["Piano"])
        XCTAssertEqual(choices.selectedIndex, 0)
    }

    // MARK: Sync with the main screen

    func testMainScreenQuickTogglesUpdateSettings() throws {
        let main = MainViewController()
        main.defaults = defaults
        main.loadViewIfNeeded()
        let sharps = main.collectionUsesSharps ? 0 : 1
        XCTAssertEqual(try control(UISegmentedControl.self, for: .accidentals).selectedSegmentIndex, sharps)

        tap(main.audioOnOff)
        tap(main.flatSharp)

        XCTAssertEqual(try control(UISwitch.self, for: .sound).isOn, main.audioIsOn)
        XCTAssertEqual(try control(UISegmentedControl.self, for: .accidentals).selectedSegmentIndex, main.collectionUsesSharps ? 0 : 1)
    }

    func testSettingsChangesUpdateMainScreenWhenItReappears() throws {
        let main = MainViewController()
        main.defaults = defaults
        main.loadViewIfNeeded()

        flip(try control(UISwitch.self, for: .sound))
        select(0, in: try control(UISegmentedControl.self, for: .accidentals))
        main.beginAppearanceTransition(true, animated: false)
        main.endAppearanceTransition()

        XCTAssertTrue(main.audioIsOn)
        XCTAssertEqual(main.audioOnOff.imageView?.image, main.audioOn)
        XCTAssertTrue(main.collectionUsesSharps)
    }
}
