# How to Get Web API Key for Firebase

## Quick Steps:

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Select your project**: "eduvibe app"
3. **Click the gear icon** (⚙️) next to "Project Overview" → **Project Settings**
4. **Scroll down** to "Your apps" section
5. **Find your Web app** (or click "Add app" → "Web" if you don't have one)
6. **Look for the config object** - it will show something like:

```javascript
const firebaseConfig = {
  apiKey: "AIzaSy...your-actual-key-here...",
  authDomain: "eduvibe-app.firebaseapp.com",
  projectId: "eduvibe-app",
  storageBucket: "eduvibe-app.appspot.com",
  messagingSenderId: "519711159889",
  appId: "1:519711159889:web:2569d099e0bfc04fce2a70"
};
```

7. **Copy the `apiKey`** value (the long string starting with "AIzaSy...")
8. **Replace `YOUR_WEB_API_KEY`** in `lib/firebase_options.dart` with this key

## Or Use FlutterFire CLI (Easier):

Run this command in your terminal:
```bash
cd eduvibe_app
dart pub global activate flutterfire_cli
flutterfire configure
```

This will automatically update your `firebase_options.dart` file with all the correct keys!



