//
//  PasswordInterfaceItems.swift
//  Clone-Calculator
//
//  Created by Zencolor on 02/05/24.
//

import Foundation

struct PasswordUpdateModel {
    var passwordLabel: String
    var textFieldPlacehoder: String
    var warningLabel: String
    
    init(passwordLabel: String, textFieldPlacehoder: String, warningLabel: String) {
        self.passwordLabel = passwordLabel
        self.textFieldPlacehoder = textFieldPlacehoder
        self.warningLabel = warningLabel
    }
}
