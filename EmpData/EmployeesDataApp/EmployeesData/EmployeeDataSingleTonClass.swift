//
//  EmployeeDataSingleTonClass.swift
//  EmployeesData
//
//  Created by Zencolor on 10/01/24.
//

import Foundation

class GlobalData{ 
    let EMPLOYEE_DETAILS_DB_KEY :String = "EMPLOYEE_DETAILS_DB_KEY"
    static let shared = GlobalData()
    var employeeList: [EmployeeDataModal] = []
    private init(){
    }
    
    func jsonDecoder<T: Decodable>(type: T.Type, key: String) -> T{
        if let savedTodolist  = UserDefaults.standard.value(forKey: key) as? String, let data = savedTodolist.data(using: .utf8)
        {
        do{
            let todoItems = try JSONDecoder().decode(type.self, from: data)
            return todoItems
        }catch{
            print(error)
        }
        
        }
        return [] as! T
    }

    
    func jsonEncoder(object: Any, key: String){
        
        if let encodableObject = object as? Encodable,  let JSONData = try? JSONEncoder().encode(encodableObject) {
            // convert JSON data to JSON string
            let JSONString: String? = String(data: JSONData, encoding: .utf8)!
            UserDefaults.standard.set(JSONString, forKey: key)
            print(JSONString!)
        }
    }
    
    func saveEmployeeDataIntoDatabase(){
        jsonEncoder(object: employeeList, key: EMPLOYEE_DETAILS_DB_KEY)
    }
    
    func loadEmployeeListFromDatabase() -> Array<EmployeeDataModal>{
       return jsonDecoder(type: Array<EmployeeDataModal>.self, key: EMPLOYEE_DETAILS_DB_KEY)
    }
}
