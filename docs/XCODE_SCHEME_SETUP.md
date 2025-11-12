# Xcode Scheme Configuration Guide

**Project:** Interlude iOS App  
**Date:** November 12, 2025  
**Purpose:** Configure Debug and Release build schemes

---

## Overview

Xcode schemes control how your app is built, run, tested, and archived. For App Store preparation, you need two schemes:

- **Debug:** Development mode with all dev tools visible
- **Release:** Production mode with optimized code and no dev tools

---

## Current Status

✅ **Code is already configured** with `#if DEBUG` flags  
🔧 **Xcode needs configuration** to use Release scheme for App Store builds

---

## Step-by-Step Setup

### Part 1: Understanding Current Setup

Your project already has schemes, but we need to verify they're configured correctly.

**Default Scheme:**
- When you click Play (▶) in Xcode, it uses the **Debug** configuration
- This is what you've been using - it includes all dev tools

**Release Scheme:**
- Used for App Store submissions
- Optimizes code for performance
- Excludes all `#if DEBUG` code
- Creates smaller, faster app

---

## Part 2: Verify/Edit Scheme Configuration

### Step 1: Open Scheme Editor

1. Open your project in Xcode
2. At the top of the window, you'll see the scheme dropdown (next to the Stop button)
3. It currently shows: **"Interlude"** > **[Your Device/Simulator]**
4. Click on **"Interlude"** (the scheme name)
5. Select **"Edit Scheme..."** from dropdown

### Step 2: Configure Debug Scheme

In the scheme editor that opens:

**Run Tab (Left Sidebar):**
1. Click **"Run"** in left sidebar
2. Look at **"Build Configuration"** dropdown
3. Should show: **Debug** ✓
4. This is correct for development!

**Other Settings to Verify:**
- **Info Tab:**
  - Executable: Interlude.app ✓
  - Debug Executable: Checked ✓
  
- **Options Tab:**
  - GPU Frame Capture: Enabled (for debugging)
  
- **Diagnostics Tab:**
  - Address Sanitizer: Optional (for memory debugging)
  - Thread Sanitizer: Optional (for concurrency debugging)

### Step 3: Review Build Configuration Settings

1. Click **"Build"** in left sidebar
2. Verify **"Interlude"** is checked for all columns:
   - Run ✓
   - Test ✓
   - Profile ✓
   - Analyze ✓
   - Archive ✓

**Close the scheme editor (click "Close")**

---

## Part 3: Build Configurations

### Understanding Build Configurations

Build configurations are different from schemes:
- **Debug:** No optimization, includes debug symbols, defines DEBUG flag
- **Release:** Full optimization, smaller size, no DEBUG flag

### View Build Configurations

1. Click on **project name** (Interlude) in navigator (top of file list)
2. Select **project** (blue icon) in main area
3. Click **"Info"** tab at top
4. Look for **"Configurations"** section

You should see:
- **Debug:** Used for development
- **Release:** Used for production

**These should already exist** - don't modify unless needed!

---

## Part 4: Building for Different Modes

### For Development (Debug Mode)

**What You've Been Using:**

1. Make sure scheme shows **"Interlude"**
2. Select a **Simulator** or **your iPhone** as destination
3. Click **Play (▶)** or press **Cmd+R**
4. App builds and runs with:
   - ✅ All dev tools visible
   - ✅ Settings panel accessible
   - ✅ Effects playground
   - ✅ Test notifications

**This automatically uses Debug configuration!**

### For App Store Testing (Release Mode)

**New Workflow for Testing Production Build:**

1. Connect a **real iPhone** (simulators are Debug-only for best testing)
2. Select your iPhone as destination
3. **Change to Release configuration:**
   - Click scheme dropdown (**"Interlude"**)
   - Select **"Edit Scheme..."**
   - Click **"Run"** in sidebar
   - Change **"Build Configuration"** dropdown to: **Release**
   - Click **"Close"**
   
4. Click **Play (▶)** or press **Cmd+R**
5. App builds and runs with:
   - ❌ No dev tools (settings hidden)
   - ✅ Clean production UI
   - ✅ Optimized performance
   - ✅ Exactly as users will see it

**Important:** Remember to switch back to Debug for daily development!

### For App Store Submission (Archive Mode)

**When Ready to Submit:**

1. Select destination: **"Any iOS Device (arm64)"** (not a specific device)
2. Make sure you're on **app-store** branch: `git checkout app-store`
3. Menu: **Product > Scheme > Interlude** (verify selected)
4. Menu: **Product > Archive**
5. Xcode builds using **Release configuration automatically**
6. Organizer window opens when complete
7. Follow steps in `APP_STORE_CHECKLIST.md`

---

## Part 5: Verification Guide

### How to Verify Debug Build

