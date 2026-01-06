//
//  OEDBCollection.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/29.
//

import Cocoa

@objc
class OEDBCollection: OEDBItem {

    // MARK: - CoreDateProperties
    
    @NSManaged var name: String  // 父类的属性 AbstractCollection
    @NSManaged var games: Set<OEDBGame> // 自己的属性
    
    // 建立模型映射关系
    @objc
    var mutableGames: NSMutableSet {
        mutableSetValue(forKeyPath: #keyPath(games))
    }
    
    override class var entityName: String { "Collection" }
}

// MARK: - SidebarItem 配置
extension OEDBCollection: SidebarItem {
    var sidebarIcon: NSImage? { NSImage(named: "collection_simple") }
    var sidebarName: String { name }
    var sidebarID: String? { nil }
    var isEditableInSidebar: Bool { true }
    var hasSubCollections: Bool { false }
}
