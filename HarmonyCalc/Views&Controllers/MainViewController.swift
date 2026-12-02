//
//  MainViewController.swift
//  HarmonyCalc
//
//  Created by ASM on 2/24/18.
//  Copyright © 2018 ASM. All rights reserved.
//

import UIKit

class MainViewController: UIViewController, NoteInputDelegate, HarmonySessionObserver, UIPopoverPresentationControllerDelegate {
    //*****************************************
    //MARK: Views
    //*****************************************
    private(set) var chordButton = UIButton(type: .system)
    private(set) var inversionButton = UIButton(type: .system)
    private(set) var normalFormButton = UIButton(type: .system)
    private(set) var primeFormButton = UIButton(type: .system)
    private(set) var forteNameButton = UIButton(type: .system)
    private(set) var intervalVectorButton = UIButton(type: .system)

    private(set) var chord = UILabel()
    private(set) var inversion = UILabel()
    private(set) var normalForm = UILabel()
    private(set) var primeForm = UILabel()
    private(set) var forteName = UILabel()
    private(set) var intervalVector = UILabel()
    private let tonalHeader = UILabel()
    private let setTheoryHeader = UILabel()
    private let sectionDivider = UIView()

    /// Chips for the analysis's alternative chord readings
    private let alternativesScroll = UIScrollView()
    private(set) var alternativesStack = UIStackView()

    private(set) var flatSharp = UIButton(type: .system)
    private(set) var audioOnOff = UIButton(type: .custom)
    private(set) var reset = UIButton(type: .system)
    private let playButton = UIButton(type: .system)
    private(set) var settingsButton = UIButton(type: .system)
    private(set) var piano = PianoView()

    private let collectionsStack = UIStackView()
    private let tonalStack = UIStackView()
    private let atonalStack = UIStackView()
    private let alternativesRow = UIStackView()
    private let chordRow = UIStackView()
    private let tonalSpacer = UIView()
    private let setTheoryRow = UIStackView()
    private let setTheoryRow2 = UIStackView()
    private let setTheorySpacer = UIView()
    private let chordStack = UIStackView()
    private let inversionStack = UIStackView()
    private let normalFormStack = UIStackView()
    private let primeFormStack = UIStackView()
    private let forteNameStack = UIStackView()
    private let intervalVectorStack = UIStackView()
    private let controlsStack = UIStackView()
    /// Region below the controls sized as if the alternatives row were showing, so collectionsStack
    /// stays centered in place (rather than the piano growing) when that row collapses
    private let collectionsArea = UILayoutGuide()

    private var settingsTopConstraint: NSLayoutConstraint?
    private var collectionsTopConstraint: NSLayoutConstraint?
    private var collectionsAreaHeightConstraint: NSLayoutConstraint?
    private var alternativesHeightConstraint: NSLayoutConstraint?
    private var pianoTopConstraint: NSLayoutConstraint?
    private var pianoHeightConstraint: NSLayoutConstraint?
    private var controlsTopConstraint: NSLayoutConstraint?
    private var controlsLeadingConstraint: NSLayoutConstraint?
    private var controlsTrailingConstraint: NSLayoutConstraint?
    private var collectionsBottomConstraint: NSLayoutConstraint?
    private var controlsHeightConstraint: NSLayoutConstraint?
    private var audioWidthConstraint: NSLayoutConstraint?
    private var playWidthConstraint: NSLayoutConstraint?

    private var usesSingleRowLayout: Bool? // nil until first arranged
    private var chipFontSize: CGFloat = 16
    private var setTheoryMinWidths: [(constraint: NSLayoutConstraint, sample: String)] = []

    //*****************************************
    //MARK: Properties
    //*****************************************
    // Built for the largest allowed cap; the Max Notes setting lowers `session.maxNotes`
    let session = HarmonySession(harmonyModel: HarmonyModel(maxNotesInCollection: Defaults.maxNotesRange.upperBound))
    // Mirrors of the persisted settings, refreshed by applySettings()
    private(set) var collectionUsesSharps = true
    private(set) var chordSymbolStyle: ChordSymbolStyle = .standard
    private(set) var setClassConvention: SetClassConvention = .rahn
    private(set) var showsPostTonal = true
    private(set) var audioIsOn = true
    private(set) var playbackMode: PlaybackMode = .block
    let audioOn = UIImage(named: "audio on black.png")
    let audioOff = UIImage(named: "audio off black.png")
    var defaults: Defaults = Defaults()
    /// The analysis's chord readings in display order: the first fills the Chord label and the rest are chips.
    private(set) var displayedReadings: [ChordCandidate] = []

