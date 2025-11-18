# 🚀 Master App Store Submission Checklist

**App:** Interlude  
**Version:** 1.0.0 (Build 1)  
**Date:** November 18, 2025  
**Target:** TestFlight → App Store

---

## 📋 Complete Checklist

Use this as your single source of truth for the entire submission process.

---

## ✅ Phase 1: Preparation (COMPLETED)

- [x] **Git Repository**
  - [x] Code on `app-store` branch
  - [x] All changes committed and pushed
  - [x] Tagged as v1.0.0
  - [x] Working tree clean

- [x] **Xcode Configuration**
  - [x] Bundle ID: com.itsiddharth.Interlude
  - [x] Version: 1.0
  - [x] Build: 1
  - [x] Team: 93XAA6P4Q6
  - [x] Signing: Automatic
  - [x] iOS Target: 17.0 (lowered from 18.2)
  - [x] Release scheme configured

- [x] **App Assets**
  - [x] App icon (3 variants)
  - [x] Custom fonts (4 fonts)
  - [x] All images present
  - [x] Launch screen configured

- [x] **Firebase Setup**
  - [x] Firebase SDK integrated
  - [x] GoogleService-Info.plist added
  - [x] Anonymous auth configured
  - [x] Realtime Database set up
  - [x] Security rules deployed

- [x] **Documentation**
  - [x] APP_STORE_INFO.md (metadata ready)
  - [x] RELEASE_CONFIGURATION.md (configuration verified)
  - [x] XCODE_ARCHIVE_GUIDE.md (archiving instructions)
  - [x] APP_STORE_CONNECT_GUIDE.md (submission guide)
  - [x] GITHUB_PAGES_SETUP.md (privacy policy hosting)

---

## 🌐 Phase 2: Privacy Policy Hosting (ACTION REQUIRED)

**Location:** ~/Desktop/interlude-privacy-policy/

### Steps:

1. [ ] **Create GitHub repository**
   - Go to https://github.com/new
   - Name: `interlude-privacy-policy`
   - Public repository
   - Don't initialize with anything
   - Click "Create repository"

2. [ ] **Push to GitHub**
   ```bash
   cd ~/Desktop/interlude-privacy-policy
   git remote add origin https://github.com/it-siddharth/interlude-privacy-policy.git
   git push -u origin main
   ```

3. [ ] **Enable GitHub Pages**
   - Go to repo Settings → Pages
   - Source: main branch, / (root) folder
   - Save
   - Wait 2-3 minutes

4. [ ] **Verify privacy policy is live**
   - Visit: https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
   - Should load without errors
   - Test in multiple browsers

**Time estimate:** 5 minutes  
**Status:** 🟡 WAITING - Must complete before archiving

---

## 📱 Phase 3: Testing (ACTION REQUIRED)

### 3.1 Release Build Test

1. [ ] **Open Xcode**
   - Project: Interlude.xcodeproj
   - Branch: app-store (verify with `git branch`)

2. [ ] **Select Physical Device**
   - Connect iPhone via cable
   - Select device in Xcode toolbar
   - Trust computer on iPhone if needed

3. [ ] **Run Release Build**
   - Product → Run (Cmd + R)
   - Wait for app to install and launch

4. [ ] **Verify Production UI**
   - [ ] NO Settings button visible ❌
   - [ ] NO Effects Playground ❌
   - [ ] NO Test notification buttons ❌
   - [ ] Clean, user-facing UI only ✅

5. [ ] **Test Core Features**
   - [ ] Onboarding appears on first launch
   - [ ] Can enter username
   - [ ] Drawing works smoothly
   - [ ] Real-time sync functional (test with second device if possible)
   - [ ] Audio plays correctly
   - [ ] Haptic feedback works
   - [ ] Info sheet displays
   - [ ] Trails fade after 5 seconds
   - [ ] No crashes or freezes

6. [ ] **Test Edge Cases**
   - [ ] Kill and relaunch (no onboarding second time)
   - [ ] Airplane mode (shows "Reconnecting...")
   - [ ] Re-enable network (reconnects successfully)

**If any issues found:** STOP, fix bugs, commit, push, re-test  
**Time estimate:** 15-30 minutes  
**Status:** 🟡 WAITING - Must complete before archiving

---

## 📦 Phase 4: Archive & Upload (ACTION REQUIRED)

### 4.1 Prepare for Archive

1. [ ] **In Xcode**
   - Open Interlude.xcodeproj
   - Verify on `app-store` branch

