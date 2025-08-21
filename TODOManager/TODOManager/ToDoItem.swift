//
//  ToDoItem.swift
//  TODOManager
//
//  Created by Zencolor on 25/12/23.
//

import Foundation

struct ToDoItem: Codable{
    let name:String
    let date:Date
    init(name:String, date:Date = Date()){
        self.name = name
        self.date = date
    }
}


