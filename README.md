# Clipboard Auto-Paste Helper

Due to App Store guidelines (App Sandbox), the main Clipboard application cannot simulate system-wide pasting (Cmd+V) directly. To bypass this limitation and provide a seamless user experience, we developed this "Helper" application.

## 🚀 Installation

1. Download the latest version **`ClipboardHelper.dmg`** and double-click to open it.
2. Install the `ClipboardHelper` application by dragging and dropping it onto the **Applications** folder shortcut in the window.
3. Open your Applications folder and double-click `ClipboardHelper` to run it.

### 🔒 Granting Permissions

Due to macOS security policies, the Helper application requires **Accessibility** permission in order to simulate keyboard shortcuts (Cmd+V) in the background.

1. When you run the application for the first time, a system permission dialog will appear. Click the **"Open System Settings"** button.
2. Find the `ClipboardHelper` application in the list and turn on its switch.
3. If `ClipboardHelper` is not in the list, you can add it manually by clicking the **`+`** button at the bottom of the list and selecting `/Applications/ClipboardHelper.app`.

## 🛠️ Troubleshooting

If auto-paste is not working even though you granted permission (for example, if you updated the application), macOS might have suspended the old permission. To resolve this:

1. Open Terminal and reset the permission:
   ```bash
   tccutil reset Accessibility fatih.baycu.ClipboardHelper
   ```
2. Go to System Settings > Privacy & Security > Accessibility.
3. Select `ClipboardHelper` from the list and click the **`-` (minus)** button to delete it.
4. Restart the `ClipboardHelper` application and grant permission from scratch.

## 🛠️ For Developers

### Preparing the DMG Installation Package

To compile the application, generate icons, and build a distribution-ready drag-and-drop DMG, run the `create_dmg.sh` script in the root directory:

```bash
./create_dmg.sh
```

This script automatically performs the following steps:
1. Generates icons in all standard sizes using the `ClipboardHelper.png` image and packages them into `ClipboardHelper.icns`.
2. Compiles the application as a Universal Binary (`arm64` & `x86_64`) with the compiled icon using `build_helper.sh`.
3. Mounts a temporary disk image, configures the background, window size, and icon positions using AppleScript, and exports the final `ClipboardHelper.dmg`.
