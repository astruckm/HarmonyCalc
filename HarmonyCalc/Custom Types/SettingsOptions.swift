//
//  SettingsOptions.swift
//  HarmonyCalc
//
//  Created by ASM on 11/20/26.
//  Copyright © 2026 ASM. All rights reserved.
//
//  Choices offered in Settings that don't belong to a model type. Raw values are stable so they can be persisted.
//  (`ChordSymbolStyle` lives with `ChordSymbolFormatter`, `SetClassConvention` with `PitchClassSet`.)
//

import Foundation

/// How the play button sounds the held notes.
enum PlaybackMode: String, CaseIterable {
    /// All notes at once.
    case block
    /// One note at a time, lowest to highest.
    case arpeggio
}

/// Where notes come from. Only the piano exists today; later phases add more.
enum InputMethod: String, CaseIterable {
    case piano
}

/// Fill color for held piano keys.
enum KeyHighlightColor: String, CaseIterable {
    case blue
    case green
    case orange
    case purple
    case red
}
