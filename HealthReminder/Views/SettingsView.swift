import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: TimerViewModel
    @State private var workInterval: Int
    @State private var restInterval: Int
    @State private var launchAtLogin: Bool
    var onDismiss: () -> Void
    
    private let workIntervalOptions = [5, 10, 15, 20, 25, 30, 45, 60, 90, 120]
    private let restIntervalOptions = [1, 2, 3, 5, 10, 15, 20, 30]
    
    init(viewModel: TimerViewModel, onDismiss: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onDismiss = onDismiss
        _workInterval = State(initialValue: viewModel.settings.workIntervalMinutes)
        _restInterval = State(initialValue: viewModel.settings.restIntervalMinutes)
        _launchAtLogin = State(initialValue: LaunchAtLoginService.shared.isEnabled)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Text("设置")
                .font(.headline)
                .padding(.top, 20)
                .padding(.bottom, 16)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("工作间隔")
                        .frame(width: 80, alignment: .leading)
                    Picker("", selection: $workInterval) {
                        ForEach(workIntervalOptions, id: \.self) { minutes in
                            Text("\(minutes) 分钟").tag(minutes)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 120)
                }
                
                HStack {
                    Text("休息时长")
                        .frame(width: 80, alignment: .leading)
                    Picker("", selection: $restInterval) {
                        ForEach(restIntervalOptions, id: \.self) { minutes in
                            Text("\(minutes) 分钟").tag(minutes)
                        }
                    }
                    .labelsHidden()
                    .frame(width: 120)
                }
                
                Toggle("开机自动启动", isOn: $launchAtLogin)
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 20)
            
            Spacer()
            
            Divider()
            
            HStack(spacing: 12) {
                Button("取消") {
                    onDismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Button("保存") {
                    saveSettings()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
        }
        .frame(width: 300, height: 260)
    }
    
    private func saveSettings() {
        let newSettings = UserSettings(
            workIntervalMinutes: workInterval,
            restIntervalMinutes: restInterval,
            launchAtLogin: launchAtLogin
        )
        UserDefaultsService.shared.save(newSettings)
        LaunchAtLoginService.shared.setEnabled(launchAtLogin)
        viewModel.reloadSettings()
        onDismiss()
    }
}
