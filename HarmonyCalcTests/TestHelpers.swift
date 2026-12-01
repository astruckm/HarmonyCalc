//
//  TestHelpers.swift
//  HarmonyCalcTests
//
//  Created by Andrew Struck-Marcell on 2/2/23.
//  Copyright © 2023 ASM. All rights reserved.
//

@testable import HarmonyCalc
import UIKit

func tap(_ button: UIButton) {
    button.sendActions(for: .touchUpInside)
}

func makeNote(_ pitchClass: PitchClass, _ octave: Int, spelledAs preferredSpelling: NoteLetter? = nil) -> Note {
    guard let note = Note(pitchClass: pitchClass, octave: octave, preferredSpelling: preferredSpelling) else {
        preconditionFailure("Invalid test note: \(pitchClass) octave \(octave)")
    }
    return note
}

class FakeUserDefaults: UserDefaultsProtocol {
    var settings: [String: Any] = [:]

    func bool(forKey defaultName: String) -> Bool {
        return settings[defaultName] as? Bool ?? false
    }

    func set(_ value: Bool, forKey defaultName: String) {
        settings[defaultName] = value
    }

    func object(forKey defaultName: String) -> Any? {
        return settings[defaultName]
    }

    func set(_ value: Any?, forKey defaultName: String) {
        settings[defaultName] = value
    }

}
