#!/bin/bash
#
# build_helper.sh
# ClipboardHelper uygulamasını Universal (.app) olarak derleyen betik.
#

set -e

# Betiğin bulunduğu klasöre geç
cd "$(dirname "$0")"

echo "🧹 1. Eski derleme artıkları temizleniyor..."
rm -rf ClipboardHelper.app
rm -f helper_arm64 helper_x86_64

echo "🏗️ 2. Apple Silicon (arm64) mimarisi derleniyor..."
swiftc -sdk $(xcrun --show-sdk-path --sdk macosx) \
       -target arm64-apple-macosx14.0 \
       -O main.swift \
       -o helper_arm64

echo "🏗️ 3. Intel (x86_64) mimarisi derleniyor..."
swiftc -sdk $(xcrun --show-sdk-path --sdk macosx) \
       -target x86_64-apple-macosx14.0 \
       -O main.swift \
       -o helper_x86_64

echo "📦 4. Mimariler birleştiriliyor (Universal Binary)..."
mkdir -p ClipboardHelper.app/Contents/MacOS
lipo -create helper_arm64 helper_x86_64 -output ClipboardHelper.app/Contents/MacOS/ClipboardHelper

# Geçici mimari çıktılarını sil
rm helper_arm64 helper_x86_64

echo "📄 5. Info.plist yapılandırılıyor..."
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
</dict>
</plist>
EOF

# Çalıştırma izni ver
chmod +x ClipboardHelper.app/Contents/MacOS/ClipboardHelper

echo "🔑 6. Uygulama imzalanıyor (Ad-hoc codesign)..."
codesign --force --deep --sign - ClipboardHelper.app

echo "✨ BAŞARILI: ClipboardHelper.app (Universal Binary) başarıyla oluşturuldu!"
