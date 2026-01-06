//
//  OEDBSystem.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/31.
//

import Cocoa

final class OEDBSystem: OEDBItem {
    
    // MARK: - CoreDataProperties
    
    @NSManaged private var enabled: NSNumber?
    @NSManaged var lastLocalizedName: String
    @NSManaged var shortname: String
    @NSManaged var systemIdentifier: String
//    @NSManaged var games: 
}
