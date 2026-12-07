#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")"

SDK="$(xcrun --show-sdk-path)"
TARGET="arm64-apple-macosx14.0"
APP="Rightly.app"
APPEX="$APP/Contents/PlugIns/RightlyFinder.appex"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APPEX/Contents/MacOS" "$APPEX/Contents/Resources"

# 主 App：设置界面
swiftc -parse-as-library -O -sdk "$SDK" -target "$TARGET" \
  -framework SwiftUI -framework AppKit -framework FinderSync \
  -o "$APP/Contents/MacOS/Rightly" \
  Shared/*.swift App/*.swift

# Finder 扩展：入口是系统的 NSExtensionMain
swiftc -parse-as-library -O -sdk "$SDK" -target "$TARGET" -application-extension \
  -module-name RightlyFinder \
  -framework AppKit -framework FinderSync \
  -Xlinker -e -Xlinker _NSExtensionMain \
  -o "$APPEX/Contents/MacOS/RightlyFinder" \
  Shared/*.swift Extension/*.swift

# 空白 Word / Excel 模板
for kind in docx xlsx; do
  (cd "Templates/$kind" && zip -X -r -q "../../$APPEX/Contents/Resources/blank.$kind" '[Content_Types].xml' _rels "${${kind/docx/word}/xlsx/xl}")
done

Scripts/makeicns.sh "$APP/Contents/Resources/AppIcon.icns" cursorarrow.click.2 "#FF9F43" "#EE5A24"
cp App/Info.plist "$APP/Contents/Info.plist"
cp Extension/Info.plist "$APPEX/Contents/Info.plist"

# 先签扩展（带沙盒权限），再签外层 App
codesign --force --sign - --entitlements Extension/RightlyFinder.entitlements "$APPEX" >/dev/null
codesign --force --sign - "$APP" >/dev/null
echo "built $(pwd)/$APP"
