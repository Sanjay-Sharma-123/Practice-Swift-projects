//
//  EmployeeDataSingleTonClass.swift
//  EmployeesData
//
//  Created by Zencolor on 10/01/24.
//

import Foundation

class GlobalData{ 
    let EMPLOYEE_DETAILS_DB_KEY :String = "EMPLOYEE_DETAILS_DB_KEY"
    let EMPLOYEE_PLIST = "EmpDataList.plist"
    static let shared = GlobalData()
    var employeeList: [EmployeeDataModal] = []
    private init(){
    }
    
    func jsonDecoder<T: Decodable>(type: T.Type) -> T{
        guard let plistPath = getPlist(),
              let plistURL = URL(filePath: plistPath) as? URL,
              let plistData = try? Data(contentsOf: plistURL) else {
            fatalError("Unable to locate or read Plist file.")
        }
        
        do {
            let empPlistdata = try PropertyListDecoder().decode(type, from: plistData)
            print(empPlistdata)
            return empPlistdata
        } catch {
            print("Error decoding Plist file: \(error)")
            return [] as! T
        }
        
       
    }
     


    
    func jsonEncoder(object: Any){
        
        if let encodableObject = object as? Encodable,  let JSONData = try? JSONEncoder().encode(encodableObject) {
            // convert JSON data to JSON string
//            let JSONString: String? = String(data: JSONData, encoding: .utf8)!
//            UserDefaults.standard.set(JSONString, forKey: key)
            if let plistPath = getPlist(),
               let plistURL = URL(filePath: plistPath) as? URL,
               let plistObject = object.self as? Encodable  {
                    do {
                        let encodedData = try PropertyListEncoder().encode(plistObject)
                        try encodedData.write(to: plistURL)
                        print("Plist file written successfully.")
                    } catch {
                        print("Error writing Plist: \(error)")
                    }
            }
            
            
//            print(JSONString!)
        }
    }
    
    func saveEmployeeDataIntoDatabase(){
        jsonEncoder(object: employeeList)
    }
    
    func loadEmployeeListFromDatabase() -> Array<EmployeeDataModal>{
       return jsonDecoder(type: Array<EmployeeDataModal>.self)
    }
    
    func getPlist()-> String?{
        // Navigate to document directory
        
        
        let path =  NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0] as String
        let filePath = path.stringByAppendingPathComponent(path: EMPLOYEE_PLIST)
        
        // For Plist Path
        print(filePath)
        if FileManager.default.fileExists(atPath: filePath){
            if let bundle  = Bundle.main.path(forResource: "EmpDataList", ofType: "plist"){
               try? FileManager.default.copyItem(atPath: bundle, toPath: filePath)
            }
            
        }
        else{
            FileManager.default.createFile(atPath: filePath, contents: nil, attributes: nil)
        }
        return filePath
    }
}

extension String {
    func stringByAppendingPathComponent(path: String) -> String {
        let nsSt = self as NSString
        return nsSt.appendingPathComponent(path)
    }
}
