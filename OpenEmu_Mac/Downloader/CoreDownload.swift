//
//  CoreDownload.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/4.
//

import Cocoa

final class CoreDownload: NSObject {
    
    
    weak var delegate: CoreDownloadDelegate?
    
    var bundleIdentifier = ""
    
    private(set) var isDownloading = false
    private(set) var progress: Double = 0
    
    var appcastItem: CoreAppcastItem?
    
    private var downloadSession: URLSession?
    
    func start() {
        guard let appcastItem = appcastItem, !isDownloading else { return }
        
        // 不等于nil才会触发
        assert(downloadSession == nil, "There shouldn't be a previous download session.")
        
        let downloadSession = URLSession(configuration: .default, delegate: self, delegateQueue: .main)
        downloadSession.sessionDescription = bundleIdentifier
        self.downloadSession = downloadSession
        
        let downloadTask = downloadSession.downloadTask(with: URLRequest(url: appcastItem.fileURL))
        // 开始下载
        downloadTask.resume()
        
        isDownloading = true
        delegate?.coreDownloadDidStart(self)
    }
}

extension CoreDownload: URLSessionDownloadDelegate {
    
    /// 下载完成
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        isDownloading = false
        progress = 0
        
        downloadSession?.finishTasksAndInvalidate()
        downloadSession = nil
        
        // 发生了错误
        if let error = error {
            if let delegate = delegate,
               delegate.responds(to: #selector(CoreDownloadDelegate.coreDownloadDidFail(_:withError:))) {
                delegate.coreDownloadDidFail?(self, withError: error)
            } else {
                NSApplication.shared.presentError(error)
            }
        } else {
            // delegate为nil, 就不会执行: 这里应该判断一下是否能响应 coreDownloadDidFinish 方法的
            delegate?.coreDownloadDidFinish(self)
        }
    }
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
    }
    
    /// 这里可以拿到下载的文件位置
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
       
        // 存储文件夹
        let coresFolder = URL.oeApplicationSupportDirectory.appendingPathComponent("Cores", isDirectory: true)
        
        guard let fileName = ArchiveHelper.decompressFileInArchive(at: location, toDirectory: coresFolder)
        else { return }
        
        let fullPluginURL = coresFolder.appendingPathComponent(fileName)
        
        
    }
    
    
}

// 为了OC也能使用
@objc protocol CoreDownloadDelegate: NSObjectProtocol {
    @objc func coreDownloadDidStart(_ download: CoreDownload)
    @objc func coreDownloadDidFinish(_ download: CoreDownload)
    @objc optional func coreDownloadDidFail(_ download: CoreDownload, withError error: Error?)
}
