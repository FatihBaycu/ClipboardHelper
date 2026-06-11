#!/bin/bash
#
# create_dmg.sh
# Script that generates a custom background and drag-and-drop installer DMG disk image for ClipboardHelper.
#

set -e

# Change to the script directory
cd "$(dirname "$0")"

APP_NAME="ClipboardHelper"
DMG_NAME="ClipboardHelper.dmg"
TEMP_DMG="ClipboardHelper_temp.dmg"
VOLUME_NAME="ClipboardHelper Installer"
MOUNT_PATH="/Volumes/$VOLUME_NAME"
BACKGROUND_FILE="background.png"
BACKGROUND_SOURCE="Resources/installation_background.png"

echo "🧹 1. Cleaning old build artifacts..."
rm -f "$DMG_NAME"
rm -f "${TEMP_DMG}.sparseimage"

# Unmount previously stuck disk images (if any)
if [ -d "$MOUNT_PATH" ]; then
    echo "⚠️ Unmounting previously mounted disk image..."
    hdiutil detach "$MOUNT_PATH" -force || true
fi

echo "🏗️ 2. Compiling helper application..."
./build_helper.sh

# Check if the build was successful
if [ ! -d "$APP_NAME.app" ]; then
    echo "❌ Error: Compiled $APP_NAME.app not found!"
    exit 1
fi

echo "💾 3. Creating temporary writable disk image (Sparse Image)..."
hdiutil create -size 150m -fs HFS+ -volname "$VOLUME_NAME" -type SPARSE -ov "$TEMP_DMG"

echo "💿 4. Mounting disk image..."
hdiutil attach "${TEMP_DMG}.sparseimage"

# Ensure it is mounted
sleep 2
if [ ! -d "$MOUNT_PATH" ]; then
    echo "❌ Error: Failed to mount disk image!"
    exit 1
fi

echo "📦 5. Copying application, Applications shortcut, and background image..."
cp -R "$APP_NAME.app" "$MOUNT_PATH/"
ln -s /Applications "$MOUNT_PATH/Applications"

# Create background folder and copy image
mkdir -p "$MOUNT_PATH/.background"
if [ -f "$BACKGROUND_SOURCE" ]; then
    cp "$BACKGROUND_SOURCE" "$MOUNT_PATH/.background/$BACKGROUND_FILE"
else
    echo "⚠️ Warning: Background image ($BACKGROUND_SOURCE) not found!"
fi

# Explicitly ensure files are completely synchronized down to disk sector levels
sync

echo "🎨 6. Configuring DMG window style and background with AppleScript..."
osascript -e "
tell application \"Finder\"
    activate
    open POSIX file \"$MOUNT_PATH\" as alias
    
    # Give Finder a moment to open and establish the window
    delay 1
    
    set targetWindow to front Finder window
    set current view of targetWindow to icon view
    set toolbar visible of targetWindow to false
    set statusbar visible of targetWindow to false
    
    # Set bounds: {left, top, right, bottom} -> 608 width, 440 height
    set bounds of targetWindow to {400, 100, 400 + 608, 100 + 440}
    
    set theViewOptions to icon view options of targetWindow
    set icon size of theViewOptions to 110
    set arrangement of theViewOptions to not arranged
    
    # Assign the background picture cleanly using the precise disk paths
    set background picture of theViewOptions to file \"${VOLUME_NAME}:.background:${BACKGROUND_FILE}\"
    
    # Enforce icon coordinates inside the window frame context
    set position of item \"${APP_NAME}.app\" of targetWindow to {160, 220}
    set position of item \"Applications\" of targetWindow to {448, 220}
    
    # Critical step: Forces Finder to save the state into the .DS_Store file 
    update items of targetWindow
    delay 2
    
    close targetWindow
    delay 1
end tell
"

echo "🔒 7. Hiding background directory..."
chflags hidden "$MOUNT_PATH/.background"

# Give the OS a brief moment to finish writing filesystem file streams 
sync
sleep 2

echo "🔌 8. Unmounting disk image..."
hdiutil detach "$MOUNT_PATH"
sleep 2

echo "📦 9. Converting image to compressed, read-only distribution DMG..."
hdiutil convert "${TEMP_DMG}.sparseimage" -format UDZO -imagekey zlib-level=9 -o "$DMG_NAME"

echo "🧹 10. Cleaning up temporary sparse image files..."
rm -f "${TEMP_DMG}.sparseimage"

echo "✨ SUCCESS: Professionally styled '$DMG_NAME' successfully created in the root directory!"