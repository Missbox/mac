//
//  SidebarItem.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/30.
//

import Cocoa

// 这里增加 @objc关键字的原因: 解决 Non-@objc 属性在扩展中无法被重写的问题
// 只有标记为 @objc 的成员才能被动态派发，从而支持重写
@objc
protocol SidebarItem {
    var sidebarIcon: NSImage? { get }
    var sidebarName: String { get }
    var sidebarID: String? { get }
    var isEditableInSidebar: Bool { get }
    var hasSubCollections: Bool { get }
}
