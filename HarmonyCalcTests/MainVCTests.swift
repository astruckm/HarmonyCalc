@testable import HarmonyCalc
import XCTest

final class MainVCTests: XCTestCase {
    func makeMainVC() -> MainViewController {
        let mainVC = MainViewController()
        mainVC.defaults = Defaults(defaultsObj: FakeUserDefaults())
        return mainVC
    }

    func testLoadOutlets() throws {
        let sut = makeMainVC()

        sut.loadViewIfNeeded()

        XCTAssertNotNil(sut.chordButton, "chordButton outlet is disconnected")
        XCTAssertNotNil(sut.inversionButton, "inversionButton outlet is disconnected")
        XCTAssertNotNil(sut.normalFormButton, "normalFormButton outlet is disconnected")
        XCTAssertNotNil(sut.primeFormButton, "primeFormButton outlet is disconnected")

        XCTAssertNotNil(sut.chord, "chord outlet is disconnected")
        XCTAssertNotNil(sut.inversion, "inversion outlet is disconnected")
        XCTAssertNotNil(sut.normalForm, "normalForm outlet is disconnected")
        XCTAssertNotNil(sut.primeForm, "primeForm outlet is disconnected")

        XCTAssertNotNil(sut.flatSharp, "flatSharp outlet is disconnected")
        XCTAssertNotNil(sut.audioOnOff, "audioOnOff outlet is disconnected")
        XCTAssertNotNil(sut.reset, "reset outlet is disconnected")
        XCTAssertNotNil(sut.piano, "piano outlet is disconnected")
    }

    func testPropertiesDefaultsAfterLoadingView() {
        let sut = makeMainVC()

        sut.loadViewIfNeeded()

        XCTAssertNotNil(sut.audioOn)
        XCTAssertNotNil(sut.audioOff)
        XCTAssertEqual(sut.reset.currentTitle, "Clear")

        XCTAssertFalse(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOff)

        XCTAssertFalse(sut.collectionUsesSharps)

        XCTAssertTrue(sut.piano.keyAreas.isEmpty)
    }

    func testPropertiesLoadedFromUserDefaultsAfterLoadingView() {
        let sut = makeMainVC()
        let newFakeUserDefaults = FakeUserDefaults()
        let newDefaults = Defaults(defaultsObj: newFakeUserDefaults)
        newFakeUserDefaults.settings = [
            newDefaults.audioIsOn: true,
            newDefaults.collectionUsesSharps: true
        ]
        sut.defaults = newDefaults

        sut.loadViewIfNeeded()

        XCTAssertTrue(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOn)

        XCTAssertTrue(sut.collectionUsesSharps)
    }

    func testResetIBActionButtonTap() {
        let sut = makeMainVC()

        sut.loadViewIfNeeded()

//        sut.inversion.text = "test"
        // TODO: call a function that sets all outlets and their properties to default values

        tap(sut.reset)

        XCTAssertTrue(sut.piano.keyAreas.isEmpty)
        XCTAssertTrue(sut.piano.heldNoteLabels.isEmpty)
        XCTAssertTrue(sut.audioEngine.players.isEmpty)
        XCTAssertTrue(sut.session.heldNotes.isEmpty)

        XCTAssertEqual(sut.normalForm.text, " ")
        XCTAssertEqual(sut.primeForm.text, " ")
        XCTAssertEqual(sut.chord.text, " ")
        XCTAssertEqual(sut.inversion.text, " ")
    }

    func testAudioOnOffTapped() {
        let sut = makeMainVC()
        sut.defaults.writeAudioSetting(true)

        sut.loadViewIfNeeded()

        XCTAssertTrue(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOn)

        tap(sut.audioOnOff)

        XCTAssertFalse(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOff)
        XCTAssertFalse(sut.defaults.readAudioSetting())

        tap(sut.audioOnOff)

        XCTAssertTrue(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOn)
        XCTAssertTrue(sut.defaults.readAudioSetting())
    }

