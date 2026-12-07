import Foundation

/// 主 App 和 Finder 扩展共用的配置。
/// 主 App 写自己的偏好设置，扩展通过 shared-preference 例外只读这一份。
enum Shared {
    static let appID = "local.demo.rightly"

    static var defaults: UserDefaults {
        if Bundle.main.bundleIdentifier == appID { return .standard }
        return UserDefaults(suiteName: appID) ?? .standard
    }

    static var enabledTemplates: [String] {
        get { defaults.stringArray(forKey: "enabledTemplates") ?? FileTemplate.defaultEnabled }
        set { defaults.set(newValue, forKey: "enabledTemplates") }
    }

    static var terminalID: String {
        get { defaults.string(forKey: "terminalID") ?? Launcher.terminals[0].id }
        set { defaults.set(newValue, forKey: "terminalID") }
    }

    static var editorID: String {
        get { defaults.string(forKey: "editorID") ?? Launcher.editors[0].id }
        set { defaults.set(newValue, forKey: "editorID") }
    }
}

struct FileTemplate: Identifiable {
    let id: String
    let title: String
    let symbol: String
    var resource: String? = nil
    var content: String = ""
    var executable = false

    var ext: String { id }

    static let all: [FileTemplate] = [
        FileTemplate(id: "txt", title: "文本文档", symbol: "doc.plaintext"),
        FileTemplate(id: "md", title: "Markdown", symbol: "text.document", content: "# \n"),
        FileTemplate(id: "docx", title: "Word 文档", symbol: "doc.richtext", resource: "blank.docx"),
        FileTemplate(id: "xlsx", title: "Excel 表格", symbol: "tablecells", resource: "blank.xlsx"),
        FileTemplate(id: "json", title: "JSON", symbol: "curlybraces", content: "{\n  \n}\n"),
        FileTemplate(id: "html", title: "HTML", symbol: "chevron.left.forwardslash.chevron.right",
                     content: "<!DOCTYPE html>\n<html lang=\"zh-CN\">\n<head>\n  <meta charset=\"UTF-8\">\n  <title></title>\n</head>\n<body>\n\n</body>\n</html>\n"),
        FileTemplate(id: "py", title: "Python", symbol: "terminal", content: "#!/usr/bin/env python3\n\n"),
        FileTemplate(id: "sh", title: "Shell 脚本", symbol: "apple.terminal",
                     content: "#!/bin/zsh\nset -euo pipefail\n\n", executable: true),
    ]

    static let defaultEnabled = ["txt", "md", "docx", "xlsx"]
}

struct LaunchTarget: Identifiable, Hashable {
    let id: String // bundle identifier
    let name: String
}

enum Launcher {
    static let terminals = [
        LaunchTarget(id: "com.apple.Terminal", name: "终端"),
        LaunchTarget(id: "com.googlecode.iterm2", name: "iTerm"),
        LaunchTarget(id: "com.mitchellh.ghostty", name: "Ghostty"),
        LaunchTarget(id: "dev.warp.Warp-Stable", name: "Warp"),
    ]

    static let editors = [
        LaunchTarget(id: "com.microsoft.VSCode", name: "VS Code"),
        LaunchTarget(id: "com.todesktop.230313mt0n2", name: "Cursor"),
        LaunchTarget(id: "dev.zed.Zed", name: "Zed"),
        LaunchTarget(id: "com.sublimetext.4", name: "Sublime Text"),
    ]
}

enum FileNaming {
    /// “未命名.txt” 已存在时依次尝试 “未命名 2.txt”“未命名 3.txt”……
    static func uniqueURL(in directory: URL, base: String, ext: String,
                          exists: (URL) -> Bool = { FileManager.default.fileExists(atPath: $0.path) }) -> URL {
        var n = 1
        while true {
            let name = n == 1 ? "\(base).\(ext)" : "\(base) \(n).\(ext)"
            let url = directory.appendingPathComponent(name)
            if !exists(url) { return url }
            n += 1
        }
    }
}
