//
//  OEDBItem.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/29.
//

import Cocoa

@objc
class OEDBItem: NSManagedObject {

    // 留意一下这里的强制解包
    var libraryDatabase: OELibraryDatabase! {
        return managedObjectContext?.libraryDatabase
    }
    
    class func createObject(in context: NSManagedObjectContext) -> Self {
        return NSEntityDescription.insertNewObject(forEntityName: entityName, into: context) as! Self
    }
    
    // 子类去实现
    class var entityName: String {
        preconditionFailure("entityName must be overriden")
    }
    
    var entityName: String {
        return Self.entityName
    }
    
    @discardableResult
    func save() -> Bool {
        var result = false
        
        let context = managedObjectContext
        context?.performAndWait {
            do {
                try context?.save()
                result = true
            } catch {
                print(error.localizedDescription)
            }
        }
        return result
    }
    
    func delete() {
        let context = managedObjectContext
        context?.performAndWait {
            context?.delete(self)
        }
    }
    
    
}
