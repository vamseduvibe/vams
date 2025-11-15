# Student Module - Content Protection Features

## Restrictions Implemented

### 1. Screenshot Blocking
- **Location**: `lesson_player_screen.dart`
- **Implementation**: 
  - Screenshot blocking is enabled when lesson player loads
  - Screenshot blocking is disabled when leaving the lesson
  - Uses `ScreenshotService` which requires native implementation for mobile platforms
  - Web platforms cannot block screenshots (browser limitation)

### 2. Download Prevention
- **Location**: `lesson_player_screen.dart`
- **Implementation**:
  - Video player configured to prevent downloads
  - No download buttons in the UI
  - Video player controls are limited (no speed changing controls)
  - Content is streamed, not cached for offline access

## Parent View Features

### Accessible From:
1. **App Bar Button**: Family icon in Student Dashboard
2. **Navigation Drawer**: "Parent View" menu item

### Features:
- **Progress Tab**: View overall progress, completion rate, course progress
- **Payments Tab**: View payment status, renewal dates, payment history
- **Quiz Scores Tab**: View quiz performance, average scores, recent quiz results

### Switching Views:
- Parent View has a "Switch to Student View" button in the app bar
- Returns to Student Dashboard when clicked

## Notes

### Screenshot Blocking:
- Requires native platform implementation for Android/iOS
- For Android: Use `FLAG_SECURE` window flag
- For iOS: Use `UIScreen.main.isCaptured` to detect screen recording
- Web: Not possible due to browser security restrictions

### Download Prevention:
- Video player does not expose download functionality
- Content is served via secure streaming URLs
- No download buttons or file save options in the UI
- Consider using DRM (Digital Rights Management) for additional protection



