//
//  TonicBridgeTests.swift
//  HarmonyCalcTests
//
//  Created by ASM on 9/18/26.
//  Copyright © 2026 ASM. All rights reserved.
//

import XCTest
import Tonic
@testable import HarmonyCalc

class TonicBridgeTests: XCTestCase {

    // MARK: pitchClass(from:)

    func testPitchClassFromNoteClass() {
        XCTAssertEqual(pitchClass(from: NoteClass(.C, accidental: .natural)), .c)
        XCTAssertEqual(pitchClass(from: NoteClass(.C, accidental: .sharp)), .cSharp)
        XCTAssertEqual(pitchClass(from: NoteClass(.A, accidental: .natural)), .a)
    }

    func testPitchClassFromNoteClassWrapsEnharmonically() {
        // Spelling is discarded: B♯ and C♭ collapse onto their sounding pitch classes.
        XCTAssertEqual(pitchClass(from: NoteClass(.B, accidental: .sharp)), .c)
        XCTAssertEqual(pitchClass(from: NoteClass(.C, accidental: .flat)), .b)
    }

    // MARK: spellingComplexity(of chord:)

    func testChordSpellingComplexitySumsEveryTone() {
        // Augmented triad readings of one pitch-class set: C-E-G♯ (one sharp) is simpler than E-G♯-B♯ (two sharps); A♭-C-E ties C at one flat.
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.C, accidental: .natural), type: .aug)), 1)
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.E, accidental: .natural), type: .aug)), 2)
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.A, accidental: .flat), type: .aug)), 1)
        // Diminished 7ths: C°7 has a double-flat 7th (B𝄫), costlier than the all-single spellings.
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.C, accidental: .natural), type: .dim7)), 4)
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.D, accidental: .sharp), type: .dim7)), 2)
        XCTAssertEqual(spellingComplexity(of: Chord(NoteClass(.A, accidental: .natural), type: .dim7)), 2)
    }

    // MARK: accidentalsAgainstDirection(of:usingSharps:)

    func testAccidentalsAgainstDirectionCountsWrongWaySpellings() {
        let cAug = Chord(NoteClass(.C, accidental: .natural), type: .aug)
        XCTAssertEqual(accidentalsAgainstDirection(of: cAug, usingSharps: true), 0)
        XCTAssertEqual(accidentalsAgainstDirection(of: cAug, usingSharps: false), 1)

        let aFlatAug = Chord(NoteClass(.A, accidental: .flat), type: .aug)
        XCTAssertEqual(accidentalsAgainstDirection(of: aFlatAug, usingSharps: true), 1)
        XCTAssertEqual(accidentalsAgainstDirection(of: aFlatAug, usingSharps: false), 0)

        let dSharpDim7 = Chord(NoteClass(.D, accidental: .sharp), type: .dim7)
        XCTAssertEqual(accidentalsAgainstDirection(of: dSharpDim7, usingSharps: true), 0)
        XCTAssertEqual(accidentalsAgainstDirection(of: dSharpDim7, usingSharps: false), 2)

        let aDim7 = Chord(NoteClass(.A, accidental: .natural), type: .dim7)
        XCTAssertEqual(accidentalsAgainstDirection(of: aDim7, usingSharps: true), 2)
        XCTAssertEqual(accidentalsAgainstDirection(of: aDim7, usingSharps: false), 0)
    }

    // MARK: tertianThirdCount(of:)

    func testTertianThirdCountCountsUnbrokenStack() {
        // Each of these is a clean stack of thirds, so the count equals its number of tones.
        XCTAssertEqual(tertianThirdCount(of: cChord(.major)), 3)   // C-E-G
        XCTAssertEqual(tertianThirdCount(of: cChord(.min7)), 4)    // C-E♭-G-B♭
        XCTAssertEqual(tertianThirdCount(of: cChord(.dom9)), 5)    // C-E-G-B♭-D
        XCTAssertEqual(tertianThirdCount(of: cChord(.maj11)), 6)   // C-E-G-B-D-F
        XCTAssertEqual(tertianThirdCount(of: cChord(.maj13)), 7)   // C-E-G-B-D-F-A
    }

    func testTertianThirdCountStopsAtFirstNonThird() {
        // A sixth breaks the stack after the triad (G→A is a second, not a third), and a suspension has no third above the root at all.
        XCTAssertEqual(tertianThirdCount(of: cChord(.maj6)), 3)    // C-E-G then A (a 2nd above G)
        XCTAssertEqual(tertianThirdCount(of: cChord(.sus4)), 1)    // C then F (a 4th above C)
    }

    func testTertianThirdCountWeighsAlteredThirdsLess() {
        // D11(♯5) is a full six-tone stack, but A♯→C is a diminished third, so it scores below a clean six-tone stack.
        let d11Sharp5 = Chord(NoteClass(.D, accidental: .natural), type: .dom11_sharp5)
        XCTAssertLessThan(tertianThirdCount(of: d11Sharp5), 6)
        XCTAssertGreaterThan(tertianThirdCount(of: d11Sharp5), 5)
    }

    // MARK: Supplemental chord types

    func testSupplementalTypesDoNotDuplicateTonicTypes() {
        let tonicIntervalSets = Set(ChordType.allCases.map { Set($0.intervals) })
        for type in SupplementalChordType.active {
            XCTAssertFalse(tonicIntervalSets.contains(Set(type.intervals)), "\(type.id) is already in Tonic")
        }
        XCTAssertEqual(Set(SupplementalChordType.all.map { $0.id }).count, SupplementalChordType.all.count, "duplicate supplemental id")
        XCTAssertEqual(Set(SupplementalChordType.all.map { Set($0.intervals) }).count, SupplementalChordType.all.count, "duplicate supplemental intervals")
    }

    func testEverySupplementalTypeIsReadOnItsOwnNotes() {
        let harmonyModel = HarmonyModel(maxNotesInCollection: 88)
        for type in SupplementalChordType.active {
            // Voice the chord up from C4 (MIDI 60), so each interval lands at its own pitch.
            let notes = ([0] + type.intervals.map { $0.semitones }).map { semitones in
                makeNote(HarmonyCalc.PitchClass(rawValue: semitones % 12)!, 4 + semitones / 12)
            }
            let analysis = harmonyModel.analyze(notes)
            let candidates = ([analysis.primary].compactMap { $0 }) + analysis.alternatives
            XCTAssertTrue(candidates.contains { $0.root == .c && $0.quality == type.quality },
                          "\(type.id): got \(candidates.map { ChordSymbolFormatter.symbol(for: $0) })")
        }
    }

    func testRelabeledAlteredChordsWinOrStayAlternatives() {
        // Each type voiced up from C4 in flats mode, with the reading expected first. Types whose own stack of thirds breaks at an
        // undeclared gap (e.g. the missing 11th of 9(♭13)) still lose to a fuller stack on another root and stay alternatives.
        let expectedPrimaries: [(id: String, primary: String)] = [
            ("dom7_sharp5_sharp9", "C7(♯5)(♯9)"),
            ("dom7_flat5_flat9", "C7(♭5)(♭9)"),
            ("dom13_flat9_no11", "C13(♭9)(no11)"),
            ("dom13_sharp9_no11", "C13(♯9)(no11)"),
            ("dom7_flat9_no5", "C7(♭9)(no5)"),
            ("dim_maj7", "C°maj7"),
            ("dom7_sharp5_flat9", "B♭ø9"),
            ("dom9_flat13", "A♭maj9(♯5)(♯11)"),
            ("dom7_flat9_flat13", "A♭maj11(♯5)"),
            ("min_maj7_add13", "Aø9"),
        ]
        let harmonyModel = HarmonyModel(maxNotesInCollection: 88)
        for (id, primary) in expectedPrimaries {
            let type = supplementalType(id)
            let notes = ([0] + type.intervals.map { $0.semitones }).map { semitones in
                makeNote(HarmonyCalc.PitchClass(rawValue: semitones % 12)!, 4 + semitones / 12)
            }
            let analysis = harmonyModel.analyze(notes, usingSharps: false)
            XCTAssertEqual(analysis.primary.map { ChordSymbolFormatter.symbol(for: $0) }, primary, id)
        }
    }

    func testScaleHomeChordsWinOrStayAlternatives() {
        // mMaj7(♭13) shares its notes with maj7(♯9) a major 3rd below, whose stack of thirds is unbroken, so it stays an alternative.
        let expectedPrimaries: [(id: String, primary: String)] = [
            ("min_maj7_flat13", "A♭maj7(♯9)"),
            ("min_maj9_flat13", "CmMaj9(♭13)"),
            ("maj9_flat13", "Cmaj9(♭13)"),
            ("maj7_sharp9", "Cmaj7(♯9)"),
            ("maj_add9_addSharp11", "C(add9)(add♯11)"),
        ]
        let harmonyModel = HarmonyModel(maxNotesInCollection: 88)
        for (id, primary) in expectedPrimaries {
            let type = supplementalType(id)
            let notes = ([0] + type.intervals.map { $0.semitones }).map { semitones in
                makeNote(HarmonyCalc.PitchClass(rawValue: semitones % 12)!, 4 + semitones / 12)
            }
            let analysis = harmonyModel.analyze(notes, usingSharps: false)
            XCTAssertEqual(analysis.primary.map { ChordSymbolFormatter.symbol(for: $0) }, primary, id)
        }
    }

    func testSupplementalReadingSpellsLikeTonic() {
        let reading = ChordReading(root: NoteClass(.C), type: SupplementalChordType.all.first { $0.id == "maj_addSharp4" }!)
        XCTAssertEqual(reading.noteClasses.map { $0.description }, ["C", "E", "G", "F♯"])
        XCTAssertEqual(reading.quality, "(add♯4)")
    }

    // MARK: ChordType.quality

    func testQualityCorrectsMislabeledSharpFiveNinth() {
        XCTAssertEqual(ChordReading(cChord(.maj9_sharp5)).quality, "maj9(♯5)")
        XCTAssertEqual(ChordReading(cChord(.maj9_sharp5_sharp11)).quality, "maj9(♯5)(♯11)")
    }

    func testQualityRestoresSeventhOnMinorMajorFlatNine() {
        XCTAssertEqual(ChordReading(cChord(.min_maj_flat9)).quality, "mMaj7(♭9)")
    }

    func testQualityIsTonicDescriptionForOtherTypes() {
        let corrected: Set<ChordType> = [.maj9_sharp5, .min_maj_flat9]
        for type in ChordType.allCases where !corrected.contains(type) {
            XCTAssertEqual(type.quality, type.description)
        }
    }

    func testTertianThirdCountStepsOverDeclaredOmissions() {
        // C-E-B♭: the (no5) gap is stepped over, so B♭ still counts; without the declaration the stack would end at E.
        XCTAssertEqual(tertianThirdCount(of: supplementalCChord("dom7_no5")), 3)
        // C-E-G-B♭-D-A: the (no11) gap is stepped over, so the 13th counts and the stack equals a full six-tone stack.
        XCTAssertEqual(tertianThirdCount(of: supplementalCChord("dom13_no11")), 6)
        // C-D♭-E-A-B♭: the 5th and 11th both missing, but only the 5th is declared, so the stack ends after the ♭9.
        XCTAssertEqual(tertianThirdCount(of: supplementalCChord("dom13_flat9_no5")), 4)
    }

    func testTertianThirdCountStillStopsAtUndeclaredGaps() {
        // 7(no3) declares no stepped-over position, so the stack ends at the missing 3rd.
        XCTAssertEqual(tertianThirdCount(of: supplementalCChord("dom7_no3")), 1)
        XCTAssertEqual(supplementalType("dom7_no3").omittedStackDistances, [])
        XCTAssertEqual(supplementalType("dom13_no5_no11").omittedStackDistances, [4, 3])
    }

    // MARK: TonalChordInversion

    func testTonalChordInversionMapsIndexToLabel() {
        let labels = (0...6).map { TonalChordInversion(inversionIndex: $0).rawValue }
        XCTAssertEqual(labels, ["Root", "1st", "2nd", "3rd", "4th", "5th", "6th"])
    }

    func testTonalChordInversionWrapsPastSeven() {
        // There are seven cases, so the index cycles (e.g. a 7-note chord's 7th tone).
        XCTAssertEqual(TonalChordInversion(inversionIndex: 7).rawValue, "Root")
        XCTAssertEqual(TonalChordInversion(inversionIndex: 8).rawValue, "1st")
    }

    private func supplementalType(_ id: String) -> SupplementalChordType {
        guard let type = SupplementalChordType.all.first(where: { $0.id == id }) else {
            preconditionFailure("No supplemental type \(id)")
        }
        return type
    }

    private func supplementalCChord(_ id: String) -> ChordReading {
        return ChordReading(root: NoteClass(.C), type: supplementalType(id))
    }

    private func cChord(_ type: ChordType) -> Chord {
        return Chord(NoteClass(.C, accidental: .natural), type: type)
    }
}