2. [ ] **Select Destination**
   - Click device selector (toolbar)
   - Choose: "Any iOS Device (arm64)"

3. [ ] **Clean Build**
   - Product → Clean Build Folder (Cmd + Shift + K)
   - Wait for completion

### 4.2 Create Archive

4. [ ] **Archive**
   - Product → Archive
   - Wait 5-10 minutes for build
   - Organizer window opens automatically

### 4.3 Validate

5. [ ] **Validate Archive**
   - Select archive in Organizer
   - Click "Validate App"
   - Choose "App Store Connect"
   - Use automatic signing
   - Click "Validate"
   - Wait 2-5 minutes
   - Should show "Successfully validated"

### 4.4 Upload

6. [ ] **Distribute App**
   - Click "Distribute App"
   - Choose "App Store Connect"
   - Upload (not Export)
   - Upload symbols ✅
   - Automatic signing ✅
   - Click "Upload"
   - Wait 10-30 minutes for upload

7. [ ] **Wait for Processing Email**
   - Subject: "Your app build has finished processing"
   - Time: Usually 10-30 minutes after upload
   - Don't proceed until you get this email

**Time estimate:** 30-60 minutes total  
**Status:** 🟡 WAITING - Ready after Release build testing

---

## 🏪 Phase 5: App Store Connect (ACTION REQUIRED)

**URL:** https://appstoreconnect.apple.com

**Reference:** Use APP_STORE_INFO.md for all copy-paste content

### 5.1 Create App (if needed)

1. [ ] **New App**
   - My Apps → + → New App
   - iOS, Name: Interlude
   - Language: English (U.S.)
   - Bundle ID: com.itsiddharth.Interlude
   - SKU: INTERLUDE-001

### 5.2 App Information

2. [ ] **Basic Info**
   - Subtitle: "Meditative space for connection"
   - Primary Category: Health & Fitness (Meditation)
   - Secondary Category: Entertainment

3. [ ] **URLs**
   - Privacy Policy: https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
   - Support: mailto:mail@itsiddharth.com
   - Save

### 5.3 Pricing

4. [ ] **Set Pricing**
   - Price: Free
   - All regions: Selected
   - Save

### 5.4 App Privacy

5. [ ] **Privacy Questions**
   - Collects data: Yes
   - Add: User Content (not linked, not tracked, app functionality)
   - Add: Product Interaction (not linked, not tracked, app functionality)
   - Add: User ID (not linked, not tracked, app functionality)
   - Publish

### 5.5 App Store Page

