//
//  SettingsViewController.swift
//  HarmonyCalc
//
//  Created by ASM on 11/20/26.
//  Copyright © 2026 ASM. All rights reserved.
//

import UIKit

final class SettingsViewController: UITableViewController {
    enum Section: Int, CaseIterable {
        case audio, notation, theory, input

        var title: String {
            switch self {
            case .audio: return "Audio"
            case .notation: return "Notation"
            case .theory: return "Theory"
            case .input: return "Input"
            }
        }

        var footer: String? {
            switch self {
            case .theory: return "Rahn and Forte find normal and prime forms slightly differently; they disagree on six set classes, e.g. 5-20 is (01568) for Rahn and (01378) for Forte."
            default: return nil
            }
        }

        var rows: [Row] {
            switch self {
            case .audio: return [.sound, .playbackMode]
            case .notation: return [.accidentals, .chordSymbolStyle]
            case .theory: return [.showsPostTonal, .maxNotes, .setClassConvention]
            case .input: return [.keyHighlightColor, .showsNoteNames] // TODO: add .inputMethod once guitar strings or other input method is added
            }
        }
    }

    enum Row: CaseIterable {
        case sound, playbackMode
        case accidentals, chordSymbolStyle
        case showsPostTonal, maxNotes, setClassConvention
        case inputMethod, keyHighlightColor, showsNoteNames
    }

    static func indexPath(for row: Row) -> IndexPath? {
        for section in Section.allCases {
            if let index = section.rows.firstIndex(of: row) {
                return IndexPath(row: index, section: section.rawValue)
            }
        }
        return nil
    }

    let defaults: Defaults

    init(defaults: Defaults) {
        self.defaults = defaults
        super.init(style: .insetGrouped)
        title = "Settings"
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
        // Show choices made on a pushed choice list
        tableView.reloadData()
    }

    // MARK: Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return Section.allCases.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Section(rawValue: section)?.rows.count ?? 0
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return Section(rawValue: section)?.title
    }

    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        return Section(rawValue: section)?.footer
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        guard let row = row(at: indexPath) else { return cell }
        cell.selectionStyle = .none
        var content = UIListContentConfiguration.valueCell()

        switch row {
        case .sound:
            content.text = "Sound"
            cell.accessoryView = makeSwitch(isOn: defaults.readAudioSetting()) { [weak self] isOn in
                self?.defaults.writeAudioSetting(isOn)
            }
        case .playbackMode:
            content.text = "Playback"
            cell.accessoryView = makeSegmentedControl(PlaybackMode.self, selected: defaults.readPlaybackMode(), titles: { $0.title }) { [weak self] mode in
                self?.defaults.writePlaybackMode(mode)
            }
        case .accidentals:
            content.text = "Accidentals"
            let usesSharps = defaults.readCollectionUsesSharps()
            cell.accessoryView = makeSegmentedControl([true, false], selected: usesSharps, titles: { $0 ? "♯ Sharps" : "♭ Flats" }) { [weak self] usesSharps in
                self?.defaults.writeCollectionUsesSharps(usesSharps)
            }
        case .chordSymbolStyle:
            content.text = "Chord Symbols"
            cell.accessoryView = makeSegmentedControl(ChordSymbolStyle.self, selected: defaults.readChordSymbolStyle(), titles: { $0.title }) { [weak self] style in
                self?.defaults.writeChordSymbolStyle(style)
            }
        case .showsPostTonal:
            content.text = "Show Set Theory"
            cell.accessoryView = makeSwitch(isOn: defaults.readShowsPostTonal()) { [weak self] shows in
                self?.defaults.writeShowsPostTonal(shows)
            }
        case .maxNotes:
            content.text = "Max Notes"
            content.secondaryText = String(defaults.readMaxNotes())
            cell.accessoryView = makeMaxNotesStepper()
        case .setClassConvention:
            content.text = "Normal & Prime Form"
            cell.accessoryView = makeSegmentedControl(SetClassConvention.self, selected: defaults.readSetClassConvention(), titles: { $0.title }) { [weak self] convention in
                self?.defaults.writeSetClassConvention(convention)
            }
        case .inputMethod:
            content.text = "Input Method"
            content.secondaryText = defaults.readInputMethod().title
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        case .keyHighlightColor:
            content.text = "Held Key Color"
            let color = defaults.readKeyHighlightColor()
            content.secondaryText = color.title
            content.image = color.swatch
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
        case .showsNoteNames:
            content.text = "Note Names on Keys"
            cell.accessoryView = makeSwitch(isOn: defaults.readShowsNoteNamesOnKeys()) { [weak self] shows in
                self?.defaults.writeShowsNoteNamesOnKeys(shows)
            }
        }
        cell.contentConfiguration = content
        return cell
    }

    // MARK: Table view delegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch row(at: indexPath) {
        case .inputMethod:
            let methods = InputMethod.allCases
            let choices = SettingsChoiceViewController(title: "Input Method",
                                                       options: methods.map { ($0.title, nil) },
                                                       selectedIndex: methods.firstIndex(of: defaults.readInputMethod())) { [weak self] index in
                guard methods.count > index else { return }
                self?.defaults.writeInputMethod(methods[index])
            }
            navigationController?.pushViewController(choices, animated: true)
        case .keyHighlightColor:
            let colors = KeyHighlightColor.allCases
            let choices = SettingsChoiceViewController(title: "Held Key Color",
                                                       options: colors.map { ($0.title, $0.swatch) },
                                                       selectedIndex: colors.firstIndex(of: defaults.readKeyHighlightColor())) { [weak self] index in
                guard colors.count > index else { return }
                self?.defaults.writeKeyHighlightColor(colors[index])
            }
            navigationController?.pushViewController(choices, animated: true)
        default:
            break
        }
    }

    // MARK: Helpers

    func row(at indexPath: IndexPath) -> Row? {
        guard let section = Section(rawValue: indexPath.section), section.rows.indices.contains(indexPath.row) else { return nil }
        return section.rows[indexPath.row]
    }

    private func makeSwitch(isOn: Bool, onChange: @escaping (Bool) -> Void) -> UISwitch {
        let toggle = UISwitch()
        toggle.isOn = isOn
        toggle.addAction(UIAction { action in
            guard let toggle = action.sender as? UISwitch else { return }
            onChange(toggle.isOn)
        }, for: .valueChanged)
        return toggle
    }

    private func makeSegmentedControl<Option: CaseIterable & Equatable>(_ type: Option.Type, selected: Option, titles: (Option) -> String, onChange: @escaping (Option) -> Void) -> UISegmentedControl {
        return makeSegmentedControl(Array(type.allCases), selected: selected, titles: titles, onChange: onChange)
    }

    private func makeSegmentedControl<Option: Equatable>(_ options: [Option], selected: Option, titles: (Option) -> String, onChange: @escaping (Option) -> Void) -> UISegmentedControl {
        let control = UISegmentedControl(items: options.map(titles))
        control.selectedSegmentIndex = options.firstIndex(of: selected) ?? UISegmentedControl.noSegment
        control.addAction(UIAction { action in
            guard let control = action.sender as? UISegmentedControl,
                  options.indices.contains(control.selectedSegmentIndex) else { return }
            onChange(options[control.selectedSegmentIndex])
        }, for: .valueChanged)
        control.sizeToFit()
        return control
    }

    private func makeMaxNotesStepper() -> UIStepper {
        let stepper = UIStepper()
        stepper.minimumValue = Double(Defaults.maxNotesRange.lowerBound)
        stepper.maximumValue = Double(Defaults.maxNotesRange.upperBound)
        stepper.value = Double(defaults.readMaxNotes())
        stepper.accessibilityLabel = "Max Notes"
        stepper.addAction(UIAction { [weak self] action in
            guard let self = self, let stepper = action.sender as? UIStepper else { return }
            self.defaults.writeMaxNotes(Int(stepper.value))
            // Update the count in place; reloading the row would interrupt a press-and-hold
            if let indexPath = SettingsViewController.indexPath(for: .maxNotes),
               let cell = self.tableView.cellForRow(at: indexPath),
               var content = cell.contentConfiguration as? UIListContentConfiguration {
                content.secondaryText = String(self.defaults.readMaxNotes())
                cell.contentConfiguration = content
            }
        }, for: .valueChanged)
        return stepper
    }
}

