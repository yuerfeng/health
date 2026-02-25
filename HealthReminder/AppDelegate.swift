import AppKit
import SwiftUI
import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var menu: NSMenu!
    private var viewModel: TimerViewModel!
    private var cancellables = Set<AnyCancellable>()
    
    private var startPauseMenuItem: NSMenuItem!
    private var statusMenuItem: NSMenuItem!
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        viewModel = TimerViewModel()
        WindowManager.shared.setViewModel(viewModel)
        
        setupMenu()
        setupStatusItem()
        setupBindings()
        
        viewModel.startWork()
    }
    
    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "timer", accessibilityDescription: "Health Reminder")
        }
        
        statusItem.menu = menu
    }
    
    private func setupMenu() {
        menu = NSMenu()
        
        statusMenuItem = NSMenuItem(title: "状态: 空闲", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        startPauseMenuItem = NSMenuItem(title: "开始", action: #selector(toggleStartPause), keyEquivalent: "s")
        startPauseMenuItem.target = self
        menu.addItem(startPauseMenuItem)
        
        let restNowItem = NSMenuItem(title: "立即休息", action: #selector(restNow), keyEquivalent: "r")
        restNowItem.target = self
        menu.addItem(restNowItem)
        
        let stopItem = NSMenuItem(title: "停止", action: #selector(stopTimer), keyEquivalent: "x")
        stopItem.target = self
        menu.addItem(stopItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let settingsItem = NSMenuItem(title: "设置...", action: #selector(openSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "退出", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
    }
    
    private func setupBindings() {
        viewModel.$currentState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                self?.updateMenuForState(state)
            }
            .store(in: &cancellables)
        
        viewModel.onRestStart = { [weak self] in
            DispatchQueue.main.async {
                WindowManager.shared.showRestReminderWindow()
            }
        }
        
        viewModel.onRestEnd = {
            DispatchQueue.main.async {
                WindowManager.shared.hideRestReminderWindow()
            }
        }
    }
    
    private func updateMenuForState(_ state: TimerState) {
        let timeString = viewModel.formattedRemainingTime
        
        switch state {
        case .idle:
            statusMenuItem.title = "状态: 空闲"
            startPauseMenuItem.title = "开始"
            statusItem.button?.image = NSImage(systemSymbolName: "timer", accessibilityDescription: nil)
        case .working:
            statusMenuItem.title = "工作中: \(timeString)"
            startPauseMenuItem.title = "暂停"
            statusItem.button?.image = NSImage(systemSymbolName: "timer.circle.fill", accessibilityDescription: nil)
        case .resting:
            statusMenuItem.title = "休息中: \(timeString)"
            startPauseMenuItem.title = "暂停"
            statusItem.button?.image = NSImage(systemSymbolName: "cup.and.saucer.fill", accessibilityDescription: nil)
        case .paused:
            statusMenuItem.title = "已暂停: \(timeString)"
            startPauseMenuItem.title = "继续"
            statusItem.button?.image = NSImage(systemSymbolName: "pause.circle", accessibilityDescription: nil)
        }
    }
    
    @objc private func toggleStartPause() {
        if viewModel.currentState.isIdle {
            viewModel.startWork()
        } else {
            viewModel.togglePause()
        }
    }
    
    @objc private func restNow() {
        viewModel.startRest()
    }
    
    @objc private func stopTimer() {
        viewModel.stop()
    }
    
    @objc private func openSettings() {
        WindowManager.shared.showSettingsWindow()
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
}