6. [ ] **Screenshots**
   - Upload 3-10 screenshots (6.7" display, 1290x2796)
   - Order: Onboarding, Canvas, Drawing, Info, Multiple users

7. [ ] **Metadata** (copy from APP_STORE_INFO.md)
   - [ ] Promotional Text (170 chars)
   - [ ] Description (full description)
   - [ ] Keywords (100 chars)
   - [ ] Release Notes (what's new)
   - [ ] Copyright: © 2025 Siddharth Singh

8. [ ] **Build**
   - Click "+ Build"
   - Select: 1.0 (1)
   - Export Compliance: No
   - Done

9. [ ] **Age Rating**
   - Edit → Answer all questions as "None" or "No"
   - Result: 4+ ✅

### 5.6 App Review

10. [ ] **Contact Info**
    - Name: Siddharth Singh
    - Phone: [your number]
    - Email: mail@itsiddharth.com

11. [ ] **Notes for Reviewer** (copy from APP_STORE_INFO.md)
    - Testing instructions
    - Technical info
    - Anonymous auth explanation

12. [ ] **Version Release**
    - Choose: Automatically release

13. [ ] **IDFA**
    - Uses IDFA: No

### 5.7 Submit

14. [ ] **Final Review**
    - All sections have green checkmarks
    - No errors or warnings

15. [ ] **Submit for Review**
    - Click "Add for Review"
    - Click "Submit to App Review"
    - Confirm

**Time estimate:** 30-45 minutes  
**Status:** 🟡 WAITING - Ready after build is processed

---

## ⏳ Phase 6: Apple Review (AUTOMATIC)

**Nothing to do - just wait!**

- [ ] **Status: Waiting for Review** (1-3 days)
- [ ] **Status: In Review** (1-2 days)
- [ ] **Status: Ready for Sale** 🎉 or Rejected 😔

### If Approved:

- [x] **App goes live!**
- Download from App Store
- Share with friends and users
- Monitor reviews and analytics

### If Rejected:

- Read Resolution Center feedback
- Fix issues
- Resubmit (increment build number if code changes)

**Time estimate:** 2-5 days  
**Status:** 🟡 WAITING - Automatic after submission

---

## 📊 Progress Tracker

### Overall Status: 🟡 IN PROGRESS

| Phase | Status | Time Est. | Completed |
|-------|--------|-----------|-----------|
| 1. Preparation | ✅ Complete | - | ✅ |
| 2. Privacy Policy Hosting | 🟡 Pending | 5 min | ⬜ |
| 3. Release Build Testing | 🟡 Pending | 15-30 min | ⬜ |
| 4. Archive & Upload | 🟡 Pending | 30-60 min | ⬜ |
| 5. App Store Connect | 🟡 Pending | 30-45 min | ⬜ |
| 6. Apple Review | 🟡 Pending | 2-5 days | ⬜ |

**Total Active Time:** ~2-3 hours  
**Total Wait Time:** 2-5 days (Apple review)

---

## 🎯 Next Actions (In Order)

### Today - Right Now:

1. **Set up privacy policy hosting** (5 minutes)
   - Follow: ~/Desktop/interlude-privacy-policy/README.md
   - Create GitHub repo
   - Push and enable Pages
   - Verify URL works

2. **Test Release build** (15-30 minutes)
   - Follow: docs/XCODE_ARCHIVE_GUIDE.md
   - Open Xcode, run on device
   - Verify all functionality
   - Fix any bugs if found

3. **Create Archive** (30-60 minutes)
   - Follow: docs/XCODE_ARCHIVE_GUIDE.md
   - Archive → Validate → Upload
   - Wait for processing email

### After Processing Email:

4. **Configure App Store Connect** (30-45 minutes)
   - Follow: docs/APP_STORE_CONNECT_GUIDE.md
   - Fill all metadata
   - Add screenshots
   - Select build
   - Submit for review

### Then Wait:

5. **Monitor review status** (2-5 days)
   - Check App Store Connect daily
   - Respond if Apple contacts you
   - Celebrate when approved! 🎉

---

## 📚 Reference Documents

All guides are in: `/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude/docs/`

| Document | Purpose |
|----------|---------|
| **APP_STORE_INFO.md** | All metadata for copy-paste |
| **RELEASE_CONFIGURATION.md** | Configuration summary |
| **XCODE_ARCHIVE_GUIDE.md** | Testing and archiving steps |
| **APP_STORE_CONNECT_GUIDE.md** | Submission walkthrough |
| **GITHUB_PAGES_SETUP.md** | Privacy policy hosting |
| **MASTER_SUBMISSION_CHECKLIST.md** | This file |

---

## 🆘 Troubleshooting

### Archive Grayed Out
→ Select "Any iOS Device" as destination

### Validation Fails
→ Check signing in Xcode Settings → Accounts

### Upload Times Out
→ Check internet, try again, wait 30 minutes

### Build Never Processes
→ Wait up to 2 hours, contact Apple if still processing

### App Rejected
→ Read Resolution Center, fix issues, resubmit

---

## ✅ Final Pre-Flight Check

Before clicking "Submit for Review", verify:

- [ ] Privacy policy URL works
- [ ] All screenshots uploaded
- [ ] Description has no typos
- [ ] Keywords are relevant
- [ ] Support email is correct
- [ ] Age rating is 4+
- [ ] Build is selected
- [ ] Notes for reviewer are clear
- [ ] Export compliance answered
- [ ] IDFA declared as No

---

## 🎉 Success Checklist

When your app is approved:

- [ ] Download from App Store
- [ ] Test on multiple devices
- [ ] Share with friends
- [ ] Monitor analytics
- [ ] Respond to reviews
- [ ] Plan v1.1 features
- [ ] Celebrate! 🍾

---

## 📞 Support

**Questions during submission?**
- Apple Developer Support: https://developer.apple.com/contact/
- Developer Forums: https://developer.apple.com/forums/

**Technical issues with guides?**
- Review the specific guide documents
- Check Apple's official documentation
- Search Stack Overflow

---

**You've got this!** 💪

Everything is prepared. Just follow the checklist step-by-step.

**Estimated time to submit:** 2-3 hours (active time)  
**Estimated time to launch:** 2-5 days (including Apple review)

**Good luck!** 🚀


