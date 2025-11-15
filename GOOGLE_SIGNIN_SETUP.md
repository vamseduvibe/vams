# Google Sign-In Setup Guide

## The Error You're Seeing

The error `"ClientID not set. Either set it on a <meta name="google-signin-client_id" content="CLIENT_ID" /> tag, or pass clientId when initializing GoogleSignIn"` occurs because the Google OAuth client ID is not properly configured for web.

## How to Fix This

### Step 1: Get Your Google OAuth Client ID

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project: `eduvibe-app`
3. Navigate to **APIs & Services** > **Credentials**
4. Look for **OAuth 2.0 Client IDs**
5. Find the **Web application** client ID (it should look like: `519711159889-xxxxxxxxxx.apps.googleusercontent.com`)

### Step 2: Update the Web Configuration

Replace the placeholder in `web/index.html`:

```html
<!-- Current (needs to be updated) -->
<meta name="google-signin-client_id" content="519711159889-YOUR_ACTUAL_CLIENT_ID.apps.googleusercontent.com">

<!-- Replace with your actual client ID -->
<meta name="google-signin-client_id" content="519711159889-xxxxxxxxxx.apps.googleusercontent.com">
```

### Step 3: Add Authorized Origins (if needed)

In Google Cloud Console:
1. Go to **APIs & Services** > **Credentials**
2. Click on your Web OAuth 2.0 Client ID
3. Add these to **Authorized JavaScript origins**:
   - `http://localhost:61919`
   - `http://localhost:3000`
   - `https://yourdomain.com` (when you deploy)

### Step 4: Enable Google Sign-In API

1. Go to **APIs & Services** > **Library**
2. Search for "Google Sign-In API" or "Google+ API"
3. Click **Enable**

### Step 5: Alternative - Use Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `eduvibe-app`
3. Go to **Authentication** > **Sign-in method**
4. Enable **Google** sign-in provider
5. Copy the **Web SDK configuration**
6. Use the `clientId` from there

## Quick Test

After updating the client ID:

1. Restart your Flutter app: `flutter run -d chrome --web-port=61919`
2. Try clicking the Google Sign-In button
3. You should see the Google sign-in popup

## Troubleshooting

### If you still get errors:

1. **Check the console** for any JavaScript errors
2. **Verify the client ID** is correct (no typos)
3. **Clear browser cache** and try again
4. **Check Firebase project settings** match your configuration

### Common Issues:

- **Wrong client ID**: Make sure you're using the Web client ID, not Android/iOS
- **Domain not authorized**: Add your localhost and production domains
- **API not enabled**: Enable Google Sign-In API in Google Cloud Console

## For Production

When you deploy your app:

1. Add your production domain to authorized origins
2. Update the meta tag with the correct domain
3. Test on the production environment

## Current Status

✅ Google Sign-In package installed  
✅ Error handling improved  
✅ Web configuration template added  
❌ **Needs**: Actual Google OAuth Client ID  

**Next Step**: Get your Google OAuth Client ID from Google Cloud Console and update the meta tag in `web/index.html`.