    func testFlatSharpTappedChangesCollectionUsesSharps() {
        let sut = makeMainVC()
        sut.defaults.writeCollectionUsesSharps(true)

        sut.loadViewIfNeeded()

        XCTAssertTrue(sut.collectionUsesSharps)
        XCTAssertEqual(sut.flatSharp.titleLabel?.text, "♯ / ♭")

        tap(sut.flatSharp)

        XCTAssertFalse(sut.collectionUsesSharps)
    }

    func testChordLabelShowsAnalysisSpellingOverSharpsSetting() {
        let sut = makeMainVC()
        sut.defaults.writeCollectionUsesSharps(true)
        sut.loadViewIfNeeded()

        // E♭-G-B♭ beats D♯-F𝄪-A♯ on spelling, so the root reads E♭ even in sharps mode.
        sut.session.add(makeNote(.dSharp, 4))
        sut.session.add(makeNote(.g, 4))
        sut.session.add(makeNote(.aSharp, 4))

        XCTAssertEqual(sut.chord.text, "E♭")
    }

    // TODO: testFlatSharpTapped changes all the chord labels text

    // MARK: Alternate-reading chips

    /// C-E-G-A: reads as C6 with an Am7/C alternative (or vice versa), so there's at least one chip
    private func makeMainVCHoldingSixthChord() -> MainViewController {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        sut.session.add(makeNote(.c, 4))
        sut.session.add(makeNote(.e, 4))
        sut.session.add(makeNote(.g, 4))
        sut.session.add(makeNote(.a, 4))
        return sut
    }

    private func chips(_ sut: MainViewController) -> [UIButton] {
        sut.alternativesStack.arrangedSubviews.compactMap { $0 as? UIButton }
    }

    func testTappingChipSwapsItsReadingIntoChordLabel() throws {
        let sut = makeMainVCHoldingSixthChord()
        let analysis = sut.session.analysis(usingSharps: sut.collectionUsesSharps)
        let primary = try XCTUnwrap(analysis.primary)
        let alternative = try XCTUnwrap(analysis.alternatives.first)
        let chip = try XCTUnwrap(chips(sut).first)
        let primaryText = sut.chord.text
        let chipText = chip.configuration?.title

        tap(chip)

        XCTAssertEqual(sut.chord.text, chipText)
        XCTAssertEqual(sut.inversion.text, alternative.inversion)
        XCTAssertEqual(chip.configuration?.title, primaryText)
        XCTAssertEqual(sut.displayedReadings.first, alternative)
        // Display only: the analysis ranking is unchanged
        XCTAssertEqual(sut.session.analysis(usingSharps: sut.collectionUsesSharps).primary, primary)
    }

    func testTappingSwappedChipRestoresPrimaryReading() throws {
        let sut = makeMainVCHoldingSixthChord()
        let primaryText = sut.chord.text
        let chip = try XCTUnwrap(chips(sut).first)

        tap(chip)
        tap(chip)

        XCTAssertEqual(sut.chord.text, primaryText)
    }

    func testChipSwapSurvivesFlatSharpToggle() throws {
        let sut = makeMainVCHoldingSixthChord()
        let chip = try XCTUnwrap(chips(sut).first)
        tap(chip)
        let shown = try XCTUnwrap(sut.displayedReadings.first)

        tap(sut.flatSharp)

        let shownAfterToggle = try XCTUnwrap(sut.displayedReadings.first)
        XCTAssertEqual(shownAfterToggle.root, shown.root)
        XCTAssertEqual(shownAfterToggle.quality, shown.quality)
        XCTAssertEqual(shownAfterToggle.inversion, shown.inversion)
    }

    func testChipSwapSurvivesOctaveDoubling() throws {
        let sut = makeMainVCHoldingSixthChord()
        tap(try XCTUnwrap(chips(sut).first))
        let swappedText = sut.chord.text

        sut.session.add(makeNote(.e, 5))

        XCTAssertEqual(sut.chord.text, swappedText)
    }

