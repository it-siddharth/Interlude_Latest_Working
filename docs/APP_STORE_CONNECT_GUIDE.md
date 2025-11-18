# 🏪 App Store Connect Configuration Guide

**Last Updated:** November 18, 2025  
**Version:** 1.0.0 (Build 1)

This guide walks you through configuring your app in App Store Connect and submitting for review.

---

## ✅ Prerequisites

Before starting:
- [x] Build uploaded and processed (you received the email)
- [x] Privacy policy live at: https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
- [x] Apple Developer account active ($99/year paid)
- [x] Have APP_STORE_INFO.md open for copy-paste

**Time needed:** 30-45 minutes

---

## 🎯 Step 1: Create New App (If Not Done)

### 1.1 Log In
Go to: **https://appstoreconnect.apple.com**

Sign in with your Apple ID (same one used in Xcode)

### 1.2 Navigate to My Apps
Click **"My Apps"** (top left)

### 1.3 Create App

If Interlude doesn't exist yet:

1. Click **"+"** button (next to "My Apps")
2. Select **"New App"**

Fill in the form:

**Platform:**
- ✅ iOS

**Name:**
```
Interlude
```
(30 characters max - this is what users see on App Store)

**Primary Language:**
- Select: **English (U.S.)**

**Bundle ID:**
- Select: **com.itsiddharth.Interlude**
(Should appear in dropdown if build was uploaded)

**SKU:**
```
INTERLUDE-001
```
(Unique identifier for your records, not visible to users)

**User Access:**
- Select: **Full Access**

Click **"Create"**

---

## 📝 Step 2: Fill App Information

After creating the app, you're in the app dashboard.

### 2.1 Navigate to App Information
Left sidebar: Click **"App Information"**

### 2.2 General Information

**Name:**
- Already filled: Interlude ✅

**Subtitle** (30 characters max):
```
Meditative space for connection
```

**Category:**

**Primary:**
- Click "Choose" → Select: **Health & Fitness**
- Then select subcategory if prompted: **Meditation**

**Secondary (optional):**
- Click "Choose" → Select: **Entertainment**

### 2.3 Privacy Policy

**Privacy Policy URL:**
```
https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
```

⚠️ **Test this URL in a browser before saving!**

**Support URL:**
```
mailto:mail@itsiddharth.com
```
or if you prefer GitHub:
```
https://github.com/it-siddharth/Interlude_Latest_Working
```

**Marketing URL (optional):**
- Leave blank for now

### 2.4 Save
Click **"Save"** (top right)

---

## 💰 Step 3: Pricing and Availability

Left sidebar: Click **"Pricing and Availability"**

### 3.1 Price Schedule

**Price:**
- Select: **Free** (or set a price if desired)

Click **"Add Pricing"** if needed

**Future Price Changes:**
- Leave empty (you can change later)

### 3.2 Availability

**Countries and Regions:**
- Default: All countries and regions ✅
- Or click "Deselect All" and choose specific countries

**Pre-Orders:**
- Not applicable for first release

**Distribution:**
- ✅ App Store (checked)

### 3.3 Save
Click **"Save"** (top right)

---

## 🔐 Step 4: App Privacy

⚠️ **Very important section** - Apple takes privacy seriously.

Left sidebar: Click **"App Privacy"**

### 4.1 Get Started
Click **"Get Started"** button

### 4.2 Data Collection

**Question:** "Does your app collect data from users?"

Answer: **Yes** (for Firebase anonymous auth and drawing data)

Click **"Next"**

### 4.3 Data Types

You need to declare 3 data types:

#### A. User Content (Drawing Data)

1. Click **"User Content"**
2. Select **"Other User Content"**
3. Click **"Next"**

**Is this data linked to the user's identity?**
- Select: **No** ✅

**Is this data used to track the user?**
- Select: **No** ✅

**For what purposes is this data used?**
- Select: **App Functionality** ✅

Click **"Next"** → **"Save"**

#### B. Product Interaction

1. Click **"Product Interaction"**
2. Click **"Next"**

**Is this data linked to the user's identity?**
- Select: **No** ✅

**Is this data used to track the user?**
- Select: **No** ✅

