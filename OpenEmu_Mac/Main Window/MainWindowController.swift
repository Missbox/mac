//
//  MainWindowController.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/4.
//

import Cocoa

class MainWindowController: NSWindowController {
    
    override var windowNibName: NSNib.Name? {
        return NSNib.Name("MainWindowController")
    }
    
    @IBOutlet weak var placeholderView: NSView!
    
    private lazy var libraryController = LibraryController()
    
    private var _currentContentController: NSViewController?
    private var currentContentController: NSViewController? {
        get {
            _currentContentController
        }
        set {
            
            let newController = newValue ?? libraryController
            // same controller
            if newController == _currentContentController { return }
            
            guard let window = window else { return assertionFailure("MainWindow is nil") }
            
            if newController is SetupAssistant {
                window.toolbar = nil
                window.titleVisibility = .hidden
                window.titlebarAppearsTransparent = true
                window.styleMask.remove(.closable)
                
            }
            
            newController.view.frame = placeholderView.bounds
            newController.view.autoresizingMask = [.width, .height]
            placeholderView.addSubview(newController.view)
        }
    }
    

    override func windowDidLoad() {
        super.windowDidLoad()

        setUpPlaceholderView()
        setUpCurrentContentController()
    }
    
    private func setUpPlaceholderView() {
        
    }
    
    private func setUpCurrentContentController() {
//        let setupAssistant = SetupAssistant()
//        window?.center()
//        currentContentController = setupAssistant
        
        let ctrl = HomebrewViewController()
        window?.center()
        currentContentController = ctrl
    }
    
}