    func testChipSwapResetsWhenChordChanges() throws {
        let sut = makeMainVCHoldingSixthChord()
        tap(try XCTUnwrap(chips(sut).first))

        sut.session.remove(makeNote(.a, 4))

        let analysis = sut.session.analysis(usingSharps: sut.collectionUsesSharps)
        XCTAssertEqual(sut.displayedReadings.first, analysis.primary)
        XCTAssertEqual(sut.displayedReadings.count, 1 + analysis.alternatives.count)
    }

    // MARK: Settings

    func testHidesNavigationBarWhenAppearing() {
        let sut = makeMainVC()
        let navigationController = UINavigationController(rootViewController: sut)
        sut.loadViewIfNeeded()

        sut.beginAppearanceTransition(true, animated: false)
        sut.endAppearanceTransition()

        XCTAssertTrue(navigationController.isNavigationBarHidden)
    }

    func testSettingsButtonPushesSettingsSharingDefaults() throws {
        let sut = makeMainVC()
        let navigationController = UINavigationController(rootViewController: sut)
        sut.loadViewIfNeeded()

        tap(sut.settingsButton)

        let settings = try XCTUnwrap(navigationController.topViewController as? SettingsViewController)
        XCTAssertTrue(settings.defaults === sut.defaults)
    }

    func testSettingsButtonPresentsSettingsWithDoneWhenNotInNavigationController() throws {
        let sut = makeMainVC()
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = sut
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        tap(sut.settingsButton)

        let presented = try XCTUnwrap(sut.presentedViewController as? UINavigationController)
        let settings = try XCTUnwrap(presented.topViewController as? SettingsViewController)
        XCTAssertTrue(settings.defaults === sut.defaults)
        XCTAssertNotNil(settings.navigationItem.rightBarButtonItem)
    }

    // MARK: Applying settings

    /// What happens when coming back from Settings
    private func reappear(_ sut: MainViewController) {
        sut.beginAppearanceTransition(true, animated: false)
        sut.endAppearanceTransition()
    }

    func testQuickTogglesAndSettingsShareOneSource() {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()

        // Changed in Settings → main screen follows when it reappears
        sut.defaults.writeAudioSetting(true)
        sut.defaults.writeCollectionUsesSharps(true)
        reappear(sut)
        XCTAssertTrue(sut.audioIsOn)
        XCTAssertEqual(sut.audioOnOff.imageView?.image, sut.audioOn)
        XCTAssertTrue(sut.collectionUsesSharps)

        // Changed on the main screen → persisted for Settings to read
        tap(sut.audioOnOff)
        tap(sut.flatSharp)
        XCTAssertFalse(sut.defaults.readAudioSetting())
        XCTAssertFalse(sut.defaults.readCollectionUsesSharps())
    }

    func testChordSymbolStyleSettingRestylesChordAndChips() throws {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        // C-E-G-B: Cmaj7
        for pitchClass: PitchClass in [.c, .e, .g, .b] {
            sut.session.add(makeNote(pitchClass, 4))
        }
        let shown = try XCTUnwrap(sut.displayedReadings.first)
        XCTAssertEqual(sut.chord.text, ChordSymbolFormatter.symbol(for: shown, style: .standard))

        sut.defaults.writeChordSymbolStyle(.symbolic)
        reappear(sut)

        XCTAssertEqual(sut.chordSymbolStyle, .symbolic)
        XCTAssertEqual(sut.chord.text, ChordSymbolFormatter.symbol(for: shown, style: .symbolic))
        let chipTitles = chips(sut).compactMap { $0.configuration?.title }
        let expected = sut.displayedReadings.dropFirst().map { ChordSymbolFormatter.symbol(for: $0, style: .symbolic) }
        XCTAssertEqual(chipTitles, expected)
    }

    func testSetClassConventionSettingChangesPrimeForm() {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        // 5-20
        for pitchClass: PitchClass in [.c, .cSharp, .f, .fSharp, .gSharp] {
            sut.session.add(makeNote(pitchClass, 4))
        }
        XCTAssertEqual(sut.primeForm.text, "(01568)")

        sut.defaults.writeSetClassConvention(.forte)
        reappear(sut)

        XCTAssertEqual(sut.primeForm.text, "(01378)")
        XCTAssertEqual(sut.forteName.text, "5-20")
    }

