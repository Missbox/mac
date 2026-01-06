//
//  OEDBAllGamesCollection.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/31.
//

import Cocoa

// 不需要持久化
final class OEDBAllGamesCollection: SidebarItem {
    
    static let shared = OEDBAllGamesCollection()
    
    private init() {}
    
    // MARK: - SidebarItem
    
    let sidebarIcon: NSImage? = NSImage(named: "collection_smart")
    let sidebarName: String = "所有游戏"
    let sidebarID: String? = "OEDBAllGamesCollection"
    
    let isEditableInSidebar: Bool = false
    let hasSubCollections: Bool = false
    
}
