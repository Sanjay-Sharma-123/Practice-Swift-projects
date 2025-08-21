//
//  DatabaseManager.swift
//  PhoneApp
//
//  Created by Zencolor on 07/03/24.
//

import UIKit
import CoreData

class DatabaseManager{
    
    private var context: NSManagedObjectContext{
        //For go to app delegate
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }
    
    func addContact(_ contact: ContactDataModel){
        var id: UUID?
        let contactEntity = ContactEntity(context: context)
        contactEntity.id = contact.id
        id = contact.id
        contactEntity.firstName = contact.firstName
        contactEntity.lastName = contact.lastName
        contactEntity.phoneNumber = contact.phoneNumber
        contactEntity.isFavorite = contact.isFavorite
        contactEntity.imageName = contact.imageName
        
        if contact.isFavorite == true{
            let favoriteContact = FavoriteContacts(context: context)
            favoriteContact.id = id
            favoriteContact.firstName = contact.firstName
            favoriteContact.lastName = contact.lastName
            favoriteContact.phoneNumber = contact.phoneNumber
            favoriteContact.isFavorite = contact.isFavorite
            favoriteContact.imageName = contact.imageName
        }
        
        saveContext()
        
    }
    
    func saveContext(){
        do{
            try context.save() 
        }catch{
            print("User saving error", error)
        }
    }
    
    func fetchContacts() -> [ContactEntity]{
        var contacts: [ContactEntity] = []
        
        do{
            contacts = try context.fetch(ContactEntity.fetchRequest())
        }catch{
            print("Fetch contacts error", error)
        }
        return contacts
    }
    
    
    func fetchFavoriteContacts()  -> [FavoriteContacts]{
        var favoriteContacts: [FavoriteContacts] = []
        do{
            favoriteContacts = try context.fetch(FavoriteContacts.fetchRequest())
        }catch{
            print("Fetch contacts error", error)
        }
        return favoriteContacts
    }
    
    func deleteContact(contacts: [ContactEntity]){
        for contact in contacts {
            context.delete(contact)
        }
        saveContext()
    }
    
    func deleteFavoriteContact(favoriteContact: [FavoriteContacts]) -> [FavoriteContacts]{
        let existingFavoriteContacts = fetchFavoriteContacts()
        for favoriteContact in existingFavoriteContacts{
            context.delete(favoriteContact)
        }
        
        var newFavoriteContacts: [FavoriteContacts] = []
        for addFavoriteContacts in favoriteContact{
            let favoriteContacts = FavoriteContacts(context: context)
            favoriteContacts.id = addFavoriteContacts.id
            favoriteContacts.firstName = addFavoriteContacts.firstName
            favoriteContacts.lastName = addFavoriteContacts.lastName
            favoriteContacts.phoneNumber = addFavoriteContacts.phoneNumber
            favoriteContacts.imageName = addFavoriteContacts.imageName
            newFavoriteContacts.append(favoriteContacts)
        }
        saveContext()
        return newFavoriteContacts
    }
    
}