    func testMaxNotesSettingCapsHeldNotes() {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        XCTAssertEqual(sut.session.maxNotes, Defaults.defaultMaxNotes)

        sut.defaults.writeMaxNotes(2)
        reappear(sut)
        sut.noteInput(sut.piano, noteOn: makeNote(.c, 4))
        sut.noteInput(sut.piano, noteOn: makeNote(.e, 4))
        sut.noteInput(sut.piano, noteOn: makeNote(.g, 4))

        XCTAssertEqual(sut.session.maxNotes, 2)
        XCTAssertEqual(sut.session.heldNotes, [makeNote(.c, 4), makeNote(.e, 4)])
    }

    func testPlaybackModeSettingIsApplied() {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        XCTAssertEqual(sut.playbackMode, .block)

        sut.defaults.writePlaybackMode(.arpeggio)
        reappear(sut)

        XCTAssertEqual(sut.playbackMode, .arpeggio)
    }

    func testPostTonalSettingHidesSetTheory() throws {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        // primeFormButton → primeFormStack → set theory row → atonalStack
        let atonalStack = try XCTUnwrap(sut.primeFormButton.superview?.superview?.superview)
        XCTAssertTrue(sut.showsPostTonal)
        XCTAssertEqual(atonalStack.alpha, 1)

        sut.defaults.writeShowsPostTonal(false)
        reappear(sut)

        XCTAssertFalse(sut.showsPostTonal)
        XCTAssertTrue(atonalStack.isHidden)

        sut.defaults.writeShowsPostTonal(true)
        reappear(sut)

        XCTAssertFalse(atonalStack.isHidden)
    }

    func testHidingSetTheoryGrowsPianoInPortrait() {
        assertHidingSetTheoryGrowsPiano(verticalSizeClass: .regular)
    }

    func testHidingSetTheoryGrowsPianoInLandscape() {
        assertHidingSetTheoryGrowsPiano(verticalSizeClass: .compact)
    }

    private func assertHidingSetTheoryGrowsPiano(verticalSizeClass: UIUserInterfaceSizeClass, line: UInt = #line) {
        let (sut, window) = makeMainVCInWindow(verticalSizeClass: verticalSizeClass)
        defer { window.isHidden = true }
        let pianoHeight = sut.piano.bounds.height

        sut.defaults.writeShowsPostTonal(false)
        sut.applySettings() // Already on screen, so it won't get another viewWillAppear
        sut.view.layoutIfNeeded()

        XCTAssertGreaterThan(sut.piano.bounds.height, pianoHeight, line: line)
    }

    /// The main screen laid out in a window, optionally forced to a vertical size class (compact = phone landscape)
    private func makeMainVCInWindow(verticalSizeClass: UIUserInterfaceSizeClass? = nil) -> (MainViewController, UIWindow) {
        let sut = makeMainVC()
        let container = UIViewController()
        container.addChild(sut)
        container.view.addSubview(sut.view)
        sut.view.frame = container.view.bounds
        sut.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sut.didMove(toParent: container)
        if let verticalSizeClass = verticalSizeClass {
            container.setOverrideTraitCollection(UITraitCollection(verticalSizeClass: verticalSizeClass), forChild: sut)
        }
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = container
        window.makeKeyAndVisible()
        sut.view.layoutIfNeeded()
        return (sut, window)
    }

    func testPianoSettingsAreApplied() {
        let sut = makeMainVC()
        sut.loadViewIfNeeded()
        XCTAssertTrue(sut.piano.showsNoteNames)
        XCTAssertEqual(sut.piano.highlightColor, KeyHighlightColor.blue.color)

        sut.defaults.writeShowsNoteNamesOnKeys(false)
        sut.defaults.writeKeyHighlightColor(.orange)
        reappear(sut)

        XCTAssertFalse(sut.piano.showsNoteNames)
        XCTAssertEqual(sut.piano.highlightColor, KeyHighlightColor.orange.color)
    }
}
