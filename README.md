# Rightly

macOS 的 Finder 右键增强工具。只保留日常最高频的几个右键动作，轻快、无冗余。

## 功能

- **新建文件**：在 Finder 右键菜单快速新建 `.txt`、`.md`、`.docx`、`.xlsx`、`.json`、`.html`、`.py`、`.sh`（脚本默认带可执行权限，重名自动顺延编号，新建后自动选中便于直接回车改名）
- **复制路径 / 文件名**：选中文件或文件夹时支持复制完整路径或文件名，空白处右键可复制当前目录路径
- **在终端中打开**：支持系统终端、iTerm、Ghostty、Warp，自动隐藏未安装项
- **在编辑器中打开**：支持 VS Code、Cursor、Zed、Sublime Text，自动隐藏未安装项
- **即时生效的设置窗口**：打开主 App 即可勾选启用的模板、切换默认终端与编辑器，无需重启 Finder

## 启用 Finder 扩展

1. 编译并打开 `Rightly.app`
2. 点击窗口里的「扩展设置…」，在系统扩展列表中勾选 **Rightly**
3. 回到 Finder 任意目录右键即可看到菜单

## 编译与测试

需要 Apple Silicon Mac、macOS 14.0 或更新版本，以及 Xcode 命令行工具，不需要打开 Xcode。

```bash
./Tests/run.sh   # 运行文件命名与模板单元测试
./build.sh       # 编译主 App 与 RightlyFinder.appex 扩展
open Rightly.app
```

`Rightly.app` 为本地编译产物，不会提交到仓库。脚本使用本机 ad-hoc 签名；如需上架 Mac App Store，需配置开发者证书并按 App Group 规范替换临时沙盒例外权限。
