//
//  AppDelegate.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/26.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    
    
    lazy var mainWindowController = MainWindowController()
    
    
    override init() {
        super.init()
        
        // Get the game library path. ==> ~/Library/Containers/Open_mac/Game Library
        let libraryDirectory = URL.oeApplicationSupportDirectory.appendingPathComponent("Game Library", isDirectory: true)
        /**
         作用: 将包含用户目录的绝对路径（如 /Users/username/Documents）转换为缩写形式（如 ~/Documents），便于显示或存储。
         
         示例:
         let fullPath = "/Users/Alice/Library/Application Support/OpenEmu"
         let abbreviatedPath = fullPath.abbreviatingWithTildeInPath
         print(abbreviatedPath) // 输出: "~/Library/Application Support/OpenEmu"

         // 反向操作：展开缩写路径
         let expandedPath = abbreviatedPath.expandingTildeInPath
         print(expandedPath) // 输出: "/Users/Alice/Library/Application Support/OpenEmu"
         */
        let path = (libraryDirectory.path as NSString).abbreviatingWithTildeInPath
        
        // todo
        
        // Register defaults
        UserDefaults.standard.register(defaults: [
            OELibraryDatabase.defaultDatabasePathKey: path,
            OELibraryDatabase.databasePathKey: path
        ])
        
        
//        do {
//            let plguin = try OEPlugin(bundleAtURL: Bundle.main.bundleURL, name: nil)
//        } catch {
////            print(error.localizedDescription)
//            print(error.localizedDescription)
//        }
        
        
    }

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        
        NSApp.appearance = NSAppearance(named: .darkAqua)
        
        mainWindowController.showWindow(self)
        
        // 加载数据库
//        DispatchQueue.main.async {
//            self.loadDatabase()
//        }
    }
    
    // MARK: Library Database
    func loadDatabase() {
        
        let defaults = UserDefaults.standard
        // 从缓存中获取默认路径
        let defaultDatabasePath = (defaults.string(forKey: OELibraryDatabase.defaultDatabasePathKey)! as NSString).expandingTildeInPath
        let databasePath: String
        if let databasePathDefault = defaults.string(forKey: OELibraryDatabase.databasePathKey) {
            databasePath = (databasePathDefault as NSString).expandingTildeInPath
        } else {
            databasePath = defaultDatabasePath
        }
        
        // 本地不存在对应的文件夹
        let create = !FileManager.default.fileExists(atPath: databasePath) && databasePath == defaultDatabasePath
        
        let databaseURL = URL(fileURLWithPath: databasePath)
        
        loadDatabaseAsynchronously(form: databaseURL, createIfNecessary: create)
    }
    
    private func loadDatabaseAsynchronously(form url: URL, createIfNecessary: Bool) {
        
        if createIfNecessary {
            // 如果不需要捕获错误
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: nil)
//            do {
//                try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: nil)
//            } catch {
//                print(error)
//            }
        }
        
        do {
           try OELibraryDatabase.load(from: url)
        } catch {
            
        }
    }

}

