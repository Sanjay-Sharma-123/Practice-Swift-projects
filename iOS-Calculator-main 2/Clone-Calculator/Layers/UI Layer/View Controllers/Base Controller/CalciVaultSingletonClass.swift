//
//  CalciVaultSingletonClass.swift
//  Clone-Calculator
//
//  Created by Zencolor on 12/04/24.
//

import Foundation
import CryptoKit


class CalciVaultGlobalFunctions{
    //MARK: - Variable Declarations
    static let shared = CalciVaultGlobalFunctions()
    private var expiryDate: TimeInterval? = dateFromString(string: "04/09/2024")?.timeIntervalSince1970
    let userDefaultKey = "SETTING_CHECKMARK"
    var folderCount = 0
    var actionButtonData = ActionButtonData(
        settingButtons: [
            .select,
            .folder,
            .files,
            .password,
            .premium
        ],
        sortedButtons: [
            ActionButtons(buttonName: .name, isCheckMarked: false),
            ActionButtons(buttonName: .kind, isCheckMarked: true),
            ActionButtons(buttonName: .size, isCheckMarked: false)
        ]
    )

    
//    var actionButtonData: [ActionButtons] = [
//        ActionButtons(buttonName: ActionButtonNames.select, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.folder, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.files, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.password, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.premium, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.name, isCheckMarked: false),
//        ActionButtons(buttonName: ActionButtonNames.kind, isCheckMarked: true),
//        ActionButtons(buttonName: ActionButtonNames.size, isCheckMarked: false)
//    ]
    
    
    private init(){
    }
    
    
    //MARK: - Save Passwords in KeyChain
    
