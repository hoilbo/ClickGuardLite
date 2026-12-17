#!/bin/bash
set -eu
cd "$(dirname "$0")"
if ! /usr/bin/xcrun --find clang >/dev/null 2>&1; then
    echo '需要 Apple 命令行工具，请完成安装后重新执行本脚本。'
    /usr/bin/xcode-select --install || true
    exit 1
fi
if /usr/bin/pgrep -U "$(id -u)" -x 'HBClickGuard2?' >/dev/null; then echo "请先从菜单栏退出旧版 ClickGuard，再重新安装。"; exit 1; fi
dest="$HOME/Applications/ClickGuardLite.app"
if [[ -e "$dest" || -L "$dest" ]]; then echo "已安装，直接打开现有应用。"; /usr/bin/open "$dest"; exit 0; fi
mkdir -p "$HOME/Applications"
work=$(mktemp -d "$HOME/Applications/.ClickGuardLite.XXXXXX")
trap 'rm -rf "$work"' EXIT
bundle="$work/ClickGuardLite.app"
mkdir -p "$bundle/Contents/MacOS"
cat > "$bundle/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.hoilbo.ClickGuardLite</string>
<key>CFBundleName</key><string>ClickGuardLite</string>
<key>CFBundleExecutable</key><string>HBGuardLite</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>2.2</string>
<key>LSUIElement</key><true/>
</dict></plist>
PLIST
/usr/bin/xcrun clang test.c -o "$work/test"
"$work/test"
/usr/bin/xcrun clang -fobjc-arc -O2 -framework Cocoa -framework ApplicationServices -framework CoreGraphics ClickGuardLite.m -o "$bundle/Contents/MacOS/HBGuardLite"
/usr/bin/codesign --force --sign - "$bundle"
/usr/bin/codesign --verify "$bundle"
mv "$bundle" "$dest"
echo "安装完成 $dest"
/usr/bin/open "$dest"
