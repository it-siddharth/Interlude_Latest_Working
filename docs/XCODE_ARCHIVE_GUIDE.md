# 📦 Xcode Archive & Upload Guide

**Last Updated:** November 18, 2025  
**Version:** 1.0.0 (Build 1)

---

## ✅ Prerequisites

Before you start, make sure:
- [x] Privacy policy is live at: https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
- [x] You're on the `app-store` branch
- [x] Latest code is pushed to GitHub
- [x] Xcode is open
- [x] You have a valid Apple Developer account

---

## 🧪 Step 1: Test Release Build (CRITICAL)

Before archiving, you MUST test the Release build to ensure dev tools are hidden.

### 1.1 Select Physical Device
In Xcode toolbar:
- Click the device selector (next to the Run button)
- Choose your **physical iPhone** (not simulator)
- If no device is listed:
  - Connect iPhone via cable
  - Trust computer on iPhone
  - Wait for Xcode to recognize it

### 1.2 Build in Release Mode
The scheme is already configured for Release mode, so just:

```
Product → Run (Cmd + R)
```

Or click the **Play button** in Xcode toolbar.

### 1.3 Test Checklist

Wait for the app to install and launch on your device, then verify:

**Production UI (Should NOT see these):**
- [ ] NO Settings button in info sheet ❌
- [ ] NO Effects Playground accessible ❌
- [ ] NO Test notification buttons ❌
- [ ] NO developer tools visible ❌

**Core Features (Should work perfectly):**
- [ ] Onboarding appears on first launch ✅
- [ ] Can enter username ✅
- [ ] Drawing on canvas works smoothly ✅
- [ ] Real-time sync working (test with second device if possible) ✅
- [ ] Audio plays when enabled ✅
- [ ] Info sheet opens and displays correctly ✅
- [ ] Haptic feedback on collision ✅
- [ ] Trails fade after 5 seconds ✅
- [ ] Connection status shows correctly ✅

**Edge Cases:**
- [ ] Kill app and relaunch (no onboarding, goes straight to home) ✅
- [ ] No network → Shows "Reconnecting..." ✅
- [ ] Enable network → Reconnects successfully ✅
- [ ] App doesn't crash or freeze ✅

### 1.4 Fix Issues

If you find ANY problems:
1. **Stop here** - don't archive yet
2. Fix the issues in your code
3. Commit and push changes
4. Re-test Release build
5. Only proceed when everything works perfectly

---

## 🏗️ Step 2: Prepare for Archive

### 2.1 Select Destination
In Xcode toolbar (top left), click device selector and choose:
- **"Any iOS Device (arm64)"**  
  or
- **"Any iOS Device"**

⚠️ **Important:** Must say "Any iOS Device", NOT a specific device or simulator

### 2.2 Clean Build Folder
This ensures a fresh build without cached artifacts:

```
Product → Clean Build Folder (Cmd + Shift + K)
```

Wait for it to complete (a few seconds).

---

## 📦 Step 3: Create Archive

### 3.1 Start Archive Process
```
Product → Archive
```

⚠️ **Note:** There's no keyboard shortcut for Archive.

### 3.2 Wait for Build

The archiving process will:
1. Compile all Swift files (~2-5 minutes)
2. Link frameworks
3. Copy resources
4. Generate symbols
5. Create archive

**Progress indicators:**
- Top toolbar shows build progress
- Status at top shows "Archiving Interlude..."
- Xcode may be unresponsive - this is normal

**Estimated time:** 5-10 minutes depending on your Mac

### 3.3 Archive Complete

When done:
- ✅ **Organizer window** opens automatically
- ✅ Your archive appears in the list
- ✅ Shows: Interlude, Version 1.0 (1), Date & Time

If archive fails:
- Check error messages in the Issue Navigator (left sidebar)
- Common issues:
  - Signing problems → Fix in Signing & Capabilities
  - Missing files → Check target membership
  - Code errors → Fix and retry

---

## ✅ Step 4: Validate Archive

Before uploading, validate to catch issues early.

### 4.1 In Organizer Window

1. **Select your archive** (click on it)
2. **Right side panel** appears
3. Click **"Validate App"** button (blue button on right)

### 4.2 Validation Options

**Distribution Method:**
- Select: **"App Store Connect"**
- Click **"Next"**

**Distribution Options:**
- ✅ Upload your app's symbols (recommended)
- ✅ Manage Version and Build Number (usually checked)
- Click **"Next"**

**Signing:**
- Select: **"Automatically manage signing"**
- Click **"Next"**

**Review:**
- Check the summary
- Click **"Validate"**

### 4.3 Wait for Validation

This takes 2-5 minutes. Xcode will:
- Upload archive to Apple servers
- Run automated checks
- Verify signing and entitlements
- Check for common issues

### 4.4 Validation Results

✅ **Success:**
- Shows: "Interlude has been successfully validated"
- Click **"Done"**
- Proceed to Step 5

❌ **Errors:**
Common validation errors and fixes:

