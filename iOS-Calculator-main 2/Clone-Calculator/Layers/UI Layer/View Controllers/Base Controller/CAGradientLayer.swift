//
//  CAGradientLayer.swift
//  Clone-Calculator
//
//  Created by Zencolor on 16/07/24.
//

import UIKit

extension CAGradientLayer {
    static func gradientLayer(frame: CGRect) -> Self {
        let layer = Self()
        layer.colors = colors()
        layer.frame = frame
        return layer
    }
     
    private static func colors() -> [CGColor] {
        let beginColor: UIColor = .todayGradientFutureBegin
        let endColor: UIColor = .todayGradientFutureEnd

        return [beginColor.cgColor, endColor.cgColor]
    }
    
    
    static func segmentGradientLayer(frame: CGRect) -> Self {
        let layer = Self()
        layer.colors = segmentGradientColors()
        layer.frame = frame
        return layer
    }
    
    private static func segmentGradientColors() -> [CGColor] {
        let beginColor: UIColor = .segmentRedColor
        let endColor: UIColor = .segmentYellowColor
        
        return [beginColor.cgColor, endColor.cgColor]
    }
}
 
