//
//  EmployeeDataModal.swift
//  EmployeesData
//
//  Created by Zencolor on 11/01/24.
//

import Foundation
struct EmployeeDataModal: Codable {
    var id: UUID
    var fName: String
    var lName: String
    var age: Int
    var address: String
    
    init(id: UUID = UUID(), fName: String, lName: String, age: Int, address: String) {
        self.id = id
        self.fName = fName
        self.lName = lName
        self.age = age
        self.address = address
    }
}
