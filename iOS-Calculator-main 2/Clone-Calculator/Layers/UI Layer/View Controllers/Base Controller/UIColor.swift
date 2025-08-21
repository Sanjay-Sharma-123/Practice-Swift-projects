//
//  UIColor.swift
//  Clone-Calculator
//
//  Created by Zencolor on 16/07/24.
//

import UIKit

extension UIColor{
    
    static var todayGradientFutureBegin: UIColor {
        UIColor(named: "TodayProgressLowerBackground") ?? .systemFill
    }
    
    static var todayGradientFutureEnd: UIColor {
        UIColor(named: "TodayProgressUpperBackground") ?? .quaternarySystemFill
    }
    
    static var titleColor: UIColor {
        UIColor(named: "Title_GreenColor") ?? .systemFill
    }
    
    
    static var buttonBackGroundColor: UIColor {
        UIColor(named: "Button_BackgroungColor") ?? .systemFill
    }

    static var buttonTintColor: UIColor {
        UIColor(named: "ButtonTitleColor") ?? .systemFill
    }
    
    
    static var segmentRedColor: UIColor {
        UIColor(named: "Red") ?? .systemFill
    }
    
    
    static var segmentYellowColor: UIColor {
        UIColor(named: "Yellow") ?? .systemFill
    }
}

