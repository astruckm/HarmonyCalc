//
//  SupplementalChordType.swift
//  HarmonyCalc
//
//  Created by ASM on 11/2/26.
//  Copyright © 2026 ASM. All rights reserved.
//

import Tonic

/// A chord type HarmonyCalc recognizes that Tonic's `ChordType` doesn't cover.
struct SupplementalChordType: Hashable {
    /// Mirrors the Tonic case name where one has been proposed.
    let id: String
    let intervals: [Interval]
    /// In the same convention as `ChordType.description` (e.g. `maj7`, `m`, `(add9)`).
    let quality: String

    /// The table-wide type identifier; namespaced so it can never collide with a `ChordType` raw value.
    var typeID: String { return "supplemental." + id }

    /// Stack positions (letter distances above the root) the label explicitly omits: `(no5)` → the 5th, `(no11)` → the 11th.
    /// Ranking steps over these instead of ending the stack of thirds there.
    var omittedStackDistances: Set<Int> {
        let omissions: [(label: String, distance: Int)] = [("(no5)", 4), ("(no11)", 3)]
        return Set(omissions.filter { quality.contains($0.label) }.map { $0.distance })
    }

    /// Every supplemental type, in ranking-tiebreak order (they sort after all of Tonic's types).
    static let all: [SupplementalChordType] = [
        SupplementalChordType(id: "five", intervals: [.P5], quality: "5"),
        SupplementalChordType(id: "maj_addSharp4", intervals: [.M3, .P5, .A11], quality: "(add♯4)"),
        SupplementalChordType(id: "min_add4", intervals: [.m3, .P5, .P11], quality: "m(add4)"),
        SupplementalChordType(id: "min_6_9", intervals: [.m3, .P5, .M6, .M9], quality: "m(add6)(add9)"),
        SupplementalChordType(id: "maj7_sharp5_addSharp11", intervals: [.M3, .A5, .M7, .A11], quality: "maj7(♯5)(add♯11)"),
        SupplementalChordType(id: "min7_sharp11_flat13", intervals: [.m3, .P5, .m7, .A11, .m13], quality: "m7(♯11)(♭13)"),
        SupplementalChordType(id: "dom9_sharp11_flat13", intervals: [.M3, .P5, .m7, .M9, .A11, .m13], quality: "9(♯11)(♭13)"),
        SupplementalChordType(id: "min_maj7_flat13", intervals: [.m3, .P5, .M7, .m13], quality: "mMaj7(♭13)"),
        SupplementalChordType(id: "min_maj9_flat13", intervals: [.m3, .P5, .M7, .M9, .m13], quality: "mMaj9(♭13)"),
        SupplementalChordType(id: "maj9_flat13", intervals: [.M3, .P5, .M7, .M9, .m13], quality: "maj9(♭13)"),
        SupplementalChordType(id: "maj7_sharp9", intervals: [.M3, .P5, .M7, .A9], quality: "maj7(♯9)"),
        SupplementalChordType(id: "maj_add9_addSharp11", intervals: [.M3, .P5, .M9, .A11], quality: "(add9)(add♯11)"),

        // Chords with a gap(s) in stack of 3rds.
        SupplementalChordType(id: "dom7_no5", intervals: [.M3, .m7], quality: "7(no5)"),
        SupplementalChordType(id: "min7_no5", intervals: [.m3, .m7], quality: "m7(no5)"),
        SupplementalChordType(id: "maj7_no5", intervals: [.M3, .M7], quality: "maj7(no5)"),
        SupplementalChordType(id: "min_maj7_no5", intervals: [.m3, .M7], quality: "mMaj7(no5)"),
        SupplementalChordType(id: "dom9_no5", intervals: [.M3, .m7, .M9], quality: "9(no5)"),
        SupplementalChordType(id: "min9_no5", intervals: [.m3, .m7, .M9], quality: "m9(no5)"),
        SupplementalChordType(id: "maj9_no5", intervals: [.M3, .M7, .M9], quality: "maj9(no5)"),
        SupplementalChordType(id: "dom7_sharp9_no5", intervals: [.M3, .m7, .A9], quality: "7(♯9)(no5)"),
        SupplementalChordType(id: "min13_no11", intervals: [.m3, .P5, .m7, .M9, .M13], quality: "m13(no11)"),
        SupplementalChordType(id: "dom13_flat9_no5", intervals: [.M3, .m7, .m9, .M13], quality: "13(♭9)(no5)"),
        SupplementalChordType(id: "dom7_sharp9_flat13", intervals: [.M3, .P5, .m7, .A9, .m13], quality: "7(♯9)(♭13)"),
        SupplementalChordType(id: "dom13_no11", intervals: [.M3, .P5, .m7, .M9, .M13], quality: "13(no11)"),
        SupplementalChordType(id: "dom7_flat5_sharp9", intervals: [.M3, .d5, .m7, .A9], quality: "7(♭5)(♯9)"),
        SupplementalChordType(id: "dom7_sharp11_flat13", intervals: [.M3, .P5, .m7, .A11, .m13], quality: "7(♯11)(♭13)"),
        SupplementalChordType(id: "dom7_sharp11_add13", intervals: [.M3, .P5, .m7, .A11, .M13], quality: "7(♯11)(13)"),
        SupplementalChordType(id: "dom13_sharp9_no5", intervals: [.M3, .m7, .A9, .M13], quality: "13(♯9)(no5)"),
        SupplementalChordType(id: "min13_no5_no11", intervals: [.m3, .m7, .M9, .M13], quality: "m13(no5)(no11)"),
        SupplementalChordType(id: "min_maj9_no5", intervals: [.m3, .M7, .M9], quality: "mMaj9(no5)"),
        SupplementalChordType(id: "min11_no5", intervals: [.m3, .m7, .M9, .P11], quality: "m11(no5)"),
        SupplementalChordType(id: "maj_add9_add11", intervals: [.M3, .P5, .M9, .P11], quality: "(add9)(add11)"),
        SupplementalChordType(id: "dom7_no3", intervals: [.P5, .m7], quality: "7(no3)"),
        SupplementalChordType(id: "maj7_no3", intervals: [.P5, .M7], quality: "maj7(no3)"),
        SupplementalChordType(id: "maj_add9_no5", intervals: [.M3, .M9], quality: "(add9)(no5)"),
        SupplementalChordType(id: "min_add9_no5", intervals: [.m3, .M9], quality: "m(add9)(no5)"),
        SupplementalChordType(id: "dom13_no5_no11", intervals: [.M3, .m7, .M9, .M13], quality: "13(no5)(no11)"),
        SupplementalChordType(id: "dom7_add13_no5", intervals: [.M3, .m7, .M13], quality: "7(add13)(no5)"),

        // Alternate, perhaps better, readings for some collections that already had a reading.
        SupplementalChordType(id: "dom7_sharp5_sharp9", intervals: [.M3, .A5, .m7, .A9], quality: "7(♯5)(♯9)"),
        SupplementalChordType(id: "dom7_flat5_flat9", intervals: [.M3, .d5, .m7, .m9], quality: "7(♭5)(♭9)"),
        SupplementalChordType(id: "dom7_sharp5_flat9", intervals: [.M3, .A5, .m7, .m9], quality: "7(♯5)(♭9)"),
        SupplementalChordType(id: "dom9_flat13", intervals: [.M3, .P5, .m7, .M9, .m13], quality: "9(♭13)"),
        SupplementalChordType(id: "dom7_flat9_flat13", intervals: [.M3, .P5, .m7, .m9, .m13], quality: "7(♭9)(♭13)"),
        SupplementalChordType(id: "dom13_flat9_no11", intervals: [.M3, .P5, .m7, .m9, .M13], quality: "13(♭9)(no11)"),
        SupplementalChordType(id: "dom13_sharp9_no11", intervals: [.M3, .P5, .m7, .A9, .M13], quality: "13(♯9)(no11)"),
        SupplementalChordType(id: "dom7_flat9_no5", intervals: [.M3, .m7, .m9], quality: "7(♭9)(no5)"),
        SupplementalChordType(id: "dim_maj7", intervals: [.m3, .d5, .M7], quality: "°maj7"),
        SupplementalChordType(id: "min_maj7_add13", intervals: [.m3, .P5, .M7, .M13], quality: "mMaj7(add13)"),
    ]

    /// The supplemental types Tonic doesn't already define.
    static let active: [SupplementalChordType] = {
        let tonicIntervalSets = Set(ChordType.allCases.map { Set($0.intervals) })
        return all.filter { !tonicIntervalSets.contains(Set($0.intervals)) }
    }()
}
