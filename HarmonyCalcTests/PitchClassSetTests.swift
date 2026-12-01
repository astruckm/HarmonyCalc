//
//  PitchClassSetTests.swift
//  HarmonyCalcTests
//
//  Created by ASM on 6/26/26.
//  Copyright © 2026 ASM. All rights reserved.
//

import XCTest
@testable import HarmonyCalc

class PitchClassSetTests: XCTestCase {

    func testNormalForm() {
        XCTAssertEqual(PitchClassSet([0, 2, 8]).normalForm, [8, 0, 2])           // wraps past 0
        XCTAssertEqual(PitchClassSet([2, 6, 9]).normalForm, [2, 6, 9])           // major triad
        XCTAssertEqual(PitchClassSet([0, 3, 7]).normalForm, [0, 3, 7])           // minor triad
        XCTAssertEqual(PitchClassSet([0, 4, 8]).normalForm, [0, 4, 8])           // augmented (symmetric)
        XCTAssertEqual(PitchClassSet([2, 5, 8, 11]).normalForm, [2, 5, 8, 11])   // fully diminished 7th
        XCTAssertEqual(PitchClassSet([1, 4, 6, 10]).normalForm, [10, 1, 4, 6])   // dominant 7th
        XCTAssertEqual(PitchClassSet([2, 6, 7, 9, 11]).normalForm, [6, 7, 9, 11, 2]) // major 9th
        XCTAssertEqual(PitchClassSet([1, 7, 8, 11]).normalForm, [7, 8, 11, 1])   // all-interval tetrachord
    }

    func testPrimeForm() {
        XCTAssertEqual(PitchClassSet([0, 2, 8]).primeForm, [0, 2, 6])
        XCTAssertEqual(PitchClassSet([2, 6, 9]).primeForm, [0, 3, 7])            // packs from the inversion
        XCTAssertEqual(PitchClassSet([0, 3, 7]).primeForm, [0, 3, 7])            // packs from the original
        XCTAssertEqual(PitchClassSet([0, 4, 8]).primeForm, [0, 4, 8])
        XCTAssertEqual(PitchClassSet([2, 5, 8, 11]).primeForm, [0, 3, 6, 9])
        XCTAssertEqual(PitchClassSet([1, 4, 6, 10]).primeForm, [0, 2, 5, 8])
        XCTAssertEqual(PitchClassSet([2, 6, 7, 9, 11]).primeForm, [0, 1, 3, 5, 8])
        XCTAssertEqual(PitchClassSet([1, 7, 8, 11]).primeForm, [0, 1, 4, 6])
    }

    func testDeduplicatesOctaveDoublings() {
        XCTAssertEqual(PitchClassSet([0, 4, 7, 0]).normalForm, [0, 4, 7])
        XCTAssertEqual(PitchClassSet([0, 4, 7, 0]).primeForm, [0, 3, 7])
    }

    // MARK: Rahn vs. Forte

    func testRahnIsTheDefaultConvention() {
        XCTAssertEqual(PitchClassSet([0, 1, 5, 6, 8]).convention, .rahn)
    }

    func testConventionsDisagreeOnSixSetClasses() {
        // (pitch classes, Rahn prime form, Forte prime form)
        let cases: [([Int], [Int], [Int])] = [
            ([0, 1, 5, 6, 8], [0, 1, 5, 6, 8], [0, 1, 3, 7, 8]),                         // 5-20
            ([0, 2, 3, 6, 7, 9], [0, 2, 3, 6, 7, 9], [0, 1, 3, 6, 8, 9]),                // 6-Z29
            ([0, 1, 4, 5, 7, 9], [0, 1, 4, 5, 7, 9], [0, 1, 3, 5, 8, 9]),                // 6-31
            ([0, 1, 4, 5, 6, 7, 9], [0, 1, 4, 5, 6, 7, 9], [0, 1, 2, 3, 5, 8, 9]),       // 7-Z18
            ([0, 1, 2, 5, 6, 7, 9], [0, 1, 2, 5, 6, 7, 9], [0, 1, 2, 4, 7, 8, 9]),       // 7-20
            ([0, 1, 3, 4, 5, 7, 8, 10], [0, 1, 3, 4, 5, 7, 8, 10], [0, 1, 2, 4, 5, 7, 9, 10]) // 8-26
        ]
        for (pitchClasses, rahn, forte) in cases {
            XCTAssertEqual(PitchClassSet(pitchClasses, convention: .rahn).primeForm, rahn)
            XCTAssertEqual(PitchClassSet(pitchClasses, convention: .forte).primeForm, forte)
        }
    }

    func testForteNormalFormPacksLeft() {
        // 5-20: [0,1,5,6,8] and [5,6,8,0,1] both span 8. Rahn next compares first-to-fourth (6 vs 7);
        // Forte compares first-to-second (1 vs 1), then first-to-third (5 vs 3)
        XCTAssertEqual(PitchClassSet([0, 1, 5, 6, 8], convention: .rahn).normalForm, [0, 1, 5, 6, 8])
        XCTAssertEqual(PitchClassSet([0, 1, 5, 6, 8], convention: .forte).normalForm, [5, 6, 8, 0, 1])
    }

    func testConventionsAgreeOnCommonChords() {
        for pitchClasses in [[0, 4, 7], [1, 4, 6, 10], [2, 5, 8, 11], [2, 6, 7, 9, 11], [1, 7, 8, 11]] {
            let rahn = PitchClassSet(pitchClasses, convention: .rahn)
            let forte = PitchClassSet(pitchClasses, convention: .forte)
            XCTAssertEqual(rahn.normalForm, forte.normalForm, "\(pitchClasses)")
            XCTAssertEqual(rahn.primeForm, forte.primeForm, "\(pitchClasses)")
        }
    }
}
