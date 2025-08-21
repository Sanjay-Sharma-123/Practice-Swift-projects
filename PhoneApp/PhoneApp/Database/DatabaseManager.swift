//
//  DatabaseManager.swift
//  PhoneApp
//
//  Created by Zencolor on 07/03/24.
//

import UIKit
import CoreData

class DatabaseManager{
    
    var context: NSManagedObjectContext{
        //For go to app delegate
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    func addContact(_ contact: ContactDataModel){
//         Create a user in database(ContactEntity class)
        let contactEntity = ContactEntity(context: context)
        contactEntity.firstName = contact.firstName
        contactEntity.lastName = contact.lastName
        contactEntity.phoneNumber = contact.phoneNumber
        contactEntity.isFavorite = contact.isFavorite
        contactEntity.imageName = contact.imageName
        
        saveContext()
        
    }
    
    
    // Save data in data base
    func saveContext(){
        do{
            try context.save() 
        }catch{
            print("User saving error", error)
        }
    }
    
    // Fetch contacts from database
    func fetchContacts() -> [ContactEntity]{
        var contacts: [ContactEntity] = []
        
        do{
            contacts = try context.fetch(ContactEntity.fetchRequest())
        }catch{
            print("Fetch contacts error", error)
        }
        return contacts
    }
    
    
    func sectionTitleAndTitleArray() -> [(key: String, value: Array<ContactEntity>)]{
        var contactDict: [String:[ContactEntity]] = [:]
        let contacts = fetchContacts() // Fetch all contacts
        
        // Group contacts by the first letter of their firstName
//        for contact in contacts {
//            guard let firstLetter = contact.firstName?.prefix(1).uppercased(),
//                  contactDict[firstLetter] != nil, ((contactDict[firstLetter]?.append(contact)) != nil)
//            else {
//                continue
//            }
//            contactDict[firstLetter] = [contact]
//        }
        for contact in contacts {
            guard let firstLetter = contact.firstName?.prefix(1).uppercased() else {
                continue
            }
            if contactDict[firstLetter] != nil {
                contactDict[firstLetter]?.append(contact)
            } else {
                contactDict[firstLetter] = [contact]
            }
        }
        let sortedGroupedContacts = ascendingOrder(contactDict: contactDict)
        return sortedGroupedContacts
    }
    
    func fetchFavoriteContacts()  -> [(key: String, value: Array<ContactEntity>)]{
        var favoriteContact: [ContactEntity] = []
        var contactDict: [String:[ContactEntity]] = [:]
        // Fetch all contacts
        let contacts = fetchContacts()
        
        for favorite in contacts{
            if(favorite.isFavorite == true){
                favoriteContact.append(favorite)
            }
        }
        for contact in favoriteContact {
            guard let firstLetter = contact.firstName?.prefix(1).uppercased() else {
                continue
            }
            if contactDict[firstLetter] != nil {
                contactDict[firstLetter]?.append(contact)
            } else {
                contactDict[firstLetter] = [contact]
            }
        }
        let sortedGroupedContacts = ascendingOrder(contactDict: contactDict)
        return sortedGroupedContacts
    }
    
    func deleteContact(contacts: [ContactEntity]){
        for contact in contacts {
            let imageURL = URL.documentsDirectory.appending(component: contact.imageName ?? "").appendingPathExtension("png")
            do{
                try FileManager.default.removeItem(at: imageURL)
            }catch{
                print("Remove image from data base", error)
            }
            context.delete(contact)
        }
        saveContext()
    }
    
    func deleteUpdateuser(contact: ContactEntity){
        let imageURL = URL.documentsDirectory.appending(component: contact.imageName ?? "").appendingPathExtension("png")
        do{
            try FileManager.default.removeItem(at: imageURL)
        }catch{
            print("Remove image from data base", error)
        }
        context.delete(contact)
        saveContext()
    }
    
    func searchContacts(text: String) -> [(key: String, value: Array<ContactEntity>)]{
        var searchedContacts: [ContactEntity]? = nil
        let fetchRequest: NSFetchRequest<ContactEntity> = ContactEntity.fetchRequest()
        
        // Create a predicate to filter only the contacts that match the provided text
        let predicate = NSPredicate(format: "firstName BEGINSWITH[cd] %@ OR lastName BEGINSWITH[cd] %@", text, text)
        fetchRequest.predicate = predicate
        
        do {
            searchedContacts = try context.fetch(fetchRequest)
        } catch {
            print("Error searching contacts:", error)
        }
//        return searchedContacts ?? []
        var contactDict: [String:[ContactEntity]] = [:]
//        let searchedContacts = fetchContacts() // Fetch all contacts
        
        // Group contacts by the first letter of their firstName
        for contact in searchedContacts! {
            guard let firstLetter = contact.firstName?.prefix(1).uppercased() else {
                continue
            }
            if contactDict[firstLetter] != nil {
                contactDict[firstLetter]?.append(contact)
            } else {
                contactDict[firstLetter] = [contact]
            }
        }
        let contactDictionary = ascendingOrder(contactDict: contactDict)
        return contactDictionary
    }
    
    
    func addFavoriteContacts(favoriteContacts: [ContactEntity]){
        let fetchRequest: NSFetchRequest<ContactEntity> = ContactEntity.fetchRequest()
        
        // Create a predicate to filter only the contacts that are in the favoriteContacts array
        let predicate = NSPredicate(format: "imageName IN %@", favoriteContacts.map { $0.imageName })
        fetchRequest.predicate = predicate
        
        do {
            let contacts = try context.fetch(fetchRequest)
            
            for contact in contacts {
                // Assuming that contact is in favoriteContacts, change isFavorite to false
                contact.isFavorite = true
            }
            
            saveContext()
        } catch {
            print("Error removing favorite contacts:", error)
        }
    }
    
    func removeFavoriteContacts(favoriteContacts: [ContactEntity]){
        let fetchRequest: NSFetchRequest<ContactEntity> = ContactEntity.fetchRequest()
        
        // Create a predicate to filter only the contacts that are in the favoriteContacts array
        let predicate = NSPredicate(format: "imageName IN %@", favoriteContacts.map { $0.imageName })
        fetchRequest.predicate = predicate
        
        do {
            let contacts = try context.fetch(fetchRequest)
            
            for contact in contacts {
                // Assuming that contact is in favoriteContacts, change isFavorite to false
                contact.isFavorite = false
            }
            
            saveContext()
        } catch {
            print("Error removing favorite contacts:", error)
        }
    }
    
    func updateContact(contact: ContactDataModel, contactEntity: ContactEntity){
        contactEntity.firstName = contact.firstName
        contactEntity.lastName = contact.lastName
        contactEntity.phoneNumber = contact.phoneNumber
        contactEntity.isFavorite = contact.isFavorite
        contactEntity.imageName = contact.imageName
        saveContext()
    }
    
    func ascendingOrder(contactDict: [String:[ContactEntity]]) -> [(key: String, value: Array<ContactEntity>)]{
        //Array<(key: String, value: Array<ContactEntity>)>
        let sortedContactDict = contactDict.sorted { $0.key < $1.key }
        return sortedContactDict
    }
    
    
}