**Checklist:**
1. Build in Debug mode (default when pressing Play)
2. Run on device or simulator
3. Open app, tap info button (ℹ️)
4. **Verify you SEE:**
   - Settings button at bottom of info sheet
   - Ability to open settings panel
   - Developer tools accessible

**If you DON'T see dev tools in Debug build:**
- Clean build folder: **Product > Clean Build Folder** (Cmd+Shift+K)
- Rebuild and run

### How to Verify Release Build

**Checklist:**
1. Switch scheme to Release configuration (see above)
2. Build and run on **real device** (not simulator)
3. Open app, tap info button (ℹ️)
4. **Verify you DON'T SEE:**
   - ❌ Settings button should be GONE
   - ❌ No way to access settings panel
   - ❌ No dev tools

5. **Verify you DO SEE:**
   - ✅ Info button in top left
   - ✅ Audio button in top right
   - ✅ App info content
   - ✅ "Like the app?" rating button
   - ✅ "Have a suggestion?" button

**If dev tools still appear in Release build:**
- Verify scheme is set to Release (not Debug)
- Clean build folder
- Make sure code has `#if DEBUG` flags (we already added these)
- Rebuild completely

---

## Part 6: Quick Reference

### Daily Development Workflow
```
Branch: development
Scheme: Interlude
Configuration: Debug (default)
Destination: Any simulator or device
Run: Cmd+R
Result: All dev tools visible ✓
```

### Testing Production Build
```
Branch: app-store
Scheme: Interlude
Configuration: Release (change in Edit Scheme)
Destination: Real iPhone (recommended)
Run: Cmd+R
Result: Clean production UI ✓
```

### App Store Submission
```
Branch: app-store
Scheme: Interlude
Configuration: Release (automatic)
Destination: Any iOS Device (arm64)
Action: Product > Archive
Result: .ipa file ready for upload ✓
```

---

## Common Issues & Solutions

### Issue 1: Can't find "Edit Scheme"
**Solution:** Click the scheme name (Interlude) at top-left of Xcode window, near Play button

### Issue 2: Release build still shows dev tools
**Solution:** 
1. Verify scheme is set to Release configuration
2. Clean build folder (Cmd+Shift+K)
3. Delete app from device
4. Rebuild and reinstall

### Issue 3: Archive option is grayed out
**Solution:** 
1. Select "Any iOS Device (arm64)" as destination
2. Don't select a specific simulator or device
3. Make sure a scheme is selected

### Issue 4: Build fails with signing error
**Solution:**
1. Xcode > Preferences > Accounts
2. Verify Apple ID is signed in
3. Select your development team in project settings
4. Enable "Automatically manage signing"

### Issue 5: "Scheme not found" error
**Solution:**
1. Product > Scheme > Manage Schemes
2. Ensure "Interlude" scheme exists and is checked
3. If missing, create new scheme: Click "+" button

---

## Optimization Settings (Advanced)

These are already configured by Xcode, but for reference:

### Debug Configuration
```
Optimization Level: None [-O0]
Swift Optimization: -Onone
Generate Debug Symbols: Yes
Defines: DEBUG=1
Dead Code Stripping: No
```

### Release Configuration
```
Optimization Level: Fastest, Smallest [-Os]
Swift Optimization: -O
Generate Debug Symbols: Yes (for crash reports)
Defines: (none - no DEBUG flag)
Dead Code Stripping: Yes
```

---

## Testing Checklist Before Archive

Before creating archive for App Store:

- [ ] On **app-store** branch
- [ ] All changes committed
- [ ] Version number updated (if needed)
- [ ] Build number incremented (if resubmitting)
- [ ] Tested in **Release mode** on real device
- [ ] All features working
- [ ] No dev tools visible
- [ ] Clean build folder completed

---

## Visual Guide

### Where to Find Things in Xcode

```
┌─────────────────────────────────────────────────────┐
│ [<] [Scheme: Interlude ▼] [iPhone 15 Pro ▼] [▶] [■]│  ← Top Bar
│                                      └─Edit Scheme   │
└─────────────────────────────────────────────────────┘

Menu Bar:
Product
  ├─ Clean Build Folder (Cmd+Shift+K)
  ├─ Build (Cmd+B)
  ├─ Run (Cmd+R)
  ├─ Archive
  └─ Scheme
      └─ Edit Scheme...

Window
  └─ Organizer (view archives)
```

---

## Next Steps

1. **Open Xcode** with your Interlude project
2. **Follow Part 2** above to verify Debug scheme
3. **Try Release build** using Part 4 instructions
4. **Verify** using checklists in Part 5
5. **When ready**, proceed with App Store submission using `APP_STORE_CHECKLIST.md`

---

**Questions?**
- Check `BUILD_MANAGEMENT.md` for git workflow
- Check `APP_STORE_CHECKLIST.md` for submission steps
- Apple docs: https://developer.apple.com/documentation/xcode

---

**Last Updated:** November 12, 2025  
**Status:** Ready for use

