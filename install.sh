#!/bin/bash
# ClipboardHelper - Easy Installation Script

set -e

echo "🚀 Starting ClipboardHelper Installation..."

# Find repository root directory
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$DIR"

echo "📦 Compiling background service..."
./build_helper.sh > /dev/null 2>&1

if [ ! -d "ClipboardHelper.app" ]; then
    echo "❌ Build failed."
    exit 1
fi

echo "🔄 Starting helper service..."
killall ClipboardHelper 2>/dev/null || true
open "ClipboardHelper.app"

echo ""
echo "✅ Installation Completed!"
echo ""
echo "⚠️  IMPORTANT: If the system asks for accessibility permissions:"
echo "1. Click the 'Open System Settings' button in the popup window."
echo "2. Find ClipboardHelper in the list and enable its switch."
echo "3. If it is already active, turn it off and on again."
echo ""
echo "Afterwards, you can use the Auto-Paste feature in the Clipboard application."
