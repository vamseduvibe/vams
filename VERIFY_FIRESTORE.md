# How to Verify Firestore User Documents

## Check if User Documents Were Created

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Select your project**: "eduvibe app"
3. **Click "Firestore Database"** in the left sidebar
4. **Click the "Data" tab** (should be the default)
5. **Look for a collection named "users"**
   - If you see it, click on it
   - You should see documents with User UIDs (like `EqyRbomltOhCBFegyZ6P2ndm1IB2`)
   - Each document should have fields like: `email`, `displayName`, `role`, `createdAt`, etc.

## If "users" collection doesn't exist or is empty:

This means the Firestore security rules are still blocking document creation.

### Solution: Update Firestore Rules

1. **Click "Rules" tab** in Firestore Database
2. **Copy and paste these rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection - Allow create if document ID matches user UID
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow all authenticated operations for other collections
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

3. **Click "Publish"**
4. **Wait 30 seconds**
5. **Try registering a NEW user** (don't use existing emails)
6. **Check Firestore Data tab again** - you should see the new user document

## Expected Result

After successful registration:
- ✅ User appears in **Authentication → Users** (this is working!)
- ✅ User document appears in **Firestore Database → Data → users collection** (this might be missing)

If both are present, registration is fully working! 🎉



