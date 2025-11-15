# Firestore Security Rules Setup

## Quick Setup for Testing

To allow registration to work, you need to configure Firestore security rules. For development/testing, use these rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - allow authenticated users to read/write their own data
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
      allow delete: if request.auth != null && request.auth.uid == userId;
    }
    
    // Devices collection - allow authenticated users to manage their devices
    match /devices/{deviceId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null;
    }
    
    // Referrals collection - allow authenticated users to create referrals
    match /referrals/{referralId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
    }
    
    // Courses collection - public read, authenticated write
    match /courses/{courseId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    
    // Lessons collection - public read, authenticated write
    match /lessons/{lessonId} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

## Temporary Development Rules (⚠️ NOT FOR PRODUCTION)

For quick testing, you can use these permissive rules (ONLY for development):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## How to Apply Rules

1. Go to Firebase Console: https://console.firebase.google.com
2. Select your project
3. Go to **Firestore Database** → **Rules**
4. Paste the rules above
5. Click **Publish**

## Common Registration Errors

### "Permission denied" Error
- **Cause**: Firestore security rules are blocking writes
- **Solution**: Apply the security rules above

### "Network error" Error
- **Cause**: Internet connection or Firebase configuration
- **Solution**: Check internet connection and Firebase API keys in `firebase_options.dart`

### "Email already in use" Error
- **Cause**: User already exists with that email
- **Solution**: Use a different email or login instead

## Testing Registration

After applying the rules:
1. Try registering with a new email
2. Check Firebase Console → Authentication → Users to see if user was created
3. Check Firestore → users collection to see if user document was created



