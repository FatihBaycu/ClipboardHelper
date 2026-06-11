//
//  main.swift
//  ClipboardHelper
//
//  Helper service running silently in the background (LSUIElement) and
//  injecting paste signals received from the main application.
//

import AppKit
import Foundation

class AppDelegate: NSObject, NSApplicationDelegate {
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSLog("ClipboardHelper: Started.")
        
        // Check/request accessibility permission on launch
        checkAccessibilityPermission()
        
        // Listen for distributed notifications from the main application
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handlePasteRequest(_:)),
            name: NSNotification.Name("fatih.baycu.Clipboard.pasteRequest"),
            object: nil
        )
        
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleStatusQuery(_:)),
            name: NSNotification.Name("fatih.baycu.Clipboard.statusQuery"),
            object: nil
        )
        
        // Send status report on launch
        reportStatus()
    }
    
    private func checkAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        let hasPermission = AXIsProcessTrustedWithOptions(options)
        if !hasPermission {
            NSLog("ClipboardHelper: No accessibility permission. Prompting user.")
        } else {
            NSLog("ClipboardHelper: Accessibility permission is active.")
        }
        
        // Permission status might have changed, report it
        reportStatus()
    }
    
    @objc func handleStatusQuery(_ notification: Notification) {
        NSLog("ClipboardHelper: Status query received.")
        reportStatus()
    }
    
    private func reportStatus() {
        let hasPermission = AXIsProcessTrusted()
        NSLog("ClipboardHelper: Reporting status... Permission status: \(hasPermission)")
        DistributedNotificationCenter.default().postNotificationName(
            NSNotification.Name("fatih.baycu.ClipboardHelper.statusReport"),
            object: hasPermission ? "true" : "false",
            userInfo: nil,
            deliverImmediately: true
        )
    }
    
    @objc func handlePasteRequest(_ notification: Notification) {
        NSLog("ClipboardHelper: Paste signal received.")
        
        // Read PID from the "object" parameter
        // (Since macOS sandbox policy clears the userInfo dictionary,
        //  the PID is transmitted as a string via the object parameter)
        var targetApp: NSRunningApplication?
        
        if let pidString = notification.object as? String,
           let pid = Int32(pidString),
           pid != 0 {
            targetApp = NSRunningApplication(processIdentifier: pid)
            if let app = targetApp {
                NSLog("ClipboardHelper: Target application found: \(app.localizedName ?? "Unknown") (PID: \(pid))")
            } else {
                NSLog("ClipboardHelper: Application not found for PID \(pid).")
            }
        } else {
            // If PID is not provided, find the frontmost application other than Clipboard/ClipboardHelper
            targetApp = NSWorkspace.shared.runningApplications.first(where: {
                $0.isActive && $0.bundleIdentifier != "fatih.baycu.Clipboard" && $0.bundleIdentifier != "fatih.baycu.ClipboardHelper"
            })
            if targetApp == nil {
                targetApp = NSWorkspace.shared.frontmostApplication
            }
            NSLog("ClipboardHelper: PID not provided, using frontmost application: \(targetApp?.localizedName ?? "None")")
        }
        
        // Activate target application (give focus to it)
        if let app = targetApp {
            NSLog("ClipboardHelper: Focusing on target application: \(app.localizedName ?? "")")
            let activated = app.activate()
            NSLog("ClipboardHelper: Activation result: \(activated)")
        }
        
        // Paste after a delay to ensure focus has transitioned completely
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.simulatePaste()
        }
    }
    
    private func simulatePaste() {
        // Try with CGEvent first
        let cgSuccess = simulateWithCGEvent()
        
        if !cgSuccess {
            // If CGEvent fails, try with AppleScript
            NSLog("ClipboardHelper: CGEvent failed, trying AppleScript...")
            simulateWithAppleScript()
        }
    }
    
    /// Simulate Cmd+V via CGEvent API
    private func simulateWithCGEvent() -> Bool {
        guard AXIsProcessTrusted() else {
            NSLog("ClipboardHelper: No accessibility permission, skipping CGEvent.")
            return false
        }
        
        let vKeyCode: CGKeyCode = 0x09
        
        // combinedSessionState: Uses keyboard state at the session level
        // (Instead of hidSystemState — more reliable for background applications)
        let source = CGEventSource(stateID: .combinedSessionState)
        
        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: false) else {
            NSLog("ClipboardHelper: Failed to create CGEvent.")
            return false
        }
        
        // Add Command (⌘) flag
        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        
        // Inject events at session level
        // (cgSessionEventTap: Session level — more reliable for background applications)
        keyDown.post(tap: .cgSessionEventTap)
        keyUp.post(tap: .cgSessionEventTap)
        
        NSLog("ClipboardHelper: Simulated paste via CGEvent.")
        return true
    }
    
    /// Simulate Cmd+V via AppleScript (fallback method)
    private func simulateWithAppleScript() {
        let script = NSAppleScript(source: """
            tell application "System Events"
                keystroke "v" using command down
            end tell
        """)
        
        var error: NSDictionary?
        script?.executeAndReturnError(&error)
        
        if let error = error {
            NSLog("ClipboardHelper: AppleScript error: \(error)")
        } else {
            NSLog("ClipboardHelper: Paste via AppleScript successful.")
        }
    }
}

// Initialize application and bind to delegate
let delegate = AppDelegate()
let app = NSApplication.shared
app.delegate = delegate
app.run()
