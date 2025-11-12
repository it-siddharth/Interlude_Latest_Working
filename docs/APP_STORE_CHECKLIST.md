# App Store Submission Checklist

**Project:** Interlude iOS App  
**Date Created:** November 12, 2025  
**Status:** Ready for Testing

---

## Pre-Flight Checklist

### ✅ Code Preparation (COMPLETED)
- [x] Git branches set up (`main` for production, `development` for experiments)
- [x] Dev tools wrapped in `#if DEBUG` flags
- [x] Settings panel hidden in Release builds
- [x] Effects playground hidden in Release builds
- [x] Test notification buttons hidden in Release builds
- [x] All changes committed to both branches

### 🔧 Xcode Configuration

#### Build Settings
- [ ] **Scheme Configuration:**
  - [ ] Debug scheme configured (for development)
  - [ ] Release scheme configured (for App Store)
  - [ ] Verify Release uses optimization level `-O`
  
#### Project Settings
- [ ] **Bundle Identifier:** Set correctly (e.g., `com.yourname.interlude`)
- [ ] **Version Number:** Set to `1.0` (or your chosen version)
- [ ] **Build Number:** Set to `1` (increment for each submission)
- [ ] **Team & Signing:**
  - [ ] Development team selected
  - [ ] Automatic signing enabled (or manual certificates configured)
  - [ ] Provisioning profile valid
  
#### App Icons & Assets
- [ ] **App Icon:**
  - [ ] All required sizes included in Assets.xcassets
  - [ ] Icon meets Apple guidelines (no transparency, no text)
- [ ] **Launch Screen:**
  - [ ] Launch screen configured
  - [ ] Tested on multiple device sizes
  
#### Capabilities & Permissions
- [ ] **Notifications:**
  - [ ] Push notification capability enabled (if using)
  - [ ] Permission request description added to Info.plist
- [ ] **Network:**
  - [ ] Firebase configured correctly
  - [ ] GoogleService-Info.plist included
  
#### Build Target
- [ ] **iOS Deployment Target:** Set to minimum iOS version (e.g., iOS 17.0)
- [ ] **Supported Devices:** iPhone only (or iPad if supporting)
- [ ] **Orientation:** Portrait only (or landscape if needed)

---

## Testing Phase

### Debug Build Testing (Development Branch)
- [ ] **Switch to development branch:** `git checkout development`
- [ ] **Build in Debug mode** from Xcode
- [ ] **Verify all dev tools visible:**
  - [ ] Settings button appears in info sheet
  - [ ] Effects playground accessible
  - [ ] Test notification button works
  - [ ] Onboarding reset functional
- [ ] **Test core features:**
  - [ ] Onboarding flow complete
  - [ ] Drawing canvas responsive
  - [ ] Real-time sync working
  - [ ] Audio plays correctly
  - [ ] Particle bursts on collision
  - [ ] Info sheet displays properly
  
### Release Build Testing (Main Branch)
- [ ] **Switch to main branch:** `git checkout main`
- [ ] **Change Xcode scheme to Release**
- [ ] **Build on real device** (not simulator)
- [ ] **Verify clean production UI:**
  - [ ] NO settings button in info sheet
  - [ ] NO effects playground
  - [ ] NO test notification buttons
  - [ ] Info button PRESENT
  - [ ] Audio toggle PRESENT
- [ ] **Test core features:**
  - [ ] Onboarding appears on first launch
  - [ ] Drawing works smoothly
  - [ ] Real-time sync functional
  - [ ] Audio quality good
  - [ ] Collision detection working
  - [ ] App Store review prompt working (if triggered)
- [ ] **Test edge cases:**
  - [ ] Kill app and relaunch (no onboarding)
  - [ ] Delete and reinstall (onboarding appears)
  - [ ] Background/foreground transitions
  - [ ] Low battery mode
  - [ ] Airplane mode / no network
  
### Performance Testing
- [ ] **Memory usage:** Check for leaks in Instruments
- [ ] **CPU usage:** Should be reasonable during drawing
- [ ] **Battery drain:** Test extended session
- [ ] **Network usage:** Firebase sync efficient
- [ ] **App size:** Check final IPA size is reasonable

---

## App Store Connect Preparation

### Account Setup
- [ ] **Apple Developer Account:**
  - [ ] Active membership ($99/year)
  - [ ] Certificates valid
  - [ ] Devices registered (if using device-specific provisioning)
  
### App Store Connect Configuration
- [ ] **Create App Record:**
  - [ ] Log in to https://appstoreconnect.apple.com
  - [ ] Click "My Apps" > "+" > "New App"
  - [ ] Fill in basic info (name, bundle ID, SKU, primary language)
  