    //Save password in the keychain
    func savePassword(userName: String, password: String){
        // Set username and password
        let username = userName
        let password = password.data(using: .utf8)!
        // Set attributes
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: username,
            kSecValueData as String: password,
        ]
        // Add user
        if SecItemAdd(attributes as CFDictionary, nil) == noErr {
            print("User saved successfully in the keychain")
        } else {
            print("Something went wrong trying to save the user in the keychain")
        }
    }
    
    
    //Retrieving the password
    func getPassword(userName: String) -> String{
        // Set username of the user you want to find
        let username = userName
        // Set query
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: username,
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnAttributes as String: true,
            kSecReturnData as String: true,
        ]
        var item: CFTypeRef?
        var Userpassword: String = ""
        // Check if user exists in the keychain
        if SecItemCopyMatching(query as CFDictionary, &item) == noErr {
            // Extract result
            if let existingItem = item as? [String: Any],
               let username = existingItem[kSecAttrAccount as String] as? String,
               let passwordData = existingItem[kSecValueData as String] as? Data,
               let password = String(data: passwordData, encoding: .utf8)
            {
            Userpassword = password
            }
        } else {
            print("Something went wrong trying to find the user in the keychain")
        }
        return  Userpassword
    }
    
    //Update the password
    func updatePassword(userName: String, password: String){
        // Set username and new password
        let username = userName
        let newPassword = password.data(using: .utf8)!
        // Set query
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: username,
        ]
        // Set attributes for the new password
        let attributes: [String: Any] = [kSecValueData as String: newPassword]
        // Find user and update
        if SecItemUpdate(query as CFDictionary, attributes as CFDictionary) == noErr {
            print("Password has changed")
        } else {
            print("Something went wrong trying to update the password")
        }
        
    }
    
    //Delete the password
    func deletePassword(username: String){
        // Set username
        let username = username
        // Set query
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: username,
        ]
        // Find user and delete
        if SecItemDelete(query as CFDictionary) == noErr {
            print("User password removed successfully from the keychain")
        } else {
            print("Something went wrong trying to remove the user from the keychain")
        }
    }
    
    
    //MARK: - Save SymmetricKey in KeyChain
    //Save symmetricKey in the keyChain
    func saveSymmetricKeyToKeychain(key: Data, forKey keyIdentifier: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyIdentifier,
            kSecValueData as String: key
        ]
        
        // Delete any existing item
        SecItemDelete(query as CFDictionary)
        
        // Add the new key
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    //Retrieve symmetricKey from the key chain
    func getSymmetricKeyFromKeychain(forKey keyIdentifier: String) -> SymmetricKey? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: keyIdentifier,
            kSecReturnData as String: kCFBooleanTrue!,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess else {
            return nil
        }
        // Convert the data back to SymmetricKey
        let retrievedKey = SymmetricKey(data: ((item as? Data)!))
        return retrievedKey
    }
    
    
    
    //MARK: - Save Data In UserDefaults
    func saveDataUserDefaults(key: String) throws {
        let userDefaults = UserDefaults.standard
        let encoder = JSONEncoder()
        do {
            let encodedData = try encoder.encode(actionButtonData)
            userDefaults.set(encodedData, forKey: key)
        } catch {
            throw error
        }
    }
    
    func removeDataFromUserDefaults(key: String){
        UserDefaults.standard.removeObject(forKey: key)
        do{
            try saveDataUserDefaults(key: key)
        }
        catch{
            print(error)
        }
    }
    
    
    
    //MARK: - Send OTP and Verify OTP Methods
    func sendOTP(to phoneNumber: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: "http://localhost:3000/send-otp") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["phoneNumber": phoneNumber]
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch {
            completion(.failure(error))
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0, userInfo: nil)))
                return
            }
            
            do {
                // Try to parse the JSON response
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let otp = json["otp"] as? String {
                    completion(.success(otp))
                } else {
                    completion(.failure(NSError(domain: "Invalid response format", code: 0, userInfo: ["response": data])))
                }
            } catch {
                completion(.failure(error))
            }
        }
        
        task.resume()
    }
    
    
    func sendOTPToMobileNumber(phoneNumber: String, completion: @escaping (Bool) -> Void) {
        sendOTP(to: phoneNumber) { result in
            switch result {
            case .success(let otp):
                print("Received OTP: \(otp)")
                completion(true) // Call completion handler with success
            case .failure(let error):
                print("Failed to send OTP: \(error.localizedDescription)")
                // Print the full error details if needed
                if let nsError = error as NSError? {
                    print("Error details: \(nsError.userInfo)")
                }
                completion(false) // Call completion handler with failure
            }
        }
    }

    
    func verifyOTP(for phoneNumber: String, enteredOTP: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: "http://localhost:3000/verify-otp") else {
            completion(.failure(NSError(domain: "Invalid URL", code: 0, userInfo: nil)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "phoneNumber": phoneNumber,
            "otp": enteredOTP
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body, options: [])
        } catch {
            completion(.failure(error))
            return
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "No data", code: 0, userInfo: nil)))
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let success = json["success"] as? Bool, success == true {
                    completion(.success("OTP verification successful"))
                } else {
                    completion(.failure(NSError(domain: "OTP verification failed", code: 0, userInfo: nil)))
                }
            } catch {
                completion(.failure(error))
            }
        }
        
        task.resume()
    }
    
    
    func verifyTheOTP(for phoneNumber: String, enteredOTP: String, completion: @escaping (Bool) -> Void) {
        // Assuming `verifyOTP` is the function that performs the network request
        verifyOTP(for: phoneNumber, enteredOTP: enteredOTP) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let message):
                    print(message)
                    completion(true) // Call completion handler with success
                case .failure(let error):
                    print("Verification failed: \(error.localizedDescription)")
                    // Print the full error details if needed
                    if let nsError = error as NSError? {
                        print("Error details: \(nsError.userInfo)")
                    }
                    completion(false) // Call completion handler with failure
                }
            }
        }
    }

   
    //MARK: - Count Total Folders
    func countTotalFolders(in directory: URL) -> Int {
        let fileManager = FileManager.default
        
        // Use a file enumerator to recursively traverse the directory
        if let enumerator = fileManager.enumerator(at: directory, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) {
            for case let fileURL as URL in enumerator {
                do {
                    // Check if the item is a directory
                    let resourceValues = try fileURL.resourceValues(forKeys: [.isDirectoryKey])
                    if resourceValues.isDirectory == true {
                        folderCount += 1
                    }
                } catch {
                    print("Error accessing \(fileURL): \(error.localizedDescription)")
                }
            }
        }
        
        return folderCount
    }
    
    
    //Check isSubcribed true or false
    func isSubscribed() -> Bool {
        guard let expiryDate = expiryDate,  expiryDate > Date().timeIntervalSince1970 else {
            return false
        }
        return true
    }
    
    static func dateFromString(string: String) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        let date = dateFormatter.date(from: string) ?? nil
        return date
    }
}