**For what purposes is this data used?**
- Select: **App Functionality** ✅

Click **"Next"** → **"Save"**

#### C. User ID (Anonymous Firebase ID)

1. Click **"Identifiers"**
2. Select **"User ID"**
3. Click **"Next"**

**Is this data linked to the user's identity?**
- Select: **No** ✅ (anonymous)

**Is this data used to track the user?**
- Select: **No** ✅

**For what purposes is this data used?**
- Select: **App Functionality** ✅

Click **"Next"** → **"Save"**

### 4.4 Confirm Summary

Review the summary page:

✅ User Content - Not linked, not tracked
✅ Product Interaction - Not linked, not tracked
✅ User ID - Not linked, not tracked

Click **"Publish"**

---

## 🎬 Step 5: App Store Page (Metadata)

Left sidebar: Click **"App Store"** tab

### 5.1 Version Information

You should see: **1.0 Prepare for Submission**

Click on **"1.0 Prepare for Submission"**

### 5.2 Screenshots and Previews

⚠️ **Critical:** You need at least 3 screenshots, max 10

**iPhone 6.7" Display** (required - iPhone 14/15/16 Pro Max):

1. Click **"+"** under 6.7" Display
2. Upload screenshots in order:
   - Screenshot 1: Onboarding/Welcome screen
   - Screenshot 2: Main canvas with drawing
   - Screenshot 3: Drawing with trails
   - Screenshot 4: Info sheet
   - Screenshot 5: Multiple users (optional)

**Size:** 1290 x 2796 pixels (portrait)

**If you don't have screenshots yet:**
- Use iPhone 16 Pro Max simulator
- Take screenshots (Cmd + S in Simulator)
- They'll be saved to Desktop
- Upload here

### 5.3 App Preview Video (Optional)

Skip this for now (you can add later)

### 5.4 Promotional Text (170 chars)

This can be updated WITHOUT a new review:

```
Draw. Connect. Feel. A meditative space for anonymous encounters through ephemeral art. Real-time presence. Nothing saved. Just moments that fade.
```

### 5.5 Description (4000 chars max)

Copy from APP_STORE_INFO.md:

```
Interlude is a space for serendipitous connection through drawing.

Draw on your screen. Feel the presence of others drawing too. When your trails cross, feel a gentle vibration—a moment of connection with a stranger somewhere in the world.

✨ FEATURES

• Anonymous presence - No accounts, no profiles, just being here together
• Real-time trails - See others drawing as they move
• Collision haptics - Feel when you intersect with someone
• Particle bursts - Beautiful explosions at connection points
• Meditative audio - Calming binaural beats and ambient soundscapes
• Ephemeral - Nothing is saved, everything fades

🎨 PHILOSOPHY

Interlude is about being present without being seen. It's an art project exploring connection in digital space. No data is captured. No history accumulates. Just moments that exist and then dissolve.

💫 EXPERIENCE

Enter with just a username. Draw freely on the canvas. Your trail appears in rainbow colors. Others appear in white. When paths cross, feel the connection through haptic feedback and see particles burst at the intersection.

The app features soothing meditative audio with programmatic binaural beats that help create a calm, focused state. The visual background is an animated mesh gradient that responds to your touch.

Everything is temporary. After 5 seconds, trails fade. When you close the app, nothing remains. It's about the present moment, not the archive.

🌊 MINDFUL TECHNOLOGY

Built for presence, not engagement. No persistent notifications. No gamification. No metrics. Just you, here, now, with others who are also here, now.

Perfect for:
• Meditative moments
• Creative expression
• Feeling connected without social pressure
• Taking a mindful break
• Experiencing digital art
• Presence practice

Interlude invites you to slow down, draw, breathe, and sense the presence of others doing the same.
```

### 5.6 Keywords (100 chars max)

Comma-separated, no spaces:

```
meditation,mindfulness,drawing,art,presence,zen,calm,creative,ambient,relax
```

**Character count:** 76/100 ✅

### 5.7 What's New (Version Release Notes)

For version 1.0:

