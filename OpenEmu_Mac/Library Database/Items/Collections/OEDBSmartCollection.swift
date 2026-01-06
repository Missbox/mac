//
//  OEDBSmartCollection.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/30.
//

import Cocoa

@objc
class OEDBSmartCollection: OEDBCollection {
    override class var entityName: String { "SmartCollection" }
    
    private var isRecentlyAddedCollection: Bool {
        return name == "最近添加"
    }
    
    override var sidebarIcon: NSImage? { NSImage(named: "collection_smart") }
    override var sidebarName: String {
        isRecentlyAddedCollection ? "最近添加" : name
    }
    override var isEditableInSidebar: Bool { false }
}
