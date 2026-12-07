import AppKit
import FinderSync

/// Finder 右键菜单。Finder 会为每次弹出菜单调用 menu(for:)，
/// 点击后的回调统一发到这个对象上；菜单项的 representedObject 不会被保留，所以用 tag 区分模板。
class FinderSync: FIFinderSync {
    private let finder = FIFinderSyncController.default()

    override init() {
        super.init()
        finder.directoryURLs = [URL(fileURLWithPath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu {
        let menu = NSMenu(title: "")
        switch menuKind {
        case .contextualMenuForItems:
            menu.addItem(item("复制路径", "doc.on.doc", #selector(copySelectedPaths(_:))))
            menu.addItem(item("复制文件名", "textformat", #selector(copySelectedNames(_:))))
            addOpenItems(to: menu)
            addNewFileMenu(to: menu)
        case .contextualMenuForContainer, .toolbarItemMenu:
            addNewFileMenu(to: menu)
            menu.addItem(item("复制当前路径", "doc.on.doc", #selector(copyFolderPath(_:))))
            addOpenItems(to: menu)
        default:
            break
        }
        return menu
    }

    // MARK: 菜单

    private func addNewFileMenu(to menu: NSMenu) {
        let enabled = Set(Shared.enabledTemplates)
        let sub = NSMenu(title: "新建文件")
        for (index, template) in FileTemplate.all.enumerated() where enabled.contains(template.id) {
            let entry = item("\(template.title)（.\(template.ext)）", template.symbol, #selector(newFile(_:)))
            entry.tag = index
            sub.addItem(entry)
        }
        guard !sub.items.isEmpty else { return }
        let parent = item("新建文件", "doc.badge.plus", nil)
        parent.submenu = sub
        menu.addItem(parent)
    }

    private func addOpenItems(to menu: NSMenu) {
        if let terminal = installed(Shared.terminalID, in: Launcher.terminals) {
            menu.addItem(item("在\(terminal.name)中打开", "terminal", #selector(openInTerminal(_:))))
        }
        if let editor = installed(Shared.editorID, in: Launcher.editors) {
            menu.addItem(item("在 \(editor.name) 中打开", "chevron.left.forwardslash.chevron.right", #selector(openInEditor(_:))))
        }
    }

    private func item(_ title: String, _ symbol: String, _ action: Selector?) -> NSMenuItem {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
        entry.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        return entry
    }

    private func installed(_ id: String, in list: [LaunchTarget]) -> LaunchTarget? {
        guard NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) != nil else { return nil }
        return list.first { $0.id == id } ?? LaunchTarget(id: id, name: id)
    }

    // MARK: 动作

    @objc func newFile(_ sender: NSMenuItem) {
        guard let folder = finder.targetedURL(), FileTemplate.all.indices.contains(sender.tag) else { return }
        let template = FileTemplate.all[sender.tag]
        let url = FileNaming.uniqueURL(in: folder, base: "未命名", ext: template.ext)
        do {
            if let name = template.resource, let source = Bundle.main.url(forResource: name, withExtension: nil) {
                try FileManager.default.copyItem(at: source, to: url)
            } else {
                try Data(template.content.utf8).write(to: url)
            }
            if template.executable {
                try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
            }
            // 选中新文件，按回车就能改名。
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            NSLog("Rightly: create \(url.path) failed: \(error)")
            NSSound.beep()
        }
    }

    @objc func copySelectedPaths(_ sender: NSMenuItem) {
        copy(selection.map(\.path))
    }

    @objc func copySelectedNames(_ sender: NSMenuItem) {
        copy(selection.map(\.lastPathComponent))
    }

    @objc func copyFolderPath(_ sender: NSMenuItem) {
        if let folder = finder.targetedURL() { copy([folder.path]) }
    }

    @objc func openInTerminal(_ sender: NSMenuItem) {
        // 选中的是文件夹就进这个文件夹，选中的是文件就进它所在的文件夹。
        let folders = selection.isEmpty
            ? [finder.targetedURL()].compactMap { $0 }
            : selection.map { isDirectory($0) ? $0 : $0.deletingLastPathComponent() }
        open(Array(Set(folders)), with: Shared.terminalID)
    }

    @objc func openInEditor(_ sender: NSMenuItem) {
        let targets = selection.isEmpty ? [finder.targetedURL()].compactMap { $0 } : selection
        open(targets, with: Shared.editorID)
    }

    // MARK: 工具

    private var selection: [URL] { finder.selectedItemURLs() ?? [] }

    private func copy(_ lines: [String]) {
        guard !lines.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(lines.joined(separator: "\n"), forType: .string)
    }

    private func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
    }

    private func open(_ urls: [URL], with bundleID: String) {
        guard !urls.isEmpty, let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else { return }
        NSWorkspace.shared.open(urls, withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration())
    }
}
