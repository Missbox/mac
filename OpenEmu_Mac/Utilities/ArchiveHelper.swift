//
//  ArchiveHelper.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/5.
//

import Foundation

// 这里为什么要使用 enum ?

enum ArchiveHelper {
    
    @discardableResult
    static func decompressFileInArchive(at url: URL, toDirectory directory: URL) -> String? {
        let archive = XADArchive.oe_archiveForFile(at: url)
        
        let fileName = archive?.name(ofEntry: 0)
        archive?.extract(to: directory.path)
        
        return fileName
    }
}