/// A checkmark list for picking one of several options, in the style of the Settings app
final class SettingsChoiceViewController: UITableViewController {
    let options: [(title: String, image: UIImage?)]
    private(set) var selectedIndex: Int?
    private let onSelect: (Int) -> Void

    init(title: String, options: [(title: String, image: UIImage?)], selectedIndex: Int?, onSelect: @escaping (Int) -> Void) {
        self.options = options
        self.selectedIndex = selectedIndex
        self.onSelect = onSelect
        super.init(style: .insetGrouped)
        self.title = title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return options.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        guard options.count > indexPath.row else { return cell }
        var content = UIListContentConfiguration.cell()
        content.text = options[indexPath.row].title
        content.image = options[indexPath.row].image
        cell.contentConfiguration = content
        let isSelected = indexPath.row == selectedIndex
        cell.accessoryType = isSelected ? .checkmark : .none
        cell.accessibilityTraits = isSelected ? [.button, .selected] : .button
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard indexPath.row != selectedIndex else { return }
        selectedIndex = indexPath.row
        onSelect(indexPath.row)
        tableView.reloadData()
    }
}

// MARK: Option titles

extension PlaybackMode {
    var title: String {
        switch self {
        case .block: return "Block"
        case .arpeggio: return "Arpeggio"
        }
    }
}

extension ChordSymbolStyle {
    /// A sample symbol in this style
    var title: String {
        switch self {
        case .standard: return "Cmaj7"
        case .symbolic: return "CΔ7"
        }
    }
}

extension SetClassConvention {
    var title: String {
        switch self {
        case .rahn: return "Rahn"
        case .forte: return "Forte"
        }
    }
}

extension InputMethod {
    var title: String {
        switch self {
        case .piano: return "Piano"
        }
    }
}

extension KeyHighlightColor {
    var title: String {
        rawValue.capitalized
    }

    var swatch: UIImage? {
        UIImage(systemName: "circle.fill")?.withTintColor(color, renderingMode: .alwaysOriginal)
    }
}
