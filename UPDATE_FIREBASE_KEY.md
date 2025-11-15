# How to Get Your Web API Key

## Quick Steps:

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Select your project**: "eduvibe-app"
3. **Click the gear icon** (⚙️) next to "Project Overview" → **Project Settings**
4. **Scroll down** to "Your apps" section
5. **Find your Web app** (it should show appId: `1:519711159889:web:2569d099e0bfc04fce2a70`)
6. **Click on the Web app** (or the `</>` icon)
7. **You'll see a config object** like this:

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

8. **Copy the `apiKey` value** (the long string starting with "AIzaSy...")
9. **Tell me the API key** and I'll update the file for you

## Or if you don't have a Web app:

1. In "Your apps" section, click **"Add app"** → **"Web"** (`</>` icon)
2. Register your app (name it "Web App" or similar)
3. Copy the `apiKey` from the config shown
4. Tell me the API key



