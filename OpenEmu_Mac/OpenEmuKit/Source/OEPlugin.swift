//
//  OEPlugin.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2025/12/31.
//

import Foundation

/**
 1. 松散错误（不推荐）=> 需要文档解释 -1000 的含义
   throw NSError(domain: "org.openemu.OpenEmuKit.OEPlugin", code: -1000, userInfo: nil)

 2. 好处如下:
 // Swift 中抛出
 throw OEGameCorePluginError.invalid

 // Objective-C 中捕获
 NSError *error;
 if ([plugin loadWithError:&error]) {
     if ([error.domain isEqualToString:@"org.openemu.OpenEmuKit.OEPlugin"] && error.code == -1001) {
         NSLog(@"插件无效");
     }
 }
 */

// 这里可以遵守 Error，如果需要自定义 errorDomain、errorCode、errorUserInfo 的话，需要遵守 CustomNSError 协议
public enum OEGameCorePluginError: Int, CustomNSError {
    case alreadLoaded = -1000
    case invalid = -1001
    case outOfSupport = -1002
    
    // 统一错误域
    public static var errorDomain: String { "org.openemu.OpenEmuKit.OEPlugin" }
}

// 自己写的 这样 error.localizedDescription 不再是 OEGameCorePluginError.invalid，而是具体的错误描述信息
extension OEGameCorePluginError {
    public var errorUserInfo: [String : Any] {
        switch self {
        case .alreadLoaded:
            return [NSLocalizedDescriptionKey: "插件已加载"]
        case .invalid:
            return [NSLocalizedDescriptionKey: "插件无效"]
        case .outOfSupport:
            return [NSLocalizedDescriptionKey: "插件不再支持"]
        }
    }
}

public class OEPlugin {
    
    // 使用 Swift 的 Dictionary 在 Objective-C 中会显示为 NSDictionary（不可变），而 NSMutableDictionary 明确表示可变。
    private static var allPluginByType: [String: NSMutableDictionary] = [:]
    private static var pluginsForPathsByType: [String: NSMutableDictionary] = [:]
    private static var pluginsForNamesByType: [String: NSMutableDictionary] = [:]
    
    
    
    /// 初始化的时候必须使用这个方法
    required init(bundleAtURL bundleURL: URL, name: String?) throws {
        
        // bundle 和 infoDictionary 都不为空
        guard let bundle = Bundle(url: bundleURL),
              let infoDictionary = bundle.infoDictionary else {
            // OEGameCorePluginError 必须遵守 Error 协议
            throw OEGameCorePluginError.invalid
        }
        
        let name = name ?? (bundleURL.lastPathComponent as NSString).deletingPathExtension
        
        
    }
}
