//
//  CoreUpdater.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/4.
//

import Cocoa


final class CoreUpdater: NSObject {
    
 
    enum Errors: Error {
        case noDownloadableCoreForIdentifierError
        case newCoreCheckAlreadyPendingError
    }
    
    static let shared = CoreUpdater()
    
    private var coresDict: [String: CoreDownload] = [:]
    
    private var lastCoreListURLTask: URLSessionDataTask?
    
    
    // 继承 NSObject
    override init() {
        super.init()
        

    }
    
    /**
     用于注册一个“清理”或“收尾”代码块，在当前作用域退出时自动执行。
     即使函数中途有 return defer也会执行
     
     func processFile() {
         print("打开文件")
         defer {
             print("关闭文件")
         }
         print("处理文件内容")
         return // 提前返回
         print("这行不会执行")
     }
     
     打开文件
     处理文件内容
     关闭文件
     */
    
    func checkForNewCores(completionHandler handler: ((_ error: Error?) -> Void)? = nil) {
        guard lastCoreListURLTask == nil else {
            handler?(Errors.newCoreCheckAlreadyPendingError)
            return
        }
        
        let coreListURL = URL(string: Bundle.main.infoDictionary!["OECoreListURL"] as! String)!
        let coreListURLRequest = URLRequest(url: coreListURL)
        lastCoreListURLTask = URLSession.shared.dataTask(with: coreListURLRequest, completionHandler: { data, response, error in
            
            if let error {
                // 增加日志
                return
            }
            
            guard let data else {
                // 增加日志
                return
            }
            
            if let coreList = try? XMLDocument(data: data, options: []),
               let coreNodes = try? coreList.nodes(forXPath: "/cores/core") as? [XMLElement] {
                DispatchQueue.main.async {
                    for coreNode in coreNodes {
//                        guard let desNode = try? coreNode.nodes(forXPath: "./description") as? [XMLElement] else { continue }
//                        print("huang ==\(desNode.first?.stringValue ?? "哈哈")")
                        
                        guard let coreID = coreNode.attribute(forName: "id")?.stringValue,
                              self.coresDict[coreID] == nil,
                              let coreName = coreNode.attribute(forName: "name")?.stringValue,
                              let systemNodes = try? coreNode.nodes(forXPath: "./systems/system") as? [XMLElement],
                              let appcastURLString = coreNode.attribute(forName: "appcastURL")?.stringValue,
                              let appcastURL = URL(string: appcastURLString) else { continue }
                                
                                
                            // 获取子XML
                        
                    }
                }
            }
                
            
        })
        
        lastCoreListURLTask?.resume()
    }
}

// 下载对应的插件资源

private final class CoreAppcast {
    
    let url: URL
    var items:[CoreAppcastItem] = []
    
    init(url: URL) {
        self.url = url
    }
    
    func fetch(completionHandler handler: (() -> Void)? = nil) {
       let task = URLSession.shared.dataTask(with: URLRequest(url: url)) { data, response, error in
            defer { handler?() }
            
            guard let data else { return }
            
            do {
                self.items = try self.process(data: data)
            } catch {
                print("Failed to process data")
            }
        }
        task.resume()
    }
    
    private func process(data: Data) throws -> [CoreAppcastItem] {
        let appcast = try XMLDocument(data: data, options: [])
        let items = try appcast.nodes(forXPath: "/rss/channel/item") as! [XMLElement]
        return items.compactMap { item in
            // 注意: 这里是 elements
            if let enclosure = item.elements(forName: "enclosure").first,
               let fileURL = enclosure.attribute(forName: "url")?.stringValue,
               let url = URL(string: fileURL),
               let version = enclosure.attribute(forName: "sparkle:version")?.stringValue,
               let minOSVersion = item.elements(forName: "sparkle:minimumSystemVersion").first?.stringValue {
                return .init(url: url, version: version, minOSVersion: minOSVersion)
            } else {
                return nil
            }
        }
    }
}

struct CoreAppcastItem {
    let version: String
    let fileURL: URL
    let minimumSystemVersion: String
    
    init(url: URL, version: String, minOSVersion: String) {
        self.fileURL = url
        self.version = version
        self.minimumSystemVersion = minOSVersion
    }
}
