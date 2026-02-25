import AppKit
import SwiftUI

final class WindowManager {
    static let shared = WindowManager()
    
    private var settingsWindow: NSWindow?
    private var restReminderWindow: NSWindow?
    private weak var viewModel: TimerViewModel?
    private var settingsWindowDelegate: WindowDelegate?
    
    private init() {}
    
    func setViewModel(_ viewModel: TimerViewModel) {
        self.viewModel = viewModel
    }
    
    func showSettingsWindow() {
        guard let viewModel = viewModel else { return }
        
        if let existingWindow = settingsWindow {
            existingWindow.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        let settingsView = SettingsView(viewModel: viewModel) { [weak self] in
            self?.hideSettingsWindow()
        }
        
        let hostingController = NSHostingController(rootView: settingsView)
        
        let window = NSWindow(contentViewController: hostingController)
        window.title = "设置"
        window.styleMask = [.titled, .closable]
        window.level = .floating
        window.center()
        window.isReleasedWhenClosed = false
        
        settingsWindowDelegate = WindowDelegate { [weak self] in
            self?.settingsWindow = nil
            self?.settingsWindowDelegate = nil
        }
        window.delegate = settingsWindowDelegate
        
        settingsWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hideSettingsWindow() {
        settingsWindow?.close()
        settingsWindow = nil
        settingsWindowDelegate = nil
    }
    
    func showRestReminderWindow() {
        guard let viewModel = viewModel else { return }
        
        if restReminderWindow != nil {
            return
        }
        
        let restView = RestReminderView(viewModel: viewModel) { [weak self] in
            self?.hideRestReminderWindow()
            viewModel.skip()
        }
        
        let hostingController = NSHostingController(rootView: restView)
        
        let window = NSWindow(contentViewController: hostingController)
        window.styleMask = [.borderless, .fullSizeContentView]
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = false
        
        if let screen = NSScreen.main {
            window.setFrame(screen.frame, display: true)
        }
        
        restReminderWindow = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func hideRestReminderWindow() {
        restReminderWindow?.close()
        restReminderWindow = nil
    }
}

private class WindowDelegate: NSObject, NSWindowDelegate {
    private let onClose: () -> Void
    
    init(onClose: @escaping () -> Void) {
        self.onClose = onClose
    }
    
    func windowWillClose(_ notification: Notification) {
        onClose()
    }
}