    //*****************************************
    //NoteInputDelegate
    //*****************************************
    let audioEngine = Audio.sharedInstance

    func noteInput(_ source: NoteInputSource, noteOn note: Note) {
        // The session refuses notes past the Max Notes cap; don't sound those
        guard session.add(note) else { return }
        playNote(note)
    }

    func noteInput(_ source: NoteInputSource, noteOff note: Note) {
        stopNote(note)
        session.remove(note)
    }

    func noteInputDidClear(_ source: NoteInputSource) {
        session.clear()
    }

    //*****************************************
    //HarmonySessionObserver
    //*****************************************
    func harmonySessionDidChange(_ session: HarmonySession) {
        piano.displayHeldNotes(session.noteLabels(usingSharps: collectionUsesSharps))
        updateCollectionLabels(usingSharps: collectionUsesSharps)
    }

    //*****************************************
    //MARK: Audio
    //*****************************************
    private func playNote(_ note: Note) {
        let soundFileName = getSoundFileName(of: note)

        if audioIsOn {
            audioEngine.playSound(soundFileName: soundFileName)
        } else {
            let url = audioEngine.urlLookUp(of: soundFileName)
            if let url = url {
                audioEngine.loadSound(at: url)
            }
        }
    }

    func playAllNotes() {
        guard audioIsOn else { return }
        switch playbackMode {
        case .block:
            audioEngine.playSounds()
        case .arpeggio:
            let urls = session.sortedNotes.compactMap { audioEngine.urlLookUp(of: getSoundFileName(of: $0)) }
            audioEngine.playSoundsArpeggiated(in: urls)
        }
    }

    private func stopNote(_ note: Note) {
        let soundFileName = getSoundFileName(of: note)
        let url = audioEngine.urlLookUp(of: soundFileName)
        if let url = url {
            audioEngine.removeSound(at: url)
        }
    }

    private func getSoundFileName(of note: Note) -> String {
        // Sample files are named with flats (e.g. "B♭4")
        let spelling = note.pitchClass.spelling(usingSharps: false)
        let octave = String(note.octave)
        let soundFileName = spelling + octave

        return soundFileName
    }

    //*****************************************
    //MARK: ViewController lifecycle
    //*****************************************
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        buildViewHierarchy()
        activateConstraints()
        wireActions()
        piano.inputDelegate = self
        session.observer = self

        view.addGradientBackground(colorOne: Colors.heavy, colorTwo: Colors.rain)
        view.isMultipleTouchEnabled = true
        piano.isUserInteractionEnabled = true
        piano.isMultipleTouchEnabled = true
        piano.backgroundColor = .darkGray
        reset.setTitle("Clear", for: .normal)

        applySettings()

