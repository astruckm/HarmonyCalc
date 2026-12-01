//
//  Gradients.swift
//  HarmonyCalc
//
//  Created by ASM on 5/5/18.
//  Copyright © 2018 ASM. All rights reserved.
//

import UIKit

extension UIView {
    func addGradientBackground(colorOne: UIColor, colorTwo: UIColor) {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = bounds
        gradientLayer.colors = [colorOne.cgColor, colorTwo.cgColor]
        gradientLayer.locations = nil
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        
        layer.insertSublayer(gradientLayer, at: 0)
    }
}

struct Colors {
    static let blueBlue = UIColor(red: 64/255, green: 124/255, blue: 200/255, alpha: 1.0)
    static let heavy = UIColor(red: 207/255, green: 217/255, blue: 223/255, alpha: 0.5)
    static let rain = UIColor(red: 226/255, green: 235/255, blue: 240/255, alpha: 0.5)
}

extension KeyHighlightColor {
    var color: UIColor {
        switch self {
        case .blue: return Colors.blueBlue
        case .green: return UIColor(red: 52/255, green: 150/255, blue: 90/255, alpha: 1.0)
        case .orange: return UIColor(red: 230/255, green: 126/255, blue: 34/255, alpha: 1.0)
        case .purple: return UIColor(red: 131/255, green: 82/255, blue: 190/255, alpha: 1.0)
        case .red: return UIColor(red: 205/255, green: 55/255, blue: 60/255, alpha: 1.0)
        }
    }
}
