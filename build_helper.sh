#!/bin/bash
#
# build_helper.sh
# Script that compiles ClipboardHelper app as a Universal (.app) binary.
#

set -e

# Change to the script directory
cd "$(dirname "$0")"

echo "🧹 1. Cleaning old build artifacts..."
rm -rf ClipboardHelper.app
rm -f helper_arm64 helper_x86_64

echo "🏗️ 2. Compiling Apple Silicon (arm64) architecture..."
swiftc -sdk $(xcrun --show-sdk-path --sdk macosx) \
       -target arm64-apple-macosx14.0 \
       -O main.swift \
       -o helper_arm64

echo "🏗️ 3. Compiling Intel (x86_64) architecture..."
swiftc -sdk $(xcrun --show-sdk-path --sdk macosx) \
       -target x86_64-apple-macosx14.0 \
       -O main.swift \
       -o helper_x86_64

echo "📦 4. Merging architectures (Universal Binary)..."
mkdir -p ClipboardHelper.app/Contents/MacOS
lipo -create helper_arm64 helper_x86_64 -output ClipboardHelper.app/Contents/MacOS/ClipboardHelper

# Remove temporary architecture outputs
rm helper_arm64 helper_x86_64

echo "🎨 4.5. Creating application icon..."
if [ -f "ClipboardHelper.png" ]; then
    mkdir -p ClipboardHelper.iconset
    sips -z 16 16     ClipboardHelper.png --out ClipboardHelper.iconset/icon_16x16.png > /dev/null 2>&1
    sips -z 32 32     ClipboardHelper.png --out ClipboardHelper.iconset/icon_16x16@2x.png > /dev/null 2>&1
    sips -z 32 32     ClipboardHelper.png --out ClipboardHelper.iconset/icon_32x32.png > /dev/null 2>&1
    sips -z 64 64     ClipboardHelper.png --out ClipboardHelper.iconset/icon_32x32@2x.png > /dev/null 2>&1
    sips -z 128 128   ClipboardHelper.png --out ClipboardHelper.iconset/icon_128x128.png > /dev/null 2>&1
    sips -z 256 256   ClipboardHelper.png --out ClipboardHelper.iconset/icon_128x128@2x.png > /dev/null 2>&1
    sips -z 256 256   ClipboardHelper.png --out ClipboardHelper.iconset/icon_256x256.png > /dev/null 2>&1
    sips -z 512 512   ClipboardHelper.png --out ClipboardHelper.iconset/icon_256x256@2x.png > /dev/null 2>&1
    sips -z 512 512   ClipboardHelper.png --out ClipboardHelper.iconset/icon_512x512.png > /dev/null 2>&1
    sips -z 1024 1024 ClipboardHelper.png --out ClipboardHelper.iconset/icon_512x512@2x.png > /dev/null 2>&1
    
    iconutil -c icns ClipboardHelper.iconset
    rm -rf ClipboardHelper.iconset
    
    mkdir -p ClipboardHelper.app/Contents/Resources
    mv ClipboardHelper.icns ClipboardHelper.app/Contents/Resources/
else
    echo "⚠️ Warning: ClipboardHelper.png not found, default icon will be used."
fi

echo "📄 5. Configuring Info.plist..."
cat <<EOF > ClipboardHelper.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>ClipboardHelper</string>
    <key>CFBundleIdentifier</key>
    <string>fatih.baycu.ClipboardHelper</string>
    <key>CFBundleName</key>
    <string>ClipboardHelper</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>MACOSX_DEPLOYMENT_TARGET</key>
    <string>14.0</string>
    <key>CFBundleIconFile</key>
    <string>ClipboardHelper</string>
</dict>
</plist>
EOF

# Set executable permissions
chmod +x ClipboardHelper.app/Contents/MacOS/ClipboardHelper

echo "🔑 6. Signing application (Ad-hoc codesign)..."
codesign --force --deep --sign - ClipboardHelper.app

echo "✨ SUCCESS: ClipboardHelper.app (Universal Binary) successfully created!"
