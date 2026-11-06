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

    /// Every supplemental type, in ranking-tiebreak order (they sort after all of Tonic's types).
    static let all: [SupplementalChordType] = [
        SupplementalChordType(id: "five", intervals: [.P5], quality: "5"),
        SupplementalChordType(id: "maj_addSharp4", intervals: [.M3, .P5, .A11], quality: "(add♯4)"),
        SupplementalChordType(id: "min_6_9", intervals: [.m3, .P5, .M6, .M9], quality: "m(add6)(add9)"),
        SupplementalChordType(id: "maj7_sharp5_addSharp11", intervals: [.M3, .A5, .M7, .A11], quality: "maj7(♯5)(add♯11)"),
    ]

    /// The supplemental types Tonic doesn't already define.
    static let active: [SupplementalChordType] = {
        let tonicIntervalSets = Set(ChordType.allCases.map { Set($0.intervals) })
        return all.filter { !tonicIntervalSets.contains(Set($0.intervals)) }
    }()
}
