//
//  OELibraryDatabase.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/26.
//

import Cocoa

/**
 final: 不能被继承
 */
final class OELibraryDatabase: NSObject {
    
    enum Errors: LocalizedError {
        case folderNotFound
        
        var errorDescription: String? {
            switch self {
            case .folderNotFound:
                return "The OpenEmu Library could not be found."
            }
        }
    }
    
    static let databaseFileExtension = "storedata"
    static let databaseFileName = "Library.\(databaseFileExtension)"
    
    static let databasePathKey = "databasePath"
    static let defaultDatabasePathKey = "defaultDatabasePath"
    
    static let libraryDatabaseUserInfoKey = "OELibraryDatabase"
    
    private(set) static var `default`: OELibraryDatabase?
    
    private var databaseURL: URL
    
    // 很有意思的代码
    private var _writerContext: NSManagedObjectContext?
    var writerContext: NSManagedObjectContext {
        _writerContext!
    }
    
    private var _mainThreadContext: NSManagedObjectContext?
    var mainThreadContext: NSManagedObjectContext {
        _mainThreadContext!
    }
    
    // Exposed(暴露) for library migration
    var persistentStoreCoordinator: NSPersistentStoreCoordinator?
    
    private lazy var managedObjectModel: NSManagedObjectModel = {
        let modelURL = Bundle.main.url(forResource: "OEDatabase", withExtension: "momd")!
        let managedObjectModel = NSManagedObjectModel(contentsOf: modelURL)!
        return managedObjectModel
    }()
    
    // 自定义初始化方法
    init(url: URL) {
        self.databaseURL = url
        super.init()
        
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(applicationWillTerminate(_:)), name: NSApplication.willTerminateNotification, object: NSApp)
        
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc func applicationWillTerminate(_ notification: Notification) {
        
    }
    
    /**
        do {
            try OELibraryDatabase.load(from: URL(string: "xxxxx")!)
        } catch {
            print(error.localizedDescription)
        }
     */
    static func load(from url: URL) throws {
        
        // 不存在对应的文件夹
        var isDir = ObjCBool(false)
        if !FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) || !isDir.boolValue {
            // 抛出异常
            throw Errors.folderNotFound
        }
        
        let defaultDB = OELibraryDatabase(url: url)
        `default` = defaultDB
        
        do {
           try defaultDB.loadPersistantStore()
        } catch {
            `default` = nil
            throw error
        }
        
        defaultDB.loadManagedObjectContext()
        // 插入 "最近添加" 数据
        defaultDB.createInitialItemsIfNeeded()
        
        // huang-test
        let cs = defaultDB.collections
        for c in cs {
            print("name: \(c.sidebarName)")
        }
        
    }
    
    private func loadPersistantStore() throws {
        let mom = managedObjectModel
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: mom)
        persistentStoreCoordinator = coordinator
        
        let url = databaseURL.appendingPathComponent(Self.databaseFileName, isDirectory: false)
        
        let options = [
            NSMigratePersistentStoresAutomaticallyOption: false,
            NSInferMappingModelAutomaticallyOption: false
        ]
        
        do {
           try coordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: url, options: options)
        } catch {
            persistentStoreCoordinator = nil
            throw error
        }
    }
    
    private func loadManagedObjectContext() {
        // Setup a private managed object context   Concurrency(并发)
        let writerContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        writerContext.name = "OELibraryDatabase.writer"
        writerContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        writerContext.retainsRegisteredObjects = true
        writerContext.persistentStoreCoordinator = persistentStoreCoordinator
        writerContext.userInfo[Self.libraryDatabaseUserInfoKey] = self
        writerContext.userInfo["name"] = "main"
        writerContext.undoManager = nil
        _writerContext = writerContext
        
        // Setup a moc for use on main thread
        let mainThreadContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        mainThreadContext.parent = writerContext
        mainThreadContext.name = "OELibraryDatabase.mainThread"
        mainThreadContext.userInfo[Self.libraryDatabaseUserInfoKey] = self
        mainThreadContext.userInfo["name"] = "UI"
        mainThreadContext.undoManager = nil
        _mainThreadContext = mainThreadContext
        
        // remember last location as database path
        let path = (databaseURL.path as NSString).abbreviatingWithTildeInPath
        UserDefaults.standard.setValue(path, forKey: Self.databasePathKey)
    }
    
    private func createInitialItemsIfNeeded() {
        let context = mainThreadContext
        
        let smartCollections = context.allObjects(ofType: OEDBSmartCollection.self)
        guard smartCollections.isEmpty else { return }
        
        let recentlyAdd = OEDBSmartCollection.createObject(in: context)
        recentlyAdd.name = "最近添加"
        recentlyAdd.save()
    }
    
    var collections: [SidebarItem] {
        assert(Thread.isMainThread, "Only call on main thread!")
        
        let context = mainThreadContext
        /**
         对查询结果按 `name` 字段进行排序
         localizedStandardCompare: 排序规则
         */
        let sortDescriptor = NSSortDescriptor(key: "name", ascending: true, selector: #selector(NSString.localizedStandardCompare(_:)))
        
        // 不是从CoreData中查询的
        var collectionsArray: [SidebarItem] = []
        let allGamesCollections = OEDBAllGamesCollection.shared
        collectionsArray.append(allGamesCollections)
        
        let smartCollections = context.allObjects(ofType: OEDBSmartCollection.self, sortedBy: [sortDescriptor])
        collectionsArray.append(contentsOf: smartCollections)
        
        // todo
        
        return collectionsArray
    }
}
