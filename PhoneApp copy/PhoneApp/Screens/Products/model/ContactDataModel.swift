//
//  ContactDataModel.swift
//  PhoneApp
//
//  Created by Zencolor on 07/03/24.
//

import Foundation

struct ContactDataModel{
    let id: UUID
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let isFavorite: Bool
    let imageName: String
    
    init(id: UUID = UUID(), firstName: String, lastName: String, phoneNumber: String, isFavorite: Bool, imageName: String) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.phoneNumber = phoneNumber
        self.isFavorite = isFavorite
        self.imageName = imageName
    }
}
