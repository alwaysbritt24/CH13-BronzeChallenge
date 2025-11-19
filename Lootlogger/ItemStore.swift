//
//  ItemStore.swift
//  Lootlogger
//
//  Created by Brittany on 10/7/25.
//

import UIKit

class ItemStore {

    var allItems = [Item]()
    let itemArchiveURL: URL = {
        let documentsDirectories =
            FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentDirectory = documentsDirectories.first!
        return documentDirectory.appendingPathComponent("items.plist")
    }()
    
    //Adding an item creation method
    @discardableResult func createItem() -> Item {
        let newItem = Item(random: true)

        allItems.append(newItem)

        return newItem
    }
    
    func removeItem(_ item: Item) {
        if let index = allItems.firstIndex(of: item) {
            allItems.remove(at: index)
        }
    }
    
    func moveItem(from fromIndex: Int, to toIndex: Int) {
        if fromIndex == toIndex {
            return
        }

        // Get reference to object being moved so you can reinsert it
        let movedItem = allItems[fromIndex]

        // Remove item from array
        allItems.remove(at: fromIndex)

        // Insert item in array at new location
        allItems.insert(movedItem, at: toIndex)
    }
    
    @objc func saveChanges() throws {
        
        print("Saving items to: \(itemArchiveURL)")
        
        let encoder = PropertyListEncoder()
        do {
                
                let data = try encoder.encode(allItems)
                try data.write(to: itemArchiveURL, options: [.atomic])
                    print("Saved all of the items")
                    //return true
            } catch {
                print("Error encoding allItems: \(error)")
                throw error
                //return false
            }

        
    }
    
    init() {
        do {
                let data = try Data(contentsOf: itemArchiveURL)
                let unarchiver = PropertyListDecoder()
                let items = try unarchiver.decode([Item].self, from: data)
                allItems = items
            } catch {
                print("Error reading in saved items: \(error)")
            }
        
        let notificationCenter = NotificationCenter.default
        /*notificationCenter.addObserver(self,
                                       selector: #selector(saveChanges),
                                       name: UIScene.didEnterBackgroundNotification,
                                       object: nil)*/
        notificationCenter.addObserver(self,
            selector: #selector(saveChangesWrapper),
            name: UIScene.didEnterBackgroundNotification,
            object: nil)

        
    }
    @objc func saveChangesWrapper() {
        do {
            try saveChanges()
        } catch {
            print("Error saving items in background: \(error)")
        }
    }



}