### App Information
- [ ] **App Name:** "Interlude" (or your chosen name)
- [ ] **Subtitle:** Short description (30 characters max)
- [ ] **Category:** Primary (e.g., Art & Design, Social Networking)
- [ ] **Category:** Secondary (optional)
- [ ] **Content Rights:** Declare if contains third-party content
- [ ] **Age Rating:** Complete questionnaire (likely 4+)

### Pricing & Availability
- [ ] **Price:** Free (or set price)
- [ ] **Availability:** Select countries/regions
- [ ] **Release Date:** Automatic or manual after approval

### Privacy Information (IMPORTANT)
- [ ] **Privacy Policy URL:** 
  - [ ] Create privacy policy (required if collecting data)
  - [ ] Host on accessible URL
  - [ ] Add to App Store Connect
- [ ] **Data Collection:**
  - [ ] Declare what data is collected (if any)
  - [ ] Firebase: Anonymous authentication (declare if used)
  - [ ] Location: Not collecting
  - [ ] Contact info: Not collecting
  - [ ] User content: Drawing data (temporary, not stored)

### App Description & Metadata
- [ ] **Description:** Write compelling app description
  - Explain what Interlude does
  - Highlight unique features (anonymous presence, meditative)
  - Mention no data is saved
  
- [ ] **Keywords:** Choose relevant search keywords (max 100 characters)
  - Examples: meditation, mindfulness, drawing, art, presence, connection
  
- [ ] **Promotional Text:** Update without review (170 characters)
  
- [ ] **Support URL:** Link to support page or contact
  
- [ ] **Marketing URL:** (optional) Link to landing page

### Screenshots & Previews
- [ ] **iPhone Screenshots:**
  - [ ] 6.7" display (iPhone 15 Pro Max) - Required
  - [ ] 6.5" display (iPhone 11 Pro Max) - Recommended
  - [ ] 5.5" display (iPhone 8 Plus) - Optional
  - At least 3-10 screenshots showing:
    - [ ] Onboarding experience
    - [ ] Drawing canvas with trails
    - [ ] Collision particle effects
    - [ ] Info sheet
    - [ ] "You are here" main screen
    
- [ ] **App Preview Video:** (optional but recommended)
  - [ ] 15-30 second video showing app in action
  - [ ] Portrait orientation
  - [ ] Show drawing, collision effects, meditative UI

### What to Provide to App Review
- [ ] **App Review Information:**
  - [ ] Contact info (name, phone, email)
  - [ ] Demo account (if login required) - N/A for anonymous auth
  - [ ] Notes: Explain app requires real-time connection, best tested with multiple devices
  
- [ ] **Version Information:**
  - [ ] Copyright: Your name or company © 2025
  - [ ] Release notes: "Initial release" (or version details)

---

## Building for Release

### Pre-Archive Checks
- [ ] **On main branch:** `git status` confirms
- [ ] **Clean build folder:** Xcode > Product > Clean Build Folder
- [ ] **Release scheme selected**
- [ ] **Generic iOS Device** (or "Any iOS Device") selected as destination

### Archive Process
1. [ ] **Create Archive:**
   - [ ] Xcode > Product > Archive
   - [ ] Wait for build to complete
   - [ ] Organizer window opens automatically
   
2. [ ] **Validate Archive:**
   - [ ] In Organizer, select your archive
   - [ ] Click "Validate App"
   - [ ] Choose App Store Connect validation
   - [ ] Fix any errors/warnings
   
3. [ ] **Distribute Archive:**
   - [ ] Click "Distribute App"
   - [ ] Choose "App Store Connect"
   - [ ] Select upload options:
     - [ ] Include bitcode: Yes (if applicable)
     - [ ] Upload symbols: Yes (for crash reports)
     - [ ] Manage version and build: Automatically
   - [ ] Sign with automatic signing
   - [ ] Review summary and upload
   
4. [ ] **Wait for Processing:**
   - [ ] Build appears in App Store Connect after 10-30 minutes
   - [ ] Email notification when ready

### Post-Upload
- [ ] **Tag Release in Git:**
  ```bash
  git tag -a v1.0.0 -m "App Store release v1.0.0"
  git push origin v1.0.0
  ```
  
- [ ] **Switch back to development:**
  ```bash
  git checkout development
  ```

---

## Submission to App Review

### Final Steps in App Store Connect
- [ ] **Select Build:**
  - [ ] Go to "App Store" tab
  - [ ] Under "Build", click "+" to select uploaded build
  - [ ] Choose the build you just uploaded
  
- [ ] **Export Compliance:**
  - [ ] Answer encryption questions (usually "No" for basic apps)
  
- [ ] **Advertising Identifier (IDFA):**
  - [ ] Select "No" if not using ads/tracking
  
