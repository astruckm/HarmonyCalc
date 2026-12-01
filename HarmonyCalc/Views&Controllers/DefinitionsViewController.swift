//
//  DefinitionsViewController.swift
//  HarmonyCalc
//
//  Created by ASM on 5/16/18.
//  Copyright © 2018 ASM. All rights reserved.
//

import UIKit

class DefinitionsViewController: UIViewController {
    enum Topic: String, CaseIterable {
        case chord = "Chord"
        case inversion = "Inversion"
        case normalForm = "Normal Form"
        case primeForm = "Prime Form"
        case forteName = "Forte Name"
        case intervalVector = "Interval Vector"

        var text: String {
            switch self {
            case .chord:
                return """
                Maj = Major
                min = Minor
                o   = Diminished
                +   = Augmented
                ø⁷  = Half diminished seventh
                Sus = Suspension
                """
            case .inversion:
                return "Whether the chord is in root position or is an inversion of the chord. Determined by the lowest (bass) note."
            case .normalForm:
                return """
                Normal form is the most compact ordering of the notes in a chord (or "collection," in music set theory).
                0 = C, 1 = C♯/D♭, 2 = D, 3 = D♯/E♭, 4 = E, 5 = F, 6 = F♯/G♭, 7 = G, 8 = G♯/A♭, 9 = A, t(10) = A♯/B♭, e(11) = B
                """
            case .primeForm:
                return "Prime form takes the collection's normal form, then transposes it so its first note is 0 and compares it against its inversion to find the most compact version. This classifies the collection in a more general form by its intervals. HarmonyCalc uses John Rahn's version of prime form by default; Allen Forte's version can be chosen in Settings."
            case .forteName:
                return "Allen Forte's catalog name for the collection's set class. The first number is how many distinct pitch classes it has; the second is its position in Forte's list. A \"Z\" marks Z-related set classes: different collections that share the same interval vector."
            case .intervalVector:
                return "Counts every interval between pairs of notes in the collection, by interval class from 1 (minor 2nd/major 7th) to 6 (tritone). For example, ⟨012111⟩ has no minor 2nds, one major 2nd, two minor 3rds, and one each of major 3rds, perfect 4ths and tritones."
            }
        }
    }

    private enum Layout {
        static let minWidth: CGFloat = 240
        /// Roughly what UIKit's `readableContentGuide` targets
        static let readableMaxWidth: CGFloat = 672
        /// Target width as a fraction of the space the presenter allows.
        static let idealWidthFraction: CGFloat = 0.7
        /// Interior padding.
        static let textInsets = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        /// A floor of two lines.
        static func minHeight(for font: UIFont) -> CGFloat {
            font.lineHeight * 2 + textInsets.top + textInsets.bottom
        }
    }

    private(set) lazy var definition: UITextView = {
        let textView = UITextView()
        textView.isEditable = false
        textView.backgroundColor = .white
        textView.textColor = .black
        textView.font = UIFont.systemFont(ofSize: 12)
        textView.textContainerInset = Layout.textInsets
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()

    var topic: Topic?

    /// The largest the popover may become, supplied by the presenter (which knows how much room it has).
    var maxContentSize = CGSize(width: 320, height: 480)

    override func loadView() {
        let rootView = UIView()
        rootView.backgroundColor = .white
        rootView.addSubview(definition)

        NSLayoutConstraint.activate([
            definition.topAnchor.constraint(equalTo: rootView.safeAreaLayoutGuide.topAnchor),
            definition.bottomAnchor.constraint(equalTo: rootView.safeAreaLayoutGuide.bottomAnchor),
            definition.leadingAnchor.constraint(equalTo: rootView.safeAreaLayoutGuide.leadingAnchor),
            definition.trailingAnchor.constraint(equalTo: rootView.safeAreaLayoutGuide.trailingAnchor)
        ])

        view = rootView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        if presentingViewController?.traitCollection.verticalSizeClass == .regular && presentingViewController?.traitCollection.horizontalSizeClass == .regular {
            definition.font = UIFont.systemFont(ofSize: 40)
        }

        if let topic = topic {
            definition.text = topic.text
        }

        updatePreferredContentSize()
    }

    private func updatePreferredContentSize() {
        let font = definition.font ?? UIFont.systemFont(ofSize: 12)
        let maxWidth = max(Layout.minWidth, maxContentSize.width)
        let minHeight = Layout.minHeight(for: font)
        let maxHeight = max(minHeight, maxContentSize.height)

        let targetWidth = min(Layout.idealWidthFraction * maxContentSize.width,
                              Layout.readableMaxWidth)
        let fit = definition.sizeThatFits(CGSize(width: targetWidth,
                                                 height: .greatestFiniteMagnitude))

        preferredContentSize = CGSize(
            width: min(max(fit.width, Layout.minWidth), maxWidth),
            height: min(max(fit.height, minHeight), maxHeight)
        )
    }
}
