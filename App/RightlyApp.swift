import AppKit
import FinderSync
import SwiftUI

@main
struct RightlyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        Window("Rightly", id: "main") {
            SettingsView()
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct SettingsView: View {
    @State private var extensionEnabled = FIFinderSyncController.isExtensionEnabled
    @State private var enabled = Set(Shared.enabledTemplates)
    @State private var terminalID = Shared.terminalID
    @State private var editorID = Shared.editorID

    var body: some View {
        Form {
            Section {
                HStack(spacing: 12) {
                    Image(systemName: extensionEnabled ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(extensionEnabled ? .green : .orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(extensionEnabled ? "Finder 扩展已启用" : "Finder 扩展还没启用")
                            .font(.headline)
                        Text(extensionEnabled
                             ? "在 Finder 里右键就能看到 Rightly 的菜单。"
                             : "点右边的按钮，在列表里勾选 Rightly。")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("扩展设置…") { FIFinderSyncController.showExtensionManagementInterface() }
                }
            }

            Section("“新建文件”里显示") {
                ForEach(FileTemplate.all) { template in
                    Toggle(isOn: Binding(
                        get: { enabled.contains(template.id) },
                        set: { on in
                            if on { enabled.insert(template.id) } else { enabled.remove(template.id) }
                            Shared.enabledTemplates = FileTemplate.all.map(\.id).filter(enabled.contains)
                        }
                    )) {
                        Label("\(template.title)（.\(template.ext)）", systemImage: template.symbol)
                    }
                }
            }

            Section("用什么打开") {
                Picker("终端", selection: $terminalID) {
                    ForEach(Launcher.terminals) { app in
                        Text(isInstalled(app) ? app.name : "\(app.name)（未安装）").tag(app.id)
                    }
                }
                .onChange(of: terminalID) { _, id in Shared.terminalID = id }

                Picker("编辑器", selection: $editorID) {
                    ForEach(Launcher.editors) { app in
                        Text(isInstalled(app) ? app.name : "\(app.name)（未安装）").tag(app.id)
                    }
                }
                .onChange(of: editorID) { _, id in Shared.editorID = id }
            }

            Section {
                Text("改动立即生效，不用重启 Finder。显示 / 隐藏隐藏文件可以直接在 Finder 里按 ⇧⌘.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize()
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            extensionEnabled = FIFinderSyncController.isExtensionEnabled
        }
    }

    private func isInstalled(_ app: LaunchTarget) -> Bool {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.id) != nil
    }
}
