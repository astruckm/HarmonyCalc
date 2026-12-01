//
//  PitchClassSet.swift
//  HarmonyCalc
//
//  Created by ASM on 6/25/26.
//  Copyright © 2026 ASM. All rights reserved.
//
//  Post-tonal set theory, following Joseph N. Straus' "Introduction to Post-Tonal Theory".
//  Operates on bare integer pitch classes (0...11) with no spelling context, so it stays
//  independent of the rest of the app.
//

import Foundation

/// Which theorist's packing rule breaks ties between equally spanned rotations when finding normal form, and so prime form.
/// The two disagree on only six set classes (5-20, 6-Z29, 6-31, 7-Z18, 7-20, 8-26). Raw values are stable so the choice can be persisted.
enum SetClassConvention: String, CaseIterable {
    /// John Rahn's rule (used by Straus): break ties packing toward the right, comparing first to second-to-last, then third-to-last, etc.
    case rahn
    /// Allen Forte's rule: break ties packing toward the left, comparing first to second, then first to third, etc.
    case forte
}

struct PitchClassSet {
    let pitchClasses: [Int]
    let convention: SetClassConvention
    // Created on init to ensure it's only computed once
    let normalForm: [Int]

    init(_ pitchClasses: [Int], convention: SetClassConvention = .rahn) {
        self.pitchClasses = pitchClasses
        self.convention = convention
        self.normalForm = PitchClassSet.normalForm(of: pitchClasses, convention: convention)
    }

    // The prime form: the most left-packed of the normal form or its inversion's normal form, transposed to begin on 0.
    var primeForm: [Int] {
        guard normalForm.count >= 2 else { return [] }

        let original = PitchClassSet.transposedToZero(normalForm)
        let invertedNormalForm = PitchClassSet(normalForm.map { PitchClassSet.mod12(-$0) }, convention: convention).normalForm
        let inversion = PitchClassSet.transposedToZero(invertedNormalForm)
        return PitchClassSet.moreLeftPacked(original, inversion)
    }

    // The interval-class vector: how many times each interval class (1...6) occurs in the set.
    var intervalVector: [Int] {
        let pcs = Array(Set(pitchClasses))
        var vector = [Int](repeating: 0, count: 6)
        guard pcs.count >= 2 else { return vector }
        for i in 0..<(pcs.count - 1) {
            for j in (i + 1)..<pcs.count {
                vector[PitchClassSet.intervalClass(between: pcs[i], and: pcs[j]) - 1] += 1
            }
        }
        return vector
    }

    // MARK: - Helpers

    // The rotation with the smallest span from the first pitch class to the last. Ties are broken per `convention`:
    // Rahn compares first to second-to-last, then third-to-last, and so on; Forte compares first to second, then first to third, and so on.
    // A fully symmetric set is broken by choosing the lowest starting pitch class.
    private static func normalForm(of pitchClasses: [Int], convention: SetClassConvention) -> [Int] {
        let deduped = Array(Set(pitchClasses)).sorted()
        guard deduped.count >= 2 else { return [] }
        return allRotations(of: deduped).min { moreCompact($0, $1, convention: convention) } ?? deduped
    }

    private static func mod12(_ value: Int) -> Int {
        let remainder = value % 12
        return remainder < 0 ? remainder + 12 : remainder
    }

    private static func intervalClass(between first: Int, and second: Int) -> Int {
        let semitones = mod12(abs(first - second))
        return semitones <= 6 ? semitones : 12 - semitones
    }

    private static func allRotations(of sortedCollection: [Int]) -> [[Int]] {
        guard !sortedCollection.isEmpty else { return [] }
        var rotations = [[Int]]()
        var rotation = sortedCollection
        for _ in 0..<sortedCollection.count {
            rotations.append(rotation)
            rotation.append(rotation.removeFirst())
        }
        return rotations
    }

    // True when `a` is strictly more compact than `b`: compare the span from the first pitch class to the last, then the remaining spans in `convention`'s order; ties among fully symmetric rotations fall back to the lower starting pitch class for a stable ordering.
    private static func moreCompact(_ a: [Int], _ b: [Int], convention: SetClassConvention) -> Bool {
        let last = a.count - 1
        let tieBreakOffsets: [Int]
        switch convention {
        case .rahn: tieBreakOffsets = Array(stride(from: last - 1, through: 1, by: -1))
        case .forte: tieBreakOffsets = Array(1..<last)
        }
        for offset in [last] + tieBreakOffsets {
            let spanA = mod12(a[offset] - a[0])
            let spanB = mod12(b[offset] - b[0])
            if spanA != spanB { return spanA < spanB }
        }
        return a[0] < b[0]
    }

    private static func transposedToZero(_ set: [Int]) -> [Int] {
        guard let first = set.first else { return [] }
        return set.map { mod12($0 - first) }
    }

    // The more left-packed of two zero-based candidates: the one with the smaller pitch class
    // at the first position where they differ (Straus' prime form comparison).
    private static func moreLeftPacked(_ a: [Int], _ b: [Int]) -> [Int] {
        for index in 1..<a.count {
            if a[index] != b[index] { return a[index] < b[index] ? a : b }
        }
        return a
    }
}
