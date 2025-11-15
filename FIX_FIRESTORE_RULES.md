# Fix Firestore Permission Error - Step by Step

## The Problem
Users are created in Firebase Authentication ✅, but Firestore documents are NOT being created ❌ because of permission errors.

## Solution: Update Firestore Rules

### Step 1: Open Firebase Console
1. Go to: https://console.firebase.google.com
2. Select your project: **"eduvibe app"**

### Step 2: Navigate to Firestore Rules
1. In the left sidebar, click **"Firestore Database"**
2. Click the **"Rules"** tab at the top (next to "Data")

### Step 3: Delete ALL Existing Rules
1. Select ALL text in the rules editor (Ctrl+A or Cmd+A)
2. Delete it (press Delete or Backspace)
3. Make sure the editor is completely empty

### Step 4: Copy and Paste These Rules
Copy this ENTIRE block:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
    }
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Step 5: Publish the Rules
1. Click the blue **"Publish"** button at the top
2. Wait for the green success message: **"Published changes can take up to a minute to propagate"**
3. Wait 30-60 seconds for rules to propagate

### Step 6: Test Registration
1. Go back to your Flutter app
2. Try registering with a **NEW email** (not one you've used before)
3. Check the browser console (F12) - you should see "User document created successfully!"

### Step 7: Verify in Firestore
1. Go back to Firebase Console
2. Click **Firestore Database → Data** tab
3. Look for a collection named **"users"**
4. Click on it - you should see user documents with UIDs

## If Still Not Working

### Check Rule Syntax
- Make sure there are NO extra spaces or characters
- Make sure you copied the ENTIRE block including `rules_version = '2';`
- Make sure you clicked "Publish" (not just "Save")

### Temporary Open Rules (For Testing Only)
If the above doesn't work, use these OPEN rules temporarily to test:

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

**⚠️ WARNING:** These rules allow any authenticated user to read/write any document. Only use for testing!

## Expected Result
After updating rules:
- ✅ User created in Authentication
- ✅ User document created in Firestore `users` collection
- ✅ No permission errors in console



