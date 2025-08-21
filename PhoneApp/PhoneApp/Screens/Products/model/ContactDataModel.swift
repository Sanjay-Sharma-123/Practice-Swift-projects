//
//  ContactDataModel.swift
//  PhoneApp
//
//  Created by Zencolor on 07/03/24.
//

import Foundation

struct ContactDataModel{
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let isFavorite: Bool
    var imageName: String
    
    init(firstName: String, lastName: String, phoneNumber: String, isFavorite: Bool, imageName: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.phoneNumber = phoneNumber
        self.isFavorite = isFavorite
        self.imageName = imageName
    }
}
