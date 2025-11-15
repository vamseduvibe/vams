# Teacher Login Troubleshooting Guide

## ✅ What Was Fixed

1. **More Lenient Role Retrieval**: Now only requires the role (not email/displayName)
2. **Better Debugging**: Added extensive logging to track role storage/retrieval
3. **Role Selection Dialog**: Shows automatically if role is missing

## 🔍 How to Debug

### Step 1: Check Console Logs

When you login, look for these log messages:

**During Registration:**
```
✅ Stored user role in SharedPreferences: role=teacher, uid=YOUR_UID
   Keys stored: user_role_YOUR_UID, user_email_YOUR_UID, user_displayName_YOUR_UID
   Verification: Retrieved role = teacher
```

**During Login:**
```
🔍 SharedPreferences lookup for UID: YOUR_UID
   - Role: teacher
   - Email: your@email.com
   - DisplayName: Your Name
✅ Found role in SharedPreferences: teacher
✅ Navigating to dashboard for role: teacher
```

### Step 2: If Role is Missing

If you see:
```
❌ No role found in SharedPreferences for UID: YOUR_UID
```

**Solution**: The role selection dialog should appear automatically. Select "TEACHER" and click "Continue".

## 🧪 Test Steps

### Test 1: New Teacher Registration

1. **Uninstall the app** (to clear old SharedPreferences)
2. **Reinstall and register** as a new teacher:
   - Email: `teacher@test.com`
   - Password: `password123`
   - Name: `Test Teacher`
   - Role: **Select "Teacher"** from dropdown
3. **Check console** for: `✅ Stored user role in SharedPreferences: role=teacher`
4. **Login** with the same credentials
5. **Expected**: Should navigate to Teacher Dashboard

### Test 2: Existing Account (Role Missing)

1. **Login** with your existing teacher account
2. **If role selection dialog appears**:
   - Select "TEACHER"
   - Click "Continue"
3. **Expected**: Role saved and navigated to Teacher Dashboard

### Test 3: Manual Role Check

If you want to manually check what's stored:

1. Login to the app
2. Check console logs for your UID
3. Look for: `Available SharedPreferences keys: [...]`
4. Verify `user_role_YOUR_UID` exists

## 🐛 Common Issues

### Issue 1: "No role found" even after registration

**Cause**: Registration might have failed silently

**Solution**:
1. Check console during registration for errors
2. Try registering again with a different email
3. Make sure "Teacher" is selected in the role dropdown

### Issue 2: Role selection dialog doesn't appear

**Cause**: Navigation error or dialog blocked

**Solution**:
1. Check console for navigation errors
2. Try logging out and logging in again
3. Restart the app

### Issue 3: Still going to student dashboard

**Cause**: Role might be stored as "student" instead of "teacher"

**Solution**:
1. Logout
2. Login again - role selection dialog should appear
3. Select "TEACHER" explicitly
4. Click "Continue"

## 🔧 Manual Fix (Advanced)

If you need to manually set the role in code (for testing):

```dart
// In a debug screen or test code
final prefs = await SharedPreferences.getInstance();
await prefs.setString('user_role_YOUR_UID', 'teacher');
await prefs.setString('user_email_YOUR_UID', 'teacher@test.com');
await prefs.setString('user_displayName_YOUR_UID', 'Test Teacher');
```

Replace `YOUR_UID` with your actual Firebase Auth UID (check console logs).

## 📋 Registration Checklist

When registering as a teacher, ensure:

- ✅ Email is valid
- ✅ Password is at least 6 characters
- ✅ **Role dropdown shows "Teacher" selected** (IMPORTANT!)
- ✅ Registration completes without errors
- ✅ Console shows: `✅ Stored user role in SharedPreferences: role=teacher`

## 🎯 Expected Behavior

**After successful teacher registration:**
1. Registration completes
2. Redirected to login screen
3. Login with teacher credentials
4. **Navigates to Teacher Dashboard** ✅

**If role is missing:**
1. Login completes
2. Role selection dialog appears
3. Select "TEACHER"
4. Click "Continue"
5. **Navigates to Teacher Dashboard** ✅

## 📞 Still Not Working?

1. **Check all console logs** - look for error messages
2. **Try fresh registration** - uninstall app, reinstall, register new teacher
3. **Verify role dropdown** - make sure "Teacher" is actually selected during registration
4. **Check UID consistency** - ensure the UID in logs matches between registration and login

## 🔍 Debug Commands

Add this to your code temporarily to debug:

```dart
// In login_form.dart, after getting prefs
final allKeys = prefs.getKeys();
print('ALL SharedPreferences keys: $allKeys');
```

This will show all stored keys and help identify if the role is stored with a different key format.


