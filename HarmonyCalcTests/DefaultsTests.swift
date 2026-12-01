@testable import HarmonyCalc
import XCTest

final class DefaultsTests: XCTestCase {
    var defaults: Defaults!

    override func setUp() {
        super.setUp()
        defaults = Defaults(defaultsObj: FakeUserDefaults())
    }

    func testDefaultValueOfDefaultsIsFalse() {
        XCTAssertFalse(defaults.readAudioSetting())
        XCTAssertFalse(defaults.readCollectionUsesSharps())
    }

    func testWritingNewValues() {
        defaults.writeAudioSetting(true)
        defaults.writeCollectionUsesSharps(false)

        XCTAssertTrue(defaults.readAudioSetting())
        XCTAssertFalse(defaults.readCollectionUsesSharps())

        defaults.writeAudioSetting(true)
        defaults.writeCollectionUsesSharps(true)

        XCTAssertTrue(defaults.readAudioSetting())
        XCTAssertTrue(defaults.readCollectionUsesSharps())
    }

    func testUnsetValuesFallBackToAppDefaults() {
        XCTAssertEqual(defaults.readPlaybackMode(), .block)
        XCTAssertEqual(defaults.readChordSymbolStyle(), .standard)
        XCTAssertTrue(defaults.readShowsPostTonal())
        XCTAssertEqual(defaults.readMaxNotes(), Defaults.defaultMaxNotes)
        XCTAssertEqual(defaults.readSetClassConvention(), .rahn)
        XCTAssertEqual(defaults.readInputMethod(), .piano)
        XCTAssertEqual(defaults.readKeyHighlightColor(), .blue)
        XCTAssertTrue(defaults.readShowsNoteNamesOnKeys())
    }

    func testWritingNewSettings() {
        defaults.writePlaybackMode(.arpeggio)
        defaults.writeChordSymbolStyle(.symbolic)
        defaults.writeShowsPostTonal(false)
        defaults.writeMaxNotes(4)
        defaults.writeSetClassConvention(.forte)
        defaults.writeInputMethod(.piano)
        defaults.writeKeyHighlightColor(.purple)
        defaults.writeShowsNoteNamesOnKeys(false)

        XCTAssertEqual(defaults.readPlaybackMode(), .arpeggio)
        XCTAssertEqual(defaults.readChordSymbolStyle(), .symbolic)
        XCTAssertFalse(defaults.readShowsPostTonal())
        XCTAssertEqual(defaults.readMaxNotes(), 4)
        XCTAssertEqual(defaults.readSetClassConvention(), .forte)
        XCTAssertEqual(defaults.readInputMethod(), .piano)
        XCTAssertEqual(defaults.readKeyHighlightColor(), .purple)
        XCTAssertFalse(defaults.readShowsNoteNamesOnKeys())

        defaults.writePlaybackMode(.block)
        defaults.writeChordSymbolStyle(.standard)
        defaults.writeShowsPostTonal(true)
        defaults.writeSetClassConvention(.rahn)
        defaults.writeShowsNoteNamesOnKeys(true)

        XCTAssertEqual(defaults.readPlaybackMode(), .block)
        XCTAssertEqual(defaults.readChordSymbolStyle(), .standard)
        XCTAssertTrue(defaults.readShowsPostTonal())
        XCTAssertEqual(defaults.readSetClassConvention(), .rahn)
        XCTAssertTrue(defaults.readShowsNoteNamesOnKeys())
    }

    func testMaxNotesIsClampedToRange() {
        defaults.writeMaxNotes(1)
        XCTAssertEqual(defaults.readMaxNotes(), Defaults.maxNotesRange.lowerBound)
        defaults.writeMaxNotes(99)
        XCTAssertEqual(defaults.readMaxNotes(), Defaults.maxNotesRange.upperBound)
    }

    func testOutOfRangeOrUnknownStoredValuesFallBack() {
        let fake = FakeUserDefaults()
        let defaults = Defaults(defaultsObj: fake)
        fake.settings = [
            defaults.maxNotes: 40,
            defaults.chordSymbolStyle: "romanNumerals",
            defaults.keyHighlightColor: 7
        ]

        XCTAssertEqual(defaults.readMaxNotes(), Defaults.maxNotesRange.upperBound)
        XCTAssertEqual(defaults.readChordSymbolStyle(), .standard)
        XCTAssertEqual(defaults.readKeyHighlightColor(), .blue)
    }

    func testEnumsPersistAsRawValues() {
        let fake = FakeUserDefaults()
        let defaults = Defaults(defaultsObj: fake)
        defaults.writeChordSymbolStyle(.symbolic)
        defaults.writeSetClassConvention(.forte)

        XCTAssertEqual(fake.settings[defaults.chordSymbolStyle] as? String, "symbolic")
        XCTAssertEqual(fake.settings[defaults.setClassConvention] as? String, "forte")
    }

}
