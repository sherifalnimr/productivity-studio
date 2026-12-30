set -e
dir="work/stage/Productivity Studio.app"
mkdir -p "$dir/Contents/MacOS"
cat > "$dir/Contents/Info.plist" <<'PL'
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Studio</string>
<key>CFBundleName</key><string>Productivity Studio</string>
<key>CFBundleIdentifier</key><string>local.productivity.studio</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
</dict></plist>
PL
swiftc -target arm64-apple-macos13 -module-cache-path work/cache work/main.swift -o "$dir/Contents/MacOS/Studio"
codesign -s - --force "$dir"
