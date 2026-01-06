//
//  URL+OEAdditions.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/29.
//

import Cocoa

extension URL {
    
    /// 拓展一个静态方法
    /// 获取应用的 Application Support 目录，并在下面创建 "OpenEmu" 子目录
    static var oeApplicationSupportDirectory: URL {
#if swift(>=5.7)
        if #available(macOS 13.0, *) {
            return URL.applicationSupportDirectory.appending(path: "OpenEmu", directoryHint: .isDirectory)
        } else {
            return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!.appendingPathComponent("OpenEmu", isDirectory: true)
        }
#else
        return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!.appendingPathComponent("OpenEmu", isDirectory: true)
#endif
    }
}
