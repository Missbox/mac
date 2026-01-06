//
//  SetupAssistant.swift
//  OpenEmu_Mac
//
//  Created by rainbow on 2026/1/4.
//

import Cocoa

class SetupAssistant: NSViewController {

    @IBOutlet weak var coreListDownloadProgress: NSProgressIndicator!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        attemptInitialCoreListUpdate()
    }
    
    private func attemptInitialCoreListUpdate() {
        coreListDownloadProgress.startAnimation(nil)
        
        CoreUpdater.shared.checkForNewCores { error in
            
        }
    }
    
}
