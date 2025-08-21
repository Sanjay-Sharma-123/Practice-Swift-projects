//
//  EncryptAndDecrypt.swift
//  Clone-Calculator
//
//  Created by Zencolor on 05/06/24.
//

import Foundation
import CryptoKit

func encrypt(directoryPath: String, key: SymmetricKey) -> String? {
    let data = Data(directoryPath.utf8)
    do {
        let sealedBox = try AES.GCM.seal(data, using: key)
        return sealedBox.combined?.base64EncodedString()
    } catch {
        print("Encryption error: \(error)")
        return nil
    }
}

func decrypt(encryptedDirectoryPath: String, key: SymmetricKey) -> String? {
    guard let data = Data(base64Encoded: encryptedDirectoryPath) else {
        return nil
    }
    
    do {
        let sealedBox = try AES.GCM.SealedBox(combined: data)
        let decryptedData = try AES.GCM.open(sealedBox, using: key)
        return String(data: decryptedData, encoding: .utf8)
    } catch {
        print("Decryption error: \(error)")
        return nil
    }
}

let key = SymmetricKey(size: .bits256)
let directoryPath = "/Users/username/Documents/MyFolder"

if let encryptedPath = encrypt(directoryPath: directoryPath, key: key) {
    print("Encrypted Path: \(encryptedPath)")
    
    if let decryptedPath = decrypt(encryptedDirectoryPath: encryptedPath, key: key) {
        print("Decrypted Path: \(decryptedPath)")
    }
}

