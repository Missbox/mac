//
//  OEDBGame.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/30.
//

import Cocoa

class OEDBGame: OEDBItem {
    
    @NSManaged var collections: Set<OEDBCollection>

    override class var entityName: String { "Game" }
}
