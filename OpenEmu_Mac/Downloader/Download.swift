//
//  Download.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/5.
//

import Foundation

class Download: NSObject {
    
    
    var progressHandler: ((Double) -> Bool)?
    var completionHandler: ((URL?, Error?) -> Void)?
    
    private let url: URL
    private var downloadSession: URLSession?
    // 默认卡住
    private var waitSemaphore = DispatchSemaphore(value: 0)
    
    private(set) var destination: URL?
    private(set) var error: Error?
    private(set) var progress: Double = 0 {
        didSet {
            // 不知道这里 progressHandler(progress) 的作用?
            // 留给外界控制？
            if let progressHandler = progressHandler,
                !progressHandler(progress) {
                downloadSession?.invalidateAndCancel()
                downloadSession = nil
            }
        }
    }
    
    init(url: URL) {
        self.url = url
        super.init()
    }
    
    func start() {
        
        progress = 0
        
        let request = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 60)
        let downloadSession = URLSession(configuration: .default, delegate: self, delegateQueue: .main)
        downloadSession.sessionDescription = url.absoluteString
        self.downloadSession = downloadSession
        
        let downloadTask = downloadSession.downloadTask(with: request)
        downloadTask.resume()
        
        error = nil
        destination = nil
    }
    
    func cancel() {
        downloadSession?.invalidateAndCancel()
    }
    
    func waitUntilCompleted() {
       _ = waitSemaphore.wait(timeout: .distantFuture)
    }
    
    private func callCompletionHandler() {
        waitSemaphore.signal()
        
        completionHandler?(destination, error)
        
        // Make sure we only call the completion handler once
        completionHandler = nil
    }
}

extension Download: URLSessionDownloadDelegate {
    
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: (any Error)?) {
        
        self.error = error
        
        callCompletionHandler()
        
        destination = nil
        
        downloadSession?.invalidateAndCancel()
        downloadSession = nil
    }
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64, totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
        let progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        
        // Try reducing the number of callbacks.
        if abs(progress - self.progress) > 0.01 {
            self.progress = progress
        }
    }
    
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        
        let temporaryDirectory = FileManager.default.temporaryDirectory.appendingPathComponent("org.openemu.OpenEmu", isDirectory: true).appendingPathComponent(UUID().uuidString, isDirectory: true)
        let destination = temporaryDirectory.appendingPathComponent(url.lastPathComponent)
        
        try? FileManager.default.createDirectory(at: temporaryDirectory, withIntermediateDirectories: true, attributes: nil)
        try? FileManager.default.copyItem(at: location, to: destination)
        
        self.destination = destination
    }
}
