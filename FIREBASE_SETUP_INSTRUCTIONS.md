# Firebase Setup Instructions

## IMPORTANT: Complete These Steps Before Running the App

The backend implementation requires Firebase to be set up. Follow these steps:

### Step 1: Create Firebase Project (5 minutes)

1. Go to https://console.firebase.google.com/
2. Sign in with your Google account
3. Click "Add project" or "Create a project"
4. Enter project name: **Interlude**
5. Disable Google Analytics (optional, not needed)
6. Click "Create project"

### Step 2: Add iOS App (3 minutes)

1. In Firebase Console, click the **iOS icon** (⊕ Add app)
2. **Enter iOS bundle ID:**
   - Open Xcode → Select project → Target "Interlude" → General tab
   - Find "Bundle Identifier" (should look like: `com.yourname.Interlude`)
   - Copy and paste it into Firebase
3. App nickname: **Interlude** (optional)
4. Click "Register app"

### Step 3: Download Configuration File (CRITICAL)

1. **Download `GoogleService-Info.plist`** when prompted
2. **Drag the file into Xcode:**
   - Drop it in `Interlude/Interlude/` folder (same level as `InterludeApp.swift`)
   - ✅ Check "Copy items if needed"
   - ✅ Check target membership for "Interlude"
3. Click "Next" in Firebase Console (skip SDK installation, I'll handle it)

### Step 4: Enable Anonymous Authentication (2 minutes)

1. In Firebase Console sidebar, click **"Authentication"**
2. Click **"Get started"**
3. Go to **"Sign-in method"** tab
4. Click on **"Anonymous"**
5. Toggle **"Enable"** to ON
6. Click **"Save"**

### Step 5: Create Realtime Database (3 minutes)

1. In Firebase Console sidebar, click **"Realtime Database"**
2. Click **"Create Database"**
3. Select location closest to you (e.g., `us-central1`)
4. **Start in "test mode"** (we'll add security rules later)
5. Click **"Enable"**
6. Copy the database URL (looks like: `https://interlude-xxxxx.firebaseio.com`)

### Step 6: Add Firebase SDK to Xcode (I'll do this via code)

Once you've completed steps 1-5, let me know and I'll:
- Add Firebase SDK dependencies via Swift Package Manager
- Configure the app to use Firebase
- Deploy security rules

---

## What You Need to Share With Me

After completing the above steps, please:

1. ✅ Confirm you've added `GoogleService-Info.plist` to Xcode
2. ✅ Share your Firebase Realtime Database URL (optional but helpful)
3. ✅ Let me know you're ready to proceed

---

## Current Status

- ✅ Backend implementation code: **READY** (all managers created)
- ⏳ Firebase project setup: **WAITING FOR YOU**
- ⏳ Firebase SDK integration: **WAITING FOR YOUR CONFIRMATION**

Once you complete the setup above, the app will be fully functional with real-time collaborative drawing!

