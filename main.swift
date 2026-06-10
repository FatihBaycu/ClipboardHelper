//
//  main.swift
//  ClipboardHelper
//
//  Arka planda sessizce çalışan (LSUIElement) ve ana uygulamadan
//  gelen yapıştırma sinyallerini enjekte eden yardımcı servis.
//

import AppKit
import Foundation

class AppDelegate: NSObject, NSApplicationDelegate {
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSLog("ClipboardHelper: Başlatıldı.")
        
        // İlk açılışta erişilebilirlik iznini kontrol et/iste
        checkAccessibilityPermission()
        
        // Ana uygulamadan gelecek dağıtılmış bildirimleri dinle
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handlePasteRequest(_:)),
            name: NSNotification.Name("fatih.baycu.Clipboard.pasteRequest"),
            object: nil
        )
    }
    
    private func checkAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true] as CFDictionary
        let hasPermission = AXIsProcessTrustedWithOptions(options)
        if !hasPermission {
            NSLog("ClipboardHelper: Erişilebilirlik izni yok. Kullanıcıdan onay isteniyor.")
        } else {
            NSLog("ClipboardHelper: Erişilebilirlik izni aktif.")
        }
    }
    
    @objc func handlePasteRequest(_ notification: Notification) {
        NSLog("ClipboardHelper: Yapıştırma sinyali alındı.")
        
        // PID bilgisini "object" parametresinden oku
        // (macOS sandbox politikası userInfo sözlüğünü sıfırladığı için
        //  PID bilgisi object parametresi ile string olarak iletilir)
        var targetApp: NSRunningApplication?
        
        if let pidString = notification.object as? String,
           let pid = Int32(pidString),
           pid != 0 {
            targetApp = NSRunningApplication(processIdentifier: pid)
            if let app = targetApp {
                NSLog("ClipboardHelper: Hedef uygulama bulundu: \(app.localizedName ?? "Bilinmiyor") (PID: \(pid))")
            } else {
                NSLog("ClipboardHelper: PID \(pid) için uygulama bulunamadı.")
            }
        } else {
            // PID gelmezse, Clipboard dışındaki en öndeki uygulamayı bul
            targetApp = NSWorkspace.shared.runningApplications.first(where: {
                $0.isActive && $0.bundleIdentifier != "fatih.baycu.Clipboard" && $0.bundleIdentifier != "fatih.baycu.ClipboardHelper"
            })
            if targetApp == nil {
                targetApp = NSWorkspace.shared.frontmostApplication
            }
            NSLog("ClipboardHelper: PID gelmedi, en öndeki uygulama kullanılıyor: \(targetApp?.localizedName ?? "Yok")")
        }
        
        // Hedef uygulamayı aktif et (odağı ona ver)
        if let app = targetApp {
            NSLog("ClipboardHelper: Hedef uygulamaya odaklanılıyor: \(app.localizedName ?? "")")
            let activated = app.activate()
            NSLog("ClipboardHelper: Aktivasyon sonucu: \(activated)")
        }
        
        // Odağın tam geçebilmesi için bekleme süresinden sonra yapıştır
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.simulatePaste()
        }
    }
    
    private func simulatePaste() {
        // Önce CGEvent ile dene
        let cgSuccess = simulateWithCGEvent()
        
        if !cgSuccess {
            // CGEvent başarısız olursa AppleScript ile dene
            NSLog("ClipboardHelper: CGEvent başarısız, AppleScript deneniyor...")
            simulateWithAppleScript()
        }
    }
    
    /// CGEvent API ile Cmd+V simülasyonu
    private func simulateWithCGEvent() -> Bool {
        guard AXIsProcessTrusted() else {
            NSLog("ClipboardHelper: Erişilebilirlik izni yok, CGEvent atlanıyor.")
            return false
        }
        
        let vKeyCode: CGKeyCode = 0x09
        
        // combinedSessionState: Oturum seviyesinde klavye durumunu kullanır
        // (hidSystemState yerine — arka plan uygulamaları için daha güvenilir)
        let source = CGEventSource(stateID: .combinedSessionState)
        
        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: false) else {
            NSLog("ClipboardHelper: CGEvent oluşturma hatası.")
            return false
        }
        
        // Command (⌘) bayrağını ekle
        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        
        // Event'leri oturum seviyesinde enjekte et
        // (cgSessionEventTap: Oturum seviyesi — arka plan uygulamaları için daha güvenilir)
        keyDown.post(tap: .cgSessionEventTap)
        keyUp.post(tap: .cgSessionEventTap)
        
        NSLog("ClipboardHelper: CGEvent ile yapıştırma simüle edildi.")
        return true
    }
    
    /// AppleScript ile Cmd+V simülasyonu (yedek yöntem)
    private func simulateWithAppleScript() {
        let script = NSAppleScript(source: """
            tell application "System Events"
                keystroke "v" using command down
            end tell
        """)
        
        var error: NSDictionary?
        script?.executeAndReturnError(&error)
        
        if let error = error {
            NSLog("ClipboardHelper: AppleScript hatası: \(error)")
        } else {
            NSLog("ClipboardHelper: AppleScript ile yapıştırma başarılı.")
        }
    }
}

// Uygulamayı başlat ve delegate'e bağla
let delegate = AppDelegate()
let app = NSApplication.shared
app.delegate = delegate
app.run()