```
Initial release

Experience serendipitous connection through drawing. Draw freely on the canvas and feel haptic feedback when your trails cross with others. Everything is ephemeral—nothing is saved, everything fades.

Features:
• Anonymous real-time presence
• Meditative audio with binaural beats
• Particle bursts on collision
• Beautiful animated mesh gradients
• Haptic feedback
• Fully ephemeral experience

No accounts. No data storage. Just presence.
```

### 5.8 Copyright

```
© 2025 Siddharth Singh
```

---

## 🎯 Step 6: Build Selection

Still on the "1.0 Prepare for Submission" page:

### 6.1 Build Section

Scroll down to **"Build"**

Click **"+ Build"** (or "Select a build")

### 6.2 Select Your Build

You should see:
- **1.0 (1)** - Your uploaded build
- Upload date/time

Select it and click **"Done"**

### 6.3 Export Compliance

A popup appears: **"Export Compliance"**

**Does your app use encryption?**

Select: **No** ✅

(Standard HTTPS doesn't require declaration)

Click **"Done"**

---

## 🎂 Step 7: Age Rating

Scroll down to **"Age Rating"**

Click **"Edit"** (or "Set Rating" if not done)

### Answer Questions

**Cartoon or Fantasy Violence:** None  
**Realistic Violence:** None  
**Sexual Content or Nudity:** None  
**Profanity or Crude Humor:** None  
**Alcohol, Tobacco, or Drug Use:** None  
**Mature/Suggestive Themes:** None  
**Horror/Fear Themes:** None  
**Gambling:** No  
**Contests:** None  
**Unrestricted Web Access:** No  
**Gambling and Contests:** No  

**Rating Result:** **4+** ✅

Click **"Done"**

---

## 👨‍💻 Step 8: App Review Information

This is for Apple reviewers, not public.

### 8.1 Contact Information

**First Name:**
```
Siddharth
```

**Last Name:**
```
Singh
```

**Phone Number:**
```
[Your phone number - include country code]
```

**Email:**
```
mail@itsiddharth.com
```

### 8.2 Sign-In Information

**Sign-in required?**
- Select: **No** ✅

(Your app uses anonymous auth, no login)

### 8.3 Notes

Copy from APP_STORE_INFO.md:

```
TESTING INSTRUCTIONS:

• App requires internet connection for real-time features
• Enter any username on first launch (no authentication needed)
• Draw on the canvas with your finger
• Best experienced with multiple devices/users simultaneously
• Audio can be toggled from the top-right button
• Info button (ℹ️) explains the app concept

TECHNICAL INFO:

• Uses Firebase for real-time synchronization
• Anonymous authentication (no login required)
• All data is ephemeral (nothing permanently stored)
• Trails fade after 5 seconds by design
• Requires network connection (real-time app by nature)

Thank you for reviewing Interlude!
```

### 8.4 Attachments (Optional)

Skip for now

---

## 🎁 Step 9: Version Release

Scroll down to **"Version Release"**

**Options:**
1. **Automatically release this version** - Goes live immediately after approval
2. **Manually release this version** - You click "Release" after approval
3. **Schedule for a specific date** - Set release date

**Recommendation:** Choose **"Automatically release"** for your first version

---

## 📲 Step 10: Advertising Identifier (IDFA)

Near the bottom, find **"Advertising Identifier"**

**Does this app use the Advertising Identifier (IDFA)?**

Select: **No** ✅

(You don't use ads or tracking)

---

## 💾 Step 11: Save Everything

Click **"Save"** (top right)

Review all sections - each should have a ✅ checkmark:
- ✅ App Preview and Screenshots
- ✅ Promotional Text
- ✅ Description
- ✅ Keywords
- ✅ Support URL
- ✅ Marketing URL (optional - can be empty)
- ✅ Build
- ✅ Age Rating
- ✅ Copyright
- ✅ App Review Information
- ✅ Version Release
- ✅ Advertising Identifier

---

## 🚀 Step 12: Submit for Review

### 12.1 Final Check

Before submitting, verify:
- [ ] All sections have green checkmarks
- [ ] Screenshots uploaded
- [ ] Build selected
- [ ] Privacy policy URL works
- [ ] Description has no typos
- [ ] Contact info is correct

### 12.2 Submit

At the top of the page:

Click **"Add for Review"** button (blue button, top right)

Then click **"Submit to App Review"**

### 12.3 Confirmation

A dialog appears:

**"Are you sure you want to submit this app version for review?"**

Click **"Submit"**

---

## 🎉 Submitted!

### What Happens Next

**Immediately:**
- Status changes to **"Waiting for Review"**
- You receive email confirmation

**Within 1-3 days:**
- Status changes to **"In Review"**
- Apple reviewers are testing your app

**Within 1-2 days of review:**
- **Approved** 🎉 → App goes live on App Store
- **Rejected** 😔 → Check Resolution Center for reason

### Review Timeline

**Total time:** Usually 2-5 days
- Fastest: 24 hours
- Average: 2-3 days
- Slower times: Near holidays or major OS releases

---

## 📊 Monitoring Status

### Check Review Status

1. Go to App Store Connect
2. My Apps → Interlude
3. Status shown at top

**Possible Statuses:**
- 🟡 **Waiting for Review** - In queue
- 🔵 **In Review** - Apple is testing
- 🟢 **Ready for Sale** - LIVE! 🎉
- 🔴 **Rejected** - Needs fixes

### Resolution Center

If rejected:
1. Go to App Store Connect → Interlude
2. Check **"Resolution Center"** (left sidebar)
3. Read Apple's feedback
4. Fix issues
5. Create new build if needed (increment build number to 2)
6. Or just update metadata and resubmit

---

## 🎊 When Approved

### Your App is Live!

1. **Email notification:** "Interlude is now available on the App Store"
2. **Status:** Ready for Sale
3. **Public URL:** https://apps.apple.com/app/interlude/[app-id]

### Share with the World

- Download from App Store yourself
- Share link with friends
- Post on social media
- Test with real users
- Monitor reviews and ratings

### Monitor Analytics

App Store Connect → Analytics:
- Downloads
- Sessions
- Crashes (if any)
- Ratings & Reviews

---

## 🐛 Common Rejection Reasons

### 1. Missing Privacy Policy
**Issue:** URL doesn't work  
**Fix:** Verify privacy policy is accessible

### 2. App Crashes
**Issue:** Crashes during review  
**Fix:** Test thoroughly, fix bugs, resubmit new build

### 3. Incomplete Information
**Issue:** Screenshots don't match app, description unclear  
**Fix:** Update screenshots and description

### 4. Misleading Description
**Issue:** App doesn't work as described  
**Fix:** Revise description to accurately reflect functionality

### 5. Requires Login
**Issue:** Reviewer can't access app  
**Fix:** Already handled - you explained anonymous auth in notes ✅

### 6. Network Dependence
**Issue:** App doesn't work offline  
**Fix:** Already explained in notes - real-time app by nature ✅

---

## 📞 Need Help?

**App Store Connect Support:**
- https://developer.apple.com/contact/

**Apple Developer Forums:**
- https://developer.apple.com/forums/

**Review Guidelines:**
- https://developer.apple.com/app-store/review/guidelines/

---

## ✅ Checklist Summary

**App Information:**
- [x] Name, subtitle, categories
- [x] Privacy policy URL
- [x] Support URL

**Pricing:**
- [x] Free (or set price)
- [x] All regions selected

**Privacy:**
- [x] Data types declared
- [x] Not linked to user
- [x] Not used for tracking

**App Store Page:**
- [x] Screenshots (3-10 images)
- [x] Description
- [x] Keywords
- [x] Release notes
- [x] Copyright

**Build:**
- [x] Build selected
- [x] Export compliance answered

**Age Rating:**
- [x] Questions answered (4+ rating)

**Review Info:**
- [x] Contact information
- [x] Notes for reviewer
- [x] IDFA declaration

**Submit:**
- [x] All checkmarks green
- [x] Submitted for review

---

## 🎯 What's Next

After submission:
1. **Relax** - You've done everything possible
2. **Monitor** - Check App Store Connect daily
3. **Respond** - If Apple contacts you via Resolution Center
4. **Celebrate** - When approved! 🎉

**Estimated launch:** 2-5 days from now

---

**Good luck!** 🍀

You've built something beautiful. Interlude is about to be in the hands of users around the world. 🌍


