//
//  NSManagedObjectContext+LibraryDatabase.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/29.
//

import Foundation
import CoreData


extension NSManagedObjectContext {
    
    var libraryDatabase: OELibraryDatabase? {
        // 这里注意一下: 不需要判断key对应的value是否存在，直接判断 as? 是否存在即可
        // 因为如果value为nil，as?也会返回nil
        return userInfo[OELibraryDatabase.libraryDatabaseUserInfoKey] as? OELibraryDatabase
    }
    
    func allObjects<T: NSManagedObject>(ofType entity: T.Type,
                                        matching predicate: NSPredicate? = nil,
                                        sortedBy sortDescriptors: [NSSortDescriptor]? = nil) -> [T] {
        let request = entity.fetchRequest()
        request.predicate = predicate
        request.sortDescriptors = sortDescriptors
        
        let result: [T]
        do {
            result = try fetch(request) as! [T]
        } catch {
            result = []
        }
        return result
    }
}