**Missing Compliance:**
- Just a warning - you'll answer this in App Store Connect
- Can proceed

**Signing Issues:**
- Go to Xcode → Settings → Accounts
- Select your Apple ID
- Click "Download Manual Profiles"
- Try validating again

**Missing Entitlements:**
- Check Signing & Capabilities tab
- Ensure Push Notifications is enabled

**Other Errors:**
- Google the specific error message
- Check Apple Developer Forums
- Most issues are signing-related

---

## ⬆️ Step 5: Upload to App Store Connect

Now that validation passed, upload the archive.

### 5.1 Distribute App

In Organizer window:
1. Select your archive (same one you just validated)
2. Click **"Distribute App"** button

### 5.2 Distribution Options

**Method:**
- Select: **"App Store Connect"**
- Click **"Next"**

**Upload:**
- Select: **"Upload"** (not "Export")
- Click **"Next"**

**Options:**
- ✅ Upload your app's symbols (for crash reports)
- ✅ Manage Version and Build Number
- Click **"Next"**

**Signing:**
- Select: **"Automatically manage signing"**
- Click **"Next"**

**Review:**
- Review the summary
- Click **"Upload"**

### 5.3 Upload Progress

This takes **10-30 minutes** depending on:
- Your internet speed
- App size (Interlude is ~50-100 MB)
- Apple server load

**What happens:**
- Xcode compresses the archive
- Uploads to App Store Connect
- Progress bar shows upload status
- Don't close Xcode or sleep your Mac

### 5.4 Upload Complete

✅ When done:
- Shows: "Upload Successful"
- Message: "Your app has been uploaded to App Store Connect"
- Click **"Done"**

⚠️ **Important:** The build is not immediately available!

**Processing time:** 10-30 minutes
- Apple needs to process your build
- You'll receive an email when ready
- Subject: "Your app build has finished processing"

---

## 📧 Step 6: Wait for Processing Email

### What to Expect

After upload, Apple processes your build:

1. **Immediately:** Upload successful message in Xcode
2. **Within 5 minutes:** Email: "Your submission was successfully uploaded"
3. **10-30 minutes later:** Email: "Your app build has finished processing"

Only after the **second email** can you proceed with submission.

### While Waiting

Use this time to:
- [ ] Prepare screenshots (if not done already)
- [ ] Review APP_STORE_INFO.md for copy-paste content
- [ ] Double-check privacy policy is live
- [ ] Take a break - you've done great so far! ☕

### Check Processing Status

You can also check manually:
1. Go to https://appstoreconnect.apple.com
2. My Apps → Interlude
3. TestFlight tab (not App Store tab yet)
4. Look for your build: 1.0 (1)
5. Status shows:
   - 🟡 "Processing" → Still working
   - 🟢 "Ready to Submit" → You can proceed!

---

## 🎉 Success!

Once you get the "finished processing" email:

✅ Your app is uploaded and ready
✅ Build is available in App Store Connect
✅ You can select it for submission

**Next step:** Configure App Store Connect metadata (see APP_STORE_CONNECT_GUIDE.md)

---

## 🐛 Troubleshooting

### Archive Menu is Grayed Out

**Cause:** Wrong destination selected  
**Fix:** Select "Any iOS Device" in toolbar

### Archive Fails with Code Signing Error

**Cause:** Invalid provisioning profile or certificate  
**Fix:**
1. Xcode → Settings → Accounts
2. Select your team
3. Click "Download Manual Profiles"
4. Try again

### "No signing certificate found"

**Cause:** Need to create/download certificates  
**Fix:**
1. Go to https://developer.apple.com/account
2. Certificates, Identifiers & Profiles
3. Follow instructions to create certificate
4. Or enable "Automatically manage signing"

### Upload Fails

**Cause:** Network issue or server problem  
**Fix:**
1. Try again (sometimes Apple servers are slow)
2. Check your internet connection
3. Try on different network
4. Wait 30 minutes and retry

### Build Never Finishes Processing

**Cause:** Rare Apple server issue  
**Fix:**
1. Wait up to 2 hours
2. If still processing, contact Apple Developer Support
3. Or create a new archive and upload again

---

## 📋 Quick Reference

**Before Archive:**
- [ ] Test Release build on device
- [ ] Verify dev tools hidden
- [ ] Select "Any iOS Device"
- [ ] Clean build folder

**Archive Process:**
1. Product → Archive (5-10 min)
2. Validate App (2-5 min)
3. Distribute App → Upload (10-30 min)
4. Wait for processing email (10-30 min)

**Total Time:** ~30-60 minutes from archive to ready

---

## 🎯 Next Steps

After your build is processed:

1. **Configure App Store Connect** (see APP_STORE_CONNECT_GUIDE.md)
2. **Submit for review**
3. **Wait 2-5 days for Apple review**
4. **Launch!** 🚀

---

**Questions?** Check the Troubleshooting section or Apple's documentation.

**Ready?** Let's archive! 📦