        applyTraitBasedLayout()
        updateCollectionRowsLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        // Pick up anything changed in Settings
        applySettings()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateCollectionRowsLayout()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.layer.sublayers?.first?.frame = view.bounds
        piano.setNeedsDisplay()
        reset.layer.borderWidth = 2.0
        reset.layer.cornerRadius = 5
        flatSharp.layer.borderWidth = 2.0
        flatSharp.layer.cornerRadius = 5
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        view.layer.sublayers?.first?.frame = CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height) //TODO: Perhaps there is some less hacky-y way to get what view.bounds WILL BE
        super.viewWillTransition(to: size, with: coordinator)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        let sizeClassChanged = traitCollection.horizontalSizeClass != previousTraitCollection?.horizontalSizeClass
            || traitCollection.verticalSizeClass != previousTraitCollection?.verticalSizeClass
        //Layout and note state only depend on the size class. Don't tear down the
        //user's selection on unrelated trait changes (appearance, Dynamic Type, etc.).
        guard sizeClassChanged else { return }
        applyTraitBasedLayout()
        resetNotes()
    }

    //*****************************************
    //MARK: View setup
    //*****************************************
    private func buildViewHierarchy() {
        chordButton.setTitle("Chord", for: .normal)
        inversionButton.setTitle("Inversion", for: .normal)
        normalFormButton.setTitle("Normal", for: .normal)
        primeFormButton.setTitle("Prime", for: .normal)
        forteNameButton.setTitle("Forte", for: .normal)
        intervalVectorButton.setTitle("Vector", for: .normal)
        for button in captionButtons {
            button.setTitleColor(.gray, for: .normal)
            button.contentHorizontalAlignment = .leading
            button.setContentHuggingPriority(.required, for: .horizontal)
            button.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        for label in valueLabels {
            label.textColor = .black
            label.text = " "
            // Long normal forms (up to 7 pitch classes) shrink rather than truncate
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.5
        }

        tonalHeader.attributedText = NSAttributedString(string: "TONAL", attributes: [.kern: 1.0])
        setTheoryHeader.attributedText = NSAttributedString(string: "SET THEORY", attributes: [.kern: 1.0])
        for header in [tonalHeader, setTheoryHeader] {
            header.textColor = .gray
            header.setContentHuggingPriority(.required, for: .horizontal)
            header.setContentCompressionResistancePriority(.required, for: .horizontal)
        }
        // Stretched to match SET THEORY's width so single-row layouts line up
        tonalHeader.setContentHuggingPriority(.defaultLow, for: .horizontal)
        sectionDivider.backgroundColor = UIColor(white: 0, alpha: 0.15)
        for spacer in [tonalSpacer, setTheorySpacer] {
            spacer.setContentHuggingPriority(UILayoutPriority(1), for: .horizontal)
        }

        alternativesScroll.showsHorizontalScrollIndicator = false
        alternativesScroll.translatesAutoresizingMaskIntoConstraints = false
        configureStack(alternativesStack, axis: .horizontal, distribution: .fill, spacing: 8, arranged: [])
        alternativesScroll.addSubview(alternativesStack)

        flatSharp.setTitle("♯ / ♭", for: .normal)
        reset.setTitle("Clear", for: .normal)
        for button in [flatSharp, reset] {
            button.setTitleColor(.black, for: .normal)
            button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6)
        }
        audioOnOff.clipsToBounds = true
        audioOnOff.setImage(audioOff, for: .normal)
        playButton.tintColor = .black
        playButton.setImage(UIImage(named: "Black Play Button 1x"), for: .normal)
        settingsButton.tintColor = .black
        settingsButton.setImage(UIImage(systemName: "gearshape"), for: .normal)
        settingsButton.accessibilityLabel = "Settings"
        // Gear drawn at the trailing edge of its tap area so it lines up with the piano's edge
        settingsButton.contentHorizontalAlignment = .trailing
        settingsButton.translatesAutoresizingMaskIntoConstraints = false

        let pairs: [(UIStackView, UIButton, UILabel)] = [
            (chordStack, chordButton, chord),
            (inversionStack, inversionButton, inversion),
            (normalFormStack, normalFormButton, normalForm),
            (primeFormStack, primeFormButton, primeForm),
            (forteNameStack, forteNameButton, forteName),
            (intervalVectorStack, intervalVectorButton, intervalVector)
        ]
        for (stack, button, label) in pairs {
            configureStack(stack, axis: .horizontal, distribution: .fill, spacing: 6, arranged: [button, label])
            stack.alignment = .center
        }
        // Rows are filled by arrangeCollectionRows(singleRow:)
        for stack in [alternativesRow, chordRow, setTheoryRow, setTheoryRow2] {
            configureStack(stack, axis: .horizontal, distribution: .fill, spacing: 16, arranged: [])
        }
        configureStack(tonalStack, axis: .vertical, distribution: .fill, spacing: 6, arranged: [])
        configureStack(atonalStack, axis: .vertical, distribution: .fill, spacing: 6, arranged: [])
        configureStack(collectionsStack, axis: .vertical, distribution: .fill, spacing: 10, arranged: [tonalStack, sectionDivider, atonalStack])
        configureStack(controlsStack, axis: .horizontal, distribution: .equalCentering, spacing: 20, arranged: [flatSharp, audioOnOff, playButton, reset])

        piano.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(settingsButton)
        view.addSubview(collectionsStack)
        view.addSubview(piano)
        view.addSubview(controlsStack)
        view.addLayoutGuide(collectionsArea)
    }

    private var captionButtons: [UIButton] {
        [chordButton, inversionButton, normalFormButton, primeFormButton, forteNameButton, intervalVectorButton]
    }

    private var valueLabels: [UILabel] {
        [chord, inversion, normalForm, primeForm, forteName, intervalVector]
    }

    private func updateCollectionRowsLayout() {
        let isRegular = traitCollection.verticalSizeClass == .regular && traitCollection.horizontalSizeClass == .regular
        // Single rows fit in phone landscape, but at iPad font sizes only on the widest landscape screens
        // (e.g. 13" iPad Pro); elsewhere use a 2-column grid
        let margins = view.safeAreaInsets.left + view.safeAreaInsets.right + 2 * (controlsLeadingConstraint?.constant ?? 0)
        let singleRow = traitCollection.verticalSizeClass == .compact
            || (isRegular && view.bounds.width - margins >= 1050)
        arrangeCollectionRows(singleRow: singleRow)
    }

    private func arrangeCollectionRows(singleRow: Bool) {
        guard singleRow != usesSingleRowLayout else { return }
        usesSingleRowLayout = singleRow

        if singleRow {
            // TONAL        Chord  Bø7   Inversion  1st   [Dm6]
            // SET THEORY   Normal [9,E,2,5]   Prime (0258)   Forte 4-27   Vector ⟨012111⟩
            setArranged(chordRow, [tonalHeader, chordStack, inversionStack, alternativesScroll, tonalSpacer], distribution: .fill, alignment: .center)
            setArranged(tonalStack, [chordRow])
            setArranged(setTheoryRow, [setTheoryHeader, normalFormStack, primeFormStack, forteNameStack, intervalVectorStack, setTheorySpacer], distribution: .fill, alignment: .firstBaseline)
            setArranged(atonalStack, [setTheoryRow])
        } else {
            // TONAL
            // Chord  Bø7          Inversion  1st
            // [Dm6]
            // SET THEORY
            // Normal [9,E,2,5]    Prime (0258)
            // Forte 4-27          Vector ⟨012111⟩
            setArranged(chordRow, [chordStack, inversionStack], distribution: .fillEqually, alignment: .firstBaseline)
            setArranged(alternativesRow, [alternativesScroll, tonalSpacer], distribution: .fill, alignment: .center)
            setArranged(tonalStack, [tonalHeader, chordRow, alternativesRow])
            setArranged(setTheoryRow, [normalFormStack, primeFormStack], distribution: .fillEqually, alignment: .firstBaseline)
            setArranged(setTheoryRow2, [forteNameStack, intervalVectorStack], distribution: .fillEqually, alignment: .firstBaseline)
            setArranged(atonalStack, [setTheoryHeader, setTheoryRow, setTheoryRow2])
        }
        // Re-created each time: removing the headers from their stacks above drops the old constraint
        tonalHeader.widthAnchor.constraint(equalTo: setTheoryHeader.widthAnchor).isActive = true
        updateAlternativesRowVisibility()
    }

    /// In the stacked layout the alternatives row only takes up space when there are alternate chord reading chips to show
    private func updateAlternativesRowVisibility() {
        let collapsed = usesSingleRowLayout == false && alternativesStack.arrangedSubviews.isEmpty
        if alternativesRow.isHidden != collapsed {
            alternativesRow.isHidden = collapsed
        }
        let rowHeight = (alternativesHeightConstraint?.constant ?? 0) + tonalStack.spacing
        collectionsAreaHeightConstraint?.constant = collapsed ? rowHeight : 0
    }

    private func setArranged(_ stack: UIStackView, _ views: [UIView], distribution: UIStackView.Distribution = .fill, alignment: UIStackView.Alignment = .fill) {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        stack.distribution = distribution
        stack.alignment = alignment
        views.forEach { stack.addArrangedSubview($0) }
    }

    private func configureStack(_ stack: UIStackView, axis: NSLayoutConstraint.Axis, distribution: UIStackView.Distribution, spacing: CGFloat, arranged: [UIView]) {
        stack.axis = axis
        stack.distribution = distribution
        stack.spacing = spacing
        stack.translatesAutoresizingMaskIntoConstraints = false
        arranged.forEach { stack.addArrangedSubview($0) }
    }

    private func activateConstraints() {
        let safeArea = view.safeAreaLayoutGuide

        let settingsTop = settingsButton.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 8)
        let pianoTop = piano.topAnchor.constraint(equalTo: settingsButton.bottomAnchor, constant: 8)
        let alternativesHeight = alternativesScroll.heightAnchor.constraint(equalToConstant: 34)
        // Minimum only: the piano absorbs any leftover vertical space. Below label compression resistance
        // so on short screens (e.g. iPad mini landscape) the piano shrinks rather than clipping labels
        let pianoHeight = piano.heightAnchor.constraint(greaterThanOrEqualToConstant: 192)
        pianoHeight.priority = UILayoutPriority(700)
        let controlsTop = controlsStack.topAnchor.constraint(equalTo: piano.bottomAnchor, constant: 15)
        let collectionsTop = collectionsArea.topAnchor.constraint(equalTo: controlsStack.bottomAnchor, constant: 15)
        let collectionsAreaHeight = collectionsArea.heightAnchor.constraint(equalTo: collectionsStack.heightAnchor)
        // Chips hug their content so the rest of the row stays put; they scroll once the row runs out of room
        let alternativesHug = alternativesScroll.widthAnchor.constraint(equalTo: alternativesStack.widthAnchor)
        alternativesHug.priority = .defaultLow
        // An empty stack has no intrinsic width; without this it (and the scroll view) grows to fill the row
        let alternativesCollapse = alternativesStack.widthAnchor.constraint(equalToConstant: 0)
        alternativesCollapse.priority = UILayoutPriority(200)
        let controlsLeading = controlsStack.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20)
        let controlsTrailing = safeArea.trailingAnchor.constraint(equalTo: controlsStack.trailingAnchor, constant: 20)
        let collectionsBottom = safeArea.bottomAnchor.constraint(equalTo: collectionsArea.bottomAnchor, constant: 10)
        let controlsHeight = controlsStack.heightAnchor.constraint(equalToConstant: 40)
        let audioWidth = audioOnOff.widthAnchor.constraint(lessThanOrEqualToConstant: 55)
        let playWidth = playButton.widthAnchor.constraint(lessThanOrEqualToConstant: 40)

        NSLayoutConstraint.activate([
            settingsButton.trailingAnchor.constraint(equalTo: piano.trailingAnchor),
            settingsTop,
            settingsButton.widthAnchor.constraint(equalToConstant: 44),
            settingsButton.heightAnchor.constraint(equalToConstant: 44),

            collectionsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            collectionsStack.leadingAnchor.constraint(equalTo: controlsStack.leadingAnchor),
            collectionsTop,
            collectionsAreaHeight,
            collectionsStack.centerYAnchor.constraint(equalTo: collectionsArea.centerYAnchor),
            sectionDivider.heightAnchor.constraint(equalToConstant: 1),

            alternativesHeight,
            alternativesHug,
            alternativesCollapse,
            alternativesStack.leadingAnchor.constraint(equalTo: alternativesScroll.contentLayoutGuide.leadingAnchor),
            alternativesStack.trailingAnchor.constraint(equalTo: alternativesScroll.contentLayoutGuide.trailingAnchor),
            alternativesStack.topAnchor.constraint(equalTo: alternativesScroll.contentLayoutGuide.topAnchor),
            alternativesStack.bottomAnchor.constraint(equalTo: alternativesScroll.contentLayoutGuide.bottomAnchor),
            alternativesStack.heightAnchor.constraint(equalTo: alternativesScroll.frameLayoutGuide.heightAnchor),

            piano.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            safeArea.trailingAnchor.constraint(equalTo: piano.trailingAnchor, constant: 20),
            pianoTop,
            pianoHeight,

            controlsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            controlsLeading,
            controlsTrailing,
            controlsTop,
            collectionsBottom,
            controlsHeight,
            audioWidth,
            playWidth
        ])

        settingsTopConstraint = settingsTop
        collectionsTopConstraint = collectionsTop
        collectionsAreaHeightConstraint = collectionsAreaHeight
        alternativesHeightConstraint = alternativesHeight
        pianoTopConstraint = pianoTop
        pianoHeightConstraint = pianoHeight
        controlsTopConstraint = controlsTop
        controlsLeadingConstraint = controlsLeading
        controlsTrailingConstraint = controlsTrailing
        collectionsBottomConstraint = collectionsBottom
        controlsHeightConstraint = controlsHeight
        audioWidthConstraint = audioWidth
        playWidthConstraint = playWidth

        setTheoryMinWidths = [(normalForm, "[0,4,7]"), (primeForm, "(037)"), (forteName, "3-11"), (intervalVector, "⟨001110⟩")].map { label, sample in
            let constraint = label.widthAnchor.constraint(greaterThanOrEqualToConstant: 0)
            constraint.priority = UILayoutPriority(999)
            constraint.isActive = true
            return (constraint, sample)
        }
    }

    private func wireActions() {
        chordButton.addTarget(self, action: #selector(showChordDefinition), for: .touchUpInside)
        inversionButton.addTarget(self, action: #selector(showInversionDefinition), for: .touchUpInside)
        normalFormButton.addTarget(self, action: #selector(showNormalFormDefinition), for: .touchUpInside)
        primeFormButton.addTarget(self, action: #selector(showPrimeFormDefinition), for: .touchUpInside)
        forteNameButton.addTarget(self, action: #selector(showForteNameDefinition), for: .touchUpInside)
        intervalVectorButton.addTarget(self, action: #selector(showIntervalVectorDefinition), for: .touchUpInside)
        flatSharp.addTarget(self, action: #selector(switchFlatSharp(_:)), for: .touchUpInside)
        audioOnOff.addTarget(self, action: #selector(audioOnOff(_:)), for: .touchUpInside)
        playButton.addTarget(self, action: #selector(playChord(_:)), for: .touchUpInside)
        reset.addTarget(self, action: #selector(resetNotes(_:)), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(showSettings(_:)), for: .touchUpInside)
    }

    private func applyTraitBasedLayout() {
        let compactHeight = traitCollection.verticalSizeClass == .compact
        let compactWidth = traitCollection.horizontalSizeClass == .compact
        let isRegular = traitCollection.verticalSizeClass == .regular && traitCollection.horizontalSizeClass == .regular
        let isPhonePortrait = traitCollection.verticalSizeClass == .regular && compactWidth

        let captionFontSize: CGFloat = isRegular ? 22 : (compactHeight ? 14 : 15)
        let valueFontSize: CGFloat = isRegular ? 30 : (compactHeight ? 18 : 20)
        for button in captionButtons {
            button.titleLabel?.font = UIFont.systemFont(ofSize: captionFontSize)
        }
        for label in valueLabels {
            label.font = UIFont.systemFont(ofSize: valueFontSize, weight: .bold)
        }
        for header in [tonalHeader, setTheoryHeader] {
            header.font = UIFont.systemFont(ofSize: isRegular ? 16 : (compactHeight ? 11 : 12), weight: .bold)
        }
        let valueFont = UIFont.systemFont(ofSize: valueFontSize, weight: .bold)
        for (constraint, sample) in setTheoryMinWidths {
            constraint.constant = ceil((sample as NSString).size(withAttributes: [.font: valueFont]).width)
        }
        chipFontSize = isRegular ? 22 : (compactHeight ? 14 : 16)
        let controlFontSize: CGFloat = isRegular ? 40 : 26
        flatSharp.titleLabel?.font = UIFont.systemFont(ofSize: controlFontSize)
        reset.titleLabel?.font = UIFont.systemFont(ofSize: controlFontSize)

        collectionsStack.spacing = isRegular ? 16 : (compactHeight ? 8 : 10)
        tonalStack.spacing = isRegular ? 12 : (compactHeight ? 2 : 6)
        atonalStack.spacing = isRegular ? 12 : (compactHeight ? 2 : 6)
        for stack in [chordRow, setTheoryRow, setTheoryRow2] {
            stack.spacing = isRegular ? 32 : 16
        }
        controlsStack.spacing = isPhonePortrait ? 15 : 20

        settingsTopConstraint?.constant = isRegular ? 20 : (compactHeight ? 0 : 8)
        collectionsTopConstraint?.constant = compactHeight ? 5 : (isRegular ? 40 : 15)
        let settingsSymbolSize: CGFloat = isRegular ? 30 : 22
        settingsButton.setPreferredSymbolConfiguration(UIImage.SymbolConfiguration(pointSize: settingsSymbolSize), forImageIn: .normal)
        alternativesHeightConstraint?.constant = isRegular ? 48 : (compactHeight ? 28 : 34)
        pianoTopConstraint?.constant = isRegular ? 20 : (compactHeight ? 0 : 8)
        pianoHeightConstraint?.constant = compactHeight ? 124 : (isPhonePortrait ? 144 : 192)
        controlsTopConstraint?.constant = isRegular ? 40 : 15
        controlsLeadingConstraint?.constant = compactHeight ? 40 : (isRegular ? 120 : 20)
        controlsTrailingConstraint?.constant = compactHeight ? 40 : (isRegular ? 120 : 20)
        collectionsBottomConstraint?.constant = isRegular ? 40 : 10
        controlsHeightConstraint?.constant = isRegular ? 60 : 40
        audioWidthConstraint?.constant = isRegular ? 75 : 55
        playWidthConstraint?.constant = isRegular ? 55 : 40
        updateAlternativesRowVisibility()
    }

    //*****************************************
    //MARK: Navigation (Popovers)
    //*****************************************
    @objc private func showChordDefinition() {
        showDefinition(for: .chord, from: chordButton)
    }

    @objc private func showInversionDefinition() {
        showDefinition(for: .inversion, from: inversionButton)
    }

    @objc private func showNormalFormDefinition() {
        showDefinition(for: .normalForm, from: normalFormButton)
    }

    @objc private func showPrimeFormDefinition() {
        showDefinition(for: .primeForm, from: primeFormButton)
    }

    @objc private func showForteNameDefinition() {
        showDefinition(for: .forteName, from: forteNameButton)
    }

    @objc private func showIntervalVectorDefinition() {
        showDefinition(for: .intervalVector, from: intervalVectorButton)
    }

    private func showDefinition(for topic: DefinitionsViewController.Topic, from button: UIButton) {
        let vc = DefinitionsViewController()
        vc.topic = topic
        vc.modalPresentationStyle = .popover
        // Hand the popover its ceiling; it sizes itself to its text within these bounds.
        vc.maxContentSize = CGSize(width: view.bounds.width * 0.9,
                                   height: view.bounds.height * 0.8)

        let controller = vc.popoverPresentationController
        controller?.delegate = self
        controller?.permittedArrowDirections = .down
        controller?.sourceView = button
        controller?.sourceRect = button.bounds

        present(vc, animated: true)
    }

    func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        return UIModalPresentationStyle.none
    }

    //*****************************************
    //MARK: Actions
    //*****************************************
    @objc func showSettings(_ sender: UIButton) {
        let settings = SettingsViewController(defaults: defaults)
        if let navigationController = navigationController {
            navigationController.pushViewController(settings, animated: true)
        } else {
            settings.navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .done, primaryAction: UIAction { [weak settings] _ in
                settings?.dismiss(animated: true)
            })
            present(UINavigationController(rootViewController: settings), animated: true)
        }
    }

    // The quick toggles write the setting, then refresh the screen the same way returning from Settings does
    @objc func audioOnOff(_ sender: UIButton) {
        defaults.writeAudioSetting(!audioIsOn)
        applySettings()
    }

    @objc func resetNotes(_ sender: UIButton) {
        resetNotes()
    }

    @objc func playChord(_ sender: UIButton) {
        playAllNotes()
    }

    @objc func switchFlatSharp(_ sender: UIButton) {
        defaults.writeCollectionUsesSharps(!collectionUsesSharps)
        applySettings()
    }

    func resetNotes() {
        session.clear()
        piano.displayHeldNotes([:])
        audioEngine.players = [:]
        updateCollectionLabels(usingSharps: collectionUsesSharps)
    }

    //*****************************************
    //MARK: Settings
    //*****************************************
    /// Reads every setting from `defaults` and redraws whatever depends on them
    func applySettings() {
        audioIsOn = defaults.readAudioSetting()
        audioOnOff.setImage(audioIsOn ? audioOn : audioOff, for: .normal)
        playbackMode = defaults.readPlaybackMode()
        collectionUsesSharps = defaults.readCollectionUsesSharps()
        chordSymbolStyle = defaults.readChordSymbolStyle()
        setClassConvention = defaults.readSetClassConvention()
        session.maxNotes = defaults.readMaxNotes()
        piano.highlightColor = defaults.readKeyHighlightColor().color
        piano.showsNoteNames = defaults.readShowsNoteNamesOnKeys()

        // Hidden set theory collapses out of collectionsStack and the piano grows into the space
        showsPostTonal = defaults.readShowsPostTonal()
        for view in [sectionDivider, atonalStack] where view.isHidden == showsPostTonal {
            view.isHidden = !showsPostTonal
        }

        piano.displayHeldNotes(session.noteLabels(usingSharps: collectionUsesSharps))
        updateCollectionLabels(usingSharps: collectionUsesSharps)
    }

    //*****************************************
    //MARK: Get chords/collections
    //*****************************************
    func updateCollectionLabels(usingSharps: Bool) {
        let normalFormText: String
        let primeFormText: String
        let forteNameText: String
        let intervalVectorText: String
        var readings: [ChordCandidate] = []

        if session.pitchClasses.count > 1 {
            let analysis = session.analysis(usingSharps: usingSharps, setClassConvention: setClassConvention)

            let normalFormAsString = analysis.normalForm.map { pitchClassText($0.rawValue) }
            normalFormText = "[" + normalFormAsString.joined(separator: ",") + "]"

            let primeFormAsString = analysis.primeForm.map { pitchClassText($0) }
            primeFormText = "(" + primeFormAsString.joined() + ")"
            forteNameText = analysis.forteName ?? " "
            intervalVectorText = "⟨" + analysis.intervalVector.map(String.init).joined() + "⟩"
            if let primary = analysis.primary {
                readings = [primary] + analysis.alternatives
            }
        } else {
            normalFormText = " "
            primeFormText = " "
            forteNameText = " "
            intervalVectorText = " "
        }

        normalForm.text = normalFormText
        primeForm.text = primeFormText
        forteName.text = forteNameText
        intervalVector.text = intervalVectorText
        displayedReadings = readingsKeepingDisplayOrder(readings)
        updateChordLabels()
        updateAlternativeChips()
    }

    /// Carries a chip swap over to a fresh analysis when it has the same readings (e.g. after a ♯/♭ respelling
    /// or an octave doubling), re-spelled as the new analysis spells them. Any other change resets to the analysis's order.
    private func readingsKeepingDisplayOrder(_ readings: [ChordCandidate]) -> [ChordCandidate] {
        guard displayedReadings.count == readings.count else { return readings }
        func isSameReading(_ a: ChordCandidate, _ b: ChordCandidate) -> Bool {
            a.root == b.root && a.quality == b.quality && a.inversion == b.inversion
        }
        var remaining = readings
        var ordered: [ChordCandidate] = []
        for shown in displayedReadings {
            guard let index = remaining.firstIndex(where: { isSameReading($0, shown) }) else { return readings }
            ordered.append(remaining.remove(at: index))
        }
        return ordered
    }

    private func updateChordLabels() {
        if let shown = displayedReadings.first {
            chord.text = ChordSymbolFormatter.symbol(for: shown, style: chordSymbolStyle)
            inversion.text = shown.inversion
        } else {
            chord.text = " "
            inversion.text = " "
        }
    }

    private func updateAlternativeChips() {
        alternativesStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (index, candidate) in displayedReadings.enumerated().dropFirst() {
            let chip = makeChip(title: ChordSymbolFormatter.symbol(for: candidate, style: chordSymbolStyle))
            chip.tag = index
            alternativesStack.addArrangedSubview(chip)
        }
        alternativesScroll.contentOffset = .zero
        updateAlternativesRowVisibility()
    }

    /// Swaps the tapped chip's reading into the Chord label; the reading it replaces takes the chip's place
    @objc private func chipTapped(_ chip: UIButton) {
        let index = chip.tag
        guard displayedReadings.indices.contains(index), index > 0 else { return }
        displayedReadings.swapAt(0, index)
        // Retitle in place rather than rebuilding the chips, so the row keeps its scroll position
        chip.configuration?.title = ChordSymbolFormatter.symbol(for: displayedReadings[index], style: chordSymbolStyle)
        updateChordLabels()
        UIAccessibility.post(notification: .announcement, argument: chord.text)
    }

    private func makeChip(title: String) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.title = title
        config.baseForegroundColor = .black
        config.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14)
        config.background.backgroundColor = .white
        config.background.strokeColor = UIColor(white: 0.8, alpha: 1)
        config.background.strokeWidth = 1
        config.background.cornerRadius = 10
        let font = UIFont.systemFont(ofSize: chipFontSize, weight: .semibold)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = font
            return attributes
        }
        let chip = UIButton(configuration: config)
        // Keep chips at their natural width; the scroll view handles overflow
        chip.setContentHuggingPriority(.required, for: .horizontal)
        chip.setContentCompressionResistancePriority(.required, for: .horizontal)
        chip.accessibilityHint = "Shows this reading as the chord"
        chip.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
        return chip
    }

    /// A pitch class as a single character, with T for 10 and E for 11
    private func pitchClassText(_ pitchClass: Int) -> String {
        switch pitchClass {
        case 10: return "T"
        case 11: return "E"
        default: return String(pitchClass)
        }
    }
}
