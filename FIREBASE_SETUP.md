# Firebase Setup Guide for EduVibe App

## Quick Setup (Follow these steps to get backend working)

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project" or "Add project"
3. Enter project name: `eduvibe-app`
4. Enable Google Analytics (optional)
5. Click "Create project"

### 2. Enable Firebase Services
In your Firebase project console:

#### Authentication
1. Go to "Authentication" → "Sign-in method"
2. Enable "Email/Password"
3. Enable "Phone" (optional)
4. Click "Save"

#### Firestore Database
1. Go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select location closest to you
5. Click "Done"

#### Storage
1. Go to "Storage"
2. Click "Get started"
3. Choose "Start in test mode" (for development)
4. Select location closest to you
5. Click "Done"

### 3. Get Firebase Configuration
1. Go to Project Settings (gear icon)
2. Scroll down to "Your apps"
3. Click "Add app" → "Web"
4. Register app with name: "EduVibe Web App"
5. Copy the configuration object

### 4. Update Firebase Configuration
Replace the values in `lib/firebase_options.dart` with your actual Firebase config:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: "YOUR_ACTUAL_API_KEY",
  appId: "YOUR_ACTUAL_APP_ID",
  messagingSenderId: "YOUR_ACTUAL_SENDER_ID",
  projectId: "YOUR_ACTUAL_PROJECT_ID",
  authDomain: "YOUR_ACTUAL_AUTH_DOMAIN",
  storageBucket: "YOUR_ACTUAL_STORAGE_BUCKET",
  measurementId: "YOUR_ACTUAL_MEASUREMENT_ID",
);
```

### 5. Update Web Configuration
Replace the Firebase config in `web/index.html`:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_ACTUAL_API_KEY",
  authDomain: "YOUR_ACTUAL_AUTH_DOMAIN",
  projectId: "YOUR_ACTUAL_PROJECT_ID",
  storageBucket: "YOUR_ACTUAL_STORAGE_BUCKET",
  messagingSenderId: "YOUR_ACTUAL_SENDER_ID",
  appId: "YOUR_ACTUAL_APP_ID",
  measurementId: "YOUR_ACTUAL_MEASUREMENT_ID"
};
```

### 6. Test Backend Connection
1. Run the app: `flutter run -d chrome`
2. Try to register a new account
3. Check Firebase Console → Authentication → Users to see if user was created
4. Check Firestore Database to see if user document was created

## Troubleshooting

### If registration doesn't work:
1. Check browser console for errors
2. Verify Firebase configuration is correct
3. Make sure all Firebase services are enabled
4. Check if Firestore rules allow write access

### If you get "Firebase not initialized" error:
1. Make sure Firebase SDK is loaded in web/index.html
2. Check if firebase_options.dart has correct values
3. Restart the app after configuration changes

### If you get authentication errors:
1. Check if Email/Password authentication is enabled
2. Verify the Firebase project ID matches
3. Check if the API key is correct

## Current Status
- ✅ Firebase providers enabled in main.dart
- ✅ Registration form implemented
- ✅ Login form implemented
- ✅ Role-based navigation ready
- ⚠️ Need actual Firebase project configuration

## Next Steps
1. Create Firebase project following steps above
2. Update configuration files with real values
3. Test registration and login
4. Verify data is saved to Firestore

## Database Structure
The app will automatically create these collections:
- `users` - User profiles and roles
- `courses` - Course information
- `lessons` - Lesson content
- `quizzes` - Quiz questions and answers
- `enrollments` - Student course enrollments
- `devices` - Device registration for students
- `notifications` - User notifications

## Security Rules
For development, use test mode. For production, implement proper security rules in Firebase Console.


