//
//  UserDefaults.swift
//  HarmonyCalc
//
//  Created by ASM on 8/20/18.
//  Copyright © 2018 ASM. All rights reserved.
//

import Foundation

protocol UserDefaultsProtocol: AnyObject {
    func bool(forKey defaultName: String) -> Bool
    func set(_ value: Bool, forKey defaultName: String)
    func object(forKey defaultName: String) -> Any?
    func set(_ value: Any?, forKey defaultName: String)
}

extension UserDefaults: UserDefaultsProtocol { }

final class Defaults {
    private(set) var userDefaults: UserDefaultsProtocol
    let audioIsOn = "audioIsOn"
    let collectionUsesSharps = "collectionUsesSharps"
    let playbackMode = "playbackMode"
    let chordSymbolStyle = "chordSymbolStyle"
    let showsPostTonal = "showsPostTonal"
    let maxNotes = "maxNotes"
    let setClassConvention = "setClassConvention"
    let inputMethod = "inputMethod"
    let keyHighlightColor = "keyHighlightColor"
    let showsNoteNamesOnKeys = "showsNoteNamesOnKeys"

    static let maxNotesRange = 2...12
    static let defaultMaxNotes = 7

    init(defaultsObj: UserDefaultsProtocol = UserDefaults.standard) {
        self.userDefaults = defaultsObj
    }

    // MARK: Audio

    func readAudioSetting() -> Bool {
        return userDefaults.bool(forKey: audioIsOn)
    }

    func writeAudioSetting(_ isOn: Bool) {
        userDefaults.set(isOn, forKey: audioIsOn)
    }

    func readPlaybackMode() -> PlaybackMode {
        return readEnum(forKey: playbackMode) ?? .block
    }

    func writePlaybackMode(_ mode: PlaybackMode) {
        writeEnum(mode, forKey: playbackMode)
    }

    // MARK: Notation

    func readCollectionUsesSharps() -> Bool {
        return userDefaults.bool(forKey: collectionUsesSharps)
    }

    func writeCollectionUsesSharps(_ usesSharps: Bool) {
        userDefaults.set(usesSharps, forKey: collectionUsesSharps)
    }

    func readChordSymbolStyle() -> ChordSymbolStyle {
        return readEnum(forKey: chordSymbolStyle) ?? .standard
    }

    func writeChordSymbolStyle(_ style: ChordSymbolStyle) {
        writeEnum(style, forKey: chordSymbolStyle)
    }

    // MARK: Theory

    func readShowsPostTonal() -> Bool {
        return readBool(forKey: showsPostTonal, default: true)
    }

    func writeShowsPostTonal(_ shows: Bool) {
        userDefaults.set(shows, forKey: showsPostTonal)
    }

    /// Always within `maxNotesRange`; anything stored outside it is clamped.
    func readMaxNotes() -> Int {
        guard let stored = userDefaults.object(forKey: maxNotes) as? Int else { return Defaults.defaultMaxNotes }
        return min(max(stored, Defaults.maxNotesRange.lowerBound), Defaults.maxNotesRange.upperBound)
    }

    func writeMaxNotes(_ count: Int) {
        let clamped = min(max(count, Defaults.maxNotesRange.lowerBound), Defaults.maxNotesRange.upperBound)
        userDefaults.set(clamped, forKey: maxNotes)
    }

    func readSetClassConvention() -> SetClassConvention {
        return readEnum(forKey: setClassConvention) ?? .rahn
    }

    func writeSetClassConvention(_ convention: SetClassConvention) {
        writeEnum(convention, forKey: setClassConvention)
    }

    // MARK: Input

    func readInputMethod() -> InputMethod {
        return readEnum(forKey: inputMethod) ?? .piano
    }

    func writeInputMethod(_ method: InputMethod) {
        writeEnum(method, forKey: inputMethod)
    }

    func readKeyHighlightColor() -> KeyHighlightColor {
        return readEnum(forKey: keyHighlightColor) ?? .blue
    }

    func writeKeyHighlightColor(_ color: KeyHighlightColor) {
        writeEnum(color, forKey: keyHighlightColor)
    }

    func readShowsNoteNamesOnKeys() -> Bool {
        return readBool(forKey: showsNoteNamesOnKeys, default: true)
    }

    func writeShowsNoteNamesOnKeys(_ shows: Bool) {
        userDefaults.set(shows, forKey: showsNoteNamesOnKeys)
    }

    // MARK: Helpers

    /// For settings whose unset value isn't `false`
    private func readBool(forKey key: String, default defaultValue: Bool) -> Bool {
        return userDefaults.object(forKey: key) as? Bool ?? defaultValue
    }

    /// Nil when unset or when the stored raw value is no longer a case
    private func readEnum<T: RawRepresentable>(forKey key: String) -> T? where T.RawValue == String {
        guard let rawValue = userDefaults.object(forKey: key) as? String else { return nil }
        return T(rawValue: rawValue)
    }

    private func writeEnum<T: RawRepresentable>(_ value: T, forKey key: String) where T.RawValue == String {
        userDefaults.set(value.rawValue, forKey: key)
    }
}
