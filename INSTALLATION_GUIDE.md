# Installation Guide - Fix INSTALL_FAILED_USER_RESTRICTED Error

## Problem
The APK builds successfully but installation fails with:
```
[INSTALL_FAILED_USER_RESTRICTED: Install canceled by user]
```

## Solution Options

### Option 1: Enable Installation on Device (Recommended)

**Step 1: Enable Developer Options**
1. Go to **Settings** → **About Phone**
2. Tap **Build Number** 7 times until you see "You are now a developer!"

**Step 2: Enable USB Installation**
1. Go to **Settings** → **Developer Options**
2. Enable these options:
   - ✅ **USB Debugging**
   - ✅ **Install via USB** (if available)
   - ✅ **USB Debugging (Security settings)** (if available)
   - ✅ **Verify apps over USB** (turn OFF if it blocks installation)

**Step 3: Check for Popups**
- When installing, watch your device screen
- Approve any popup asking "Allow installation from this source?"
- Tap **Allow** or **Install** when prompted

**Step 4: Try Again**
```bash
flutter run -d rgxgive6tk9lxgpz
```

---

### Option 2: Manual APK Installation

**Step 1: Locate the APK**
The APK is already built at:
```
build\app\outputs\flutter-apk\app-debug.apk
```

**Step 2: Transfer to Device**
- **Method A**: Copy the APK file to your device via USB
- **Method B**: Email the APK to yourself and download on device
- **Method C**: Use cloud storage (Google Drive, Dropbox, etc.)

**Step 3: Install on Device**
1. On your device, open **Files** or **Downloads** app
2. Find the `app-debug.apk` file
3. Tap on it to install
4. If prompted, enable **"Install from Unknown Sources"**
5. Tap **Install**

**Step 4: Enable Unknown Sources (if needed)**
- Go to **Settings** → **Security** → **Unknown Sources**
- Enable it for your file manager app

---

### Option 3: Use ADB Install Directly

**Step 1: Find Flutter's ADB**
Flutter includes ADB. Find it in:
```
C:\Users\<YourUsername>\AppData\Local\Android\Sdk\platform-tools\adb.exe
```

**Step 2: Install via ADB**
```bash
# Navigate to platform-tools directory
cd C:\Users\<YourUsername>\AppData\Local\Android\Sdk\platform-tools

# Install the APK
adb install "C:\Users\amrit\Desktop\office\eduvibe_app\build\app\outputs\flutter-apk\app-debug.apk"

# Or with reinstall flag (if app already exists)
adb install -r "C:\Users\amrit\Desktop\office\eduvibe_app\build\app\outputs\flutter-apk\app-debug.apk"
```

---

### Option 4: Uninstall Previous Version First

If the app was installed before, try uninstalling it first:

```bash
# Using Flutter
flutter clean
flutter pub get

# Then try installing again
flutter run -d rgxgive6tk9lxgpz
```

Or manually uninstall from device:
1. Go to **Settings** → **Apps**
2. Find **eduvibe_app** or **EduVibe App**
3. Tap **Uninstall**
4. Try installing again

---

## Quick Fix Checklist

✅ Developer Options enabled
✅ USB Debugging enabled
✅ Installation popups approved on device
✅ Unknown Sources enabled (for manual install)
✅ Device has enough storage space
✅ Previous version uninstalled (if exists)
✅ USB cable properly connected

---

## Still Having Issues?

1. **Check Device Storage**: Ensure you have at least 100MB free space
2. **Restart Device**: Sometimes helps clear permission issues
3. **Try Different USB Cable**: Some cables only support charging
4. **Check USB Connection**: Ensure "File Transfer" mode is selected
5. **Reboot Computer**: Sometimes ADB connections get stuck

---

## Success Indicators

When installation succeeds, you should see:
```
✓ Built build\app\outputs\flutter-apk\app-debug.apk
Installing build\app\outputs\flutter-apk\app-debug.apk...   5.2s
✓ Successfully installed app on device
Launching lib\main.dart on 22041219PI in debug mode...
```

The app will then launch automatically on your device!