- [ ] **Review Information:**
  - [ ] Add any special instructions for reviewers
  - [ ] Mention app requires network connection
  - [ ] Explain that presence system needs multiple users
  
- [ ] **Submit for Review:**
  - [ ] Click "Add for Review"
  - [ ] Review all information
  - [ ] Click "Submit to App Review"

### Review Timeline
- [ ] **Waiting for Review:** Usually 1-3 days
- [ ] **In Review:** Usually 1-2 days
- [ ] **Approved:** App goes live or scheduled release
- [ ] **Rejected:** Address issues and resubmit

---

## Common Rejection Reasons & Solutions

### 1. Missing Privacy Policy
**Issue:** App collects data but no privacy policy provided  
**Solution:** Create privacy policy, host on public URL, add to App Store Connect

### 2. Incomplete Information
**Issue:** App description unclear or missing features  
**Solution:** Update description to clearly explain all app functionality

### 3. Crashes or Bugs
**Issue:** App crashes during review  
**Solution:** Test thoroughly on physical device, fix bugs, resubmit

### 4. Design Issues
**Issue:** UI not polished or confusing  
**Solution:** Refine onboarding, ensure all text is readable, fix any visual glitches

### 5. Misleading Metadata
**Issue:** Screenshots don't match app functionality  
**Solution:** Ensure screenshots accurately represent current app version

### 6. Network Issues
**Issue:** App requires internet but doesn't handle offline gracefully  
**Solution:** Show clear message when network unavailable

---

## Post-Approval Checklist

### Launch Day
- [ ] **App Goes Live:**
  - [ ] Receive approval notification
  - [ ] App appears on App Store (search by name or ID)
  - [ ] Share with friends/testers
  
- [ ] **Monitor:**
  - [ ] Check for crashes in App Store Connect > Analytics
  - [ ] Monitor Firebase for connection issues
  - [ ] Watch for user reviews/feedback
  
- [ ] **Marketing:** (optional)
  - [ ] Share on social media
  - [ ] Create landing page
  - [ ] Reach out to press/blogs

### Ongoing Maintenance
- [ ] **Bug Fixes:**
  - [ ] Fix on development branch
  - [ ] Test thoroughly
  - [ ] Merge to main
  - [ ] Increment build number
  - [ ] Submit update
  
- [ ] **New Features:**
  - [ ] Develop on feature branch or development
  - [ ] Test with dev tools (Debug mode)
  - [ ] Merge to main when stable
  - [ ] Update version number
  - [ ] Create new screenshots if UI changed
  - [ ] Submit update with release notes

---

## Quick Command Reference

### Git Workflow
```bash
# Start new feature
git checkout development
git pull origin development
# ... make changes ...
git add .
git commit -m "Feature description"

# Test and merge to production
git checkout main
git merge development
git push origin main

# Tag release
git tag -a v1.0.0 -m "Release description"
git push origin v1.0.0

# Back to development
git checkout development
```

### Xcode Shortcuts
- **Clean Build Folder:** Cmd+Shift+K
- **Build:** Cmd+B
- **Run:** Cmd+R
- **Stop:** Cmd+.
- **Archive:** Product > Archive (no shortcut)
- **Organizer:** Window > Organizer (Cmd+Shift+Opt+O)

---

## Resources

### Apple Documentation
- **App Store Connect:** https://appstoreconnect.apple.com
- **App Store Review Guidelines:** https://developer.apple.com/app-store/review/guidelines/
- **App Store Marketing Guidelines:** https://developer.apple.com/app-store/marketing/guidelines/
- **Human Interface Guidelines:** https://developer.apple.com/design/human-interface-guidelines/

### Firebase
- **Console:** https://console.firebase.google.com
- **Documentation:** https://firebase.google.com/docs

### Support
- **Developer Forums:** https://developer.apple.com/forums/
- **Firebase Support:** https://firebase.google.com/support

---

## Version History

| Version | Build | Date | Status | Notes |
|---------|-------|------|--------|-------|
| 1.0.0 | 1 | Nov 12, 2025 | In Preparation | Initial release |

---

## Notes Section

### Decisions Made
- App is free (no in-app purchases)
- Anonymous authentication only (no user accounts)
- No data persistence (ephemeral experience)
- iPhone only (iPad support future consideration)
- iOS 17.0+ minimum (for latest SwiftUI features)

### Known Limitations
- Requires internet connection for real-time sync
- Best experienced with multiple active users
- No offline mode (by design)

### Future Considerations
- Push notifications for daily reminders (already implemented)
- Additional color themes
- iPad support with larger canvas
- Landscape orientation
- Social sharing features

---

**Last Updated:** November 12, 2025  
**Status:** Ready for Xcode configuration and testing  
**Next Step:** Configure Xcode build settings and test Release build

