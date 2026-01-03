# Pre-Launch Checklist for Twitter

## 1. Firebase Billing (CRITICAL)

### ✅ Upgrade to Blaze Plan
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your Interlude project
3. Click "Upgrade" in the bottom left
4. Choose "Blaze (Pay as you go)" plan
5. Link a credit/debit card

### ✅ Set Budget Alerts
1. In Firebase Console → Click "Usage and billing"
2. Go to "Details & Settings"
3. Click "Set budget alerts"
4. Recommended alerts:
   - Alert 1: $5 (should not hit this with 20 users)
   - Alert 2: $20 (safety net if viral)
   - Alert 3: $50 (emergency alert)

### ✅ Set Spending Limit (Optional but Recommended)
1. Go to Google Cloud Console → Billing
2. Set a hard cap at $50/month
3. Firebase will throttle (not shut down) if you hit this

---

## 2. Monitor During Launch

### ✅ Firebase Usage Dashboard
Watch these metrics for first 24 hours:
- **Concurrent connections** (target: 5-20 users)
- **Database bandwidth** (should be under 5 GB for 20 users/day)
- **Realtime Database operations** (reads/writes)

Dashboard: Firebase Console → Usage tab

### ✅ Cost Projection
- **First 10 GB = FREE**
- After that: **$1/GB**
- 20 concurrent users with normal usage: **$0-5/day**

---

## 3. Emergency Contacts

If anything goes wrong:
- Firebase Support: [firebase.google.com/support](https://firebase.google.com/support)
- Can disable writes/reads via Security Rules if needed
- Can temporarily disable app in App Store Connect

---

## Why Blaze Before Launch?

✅ **No downtime** - App stays online even if usage spikes
✅ **10 GB free** - More than enough for initial launch
✅ **Predictable costs** - Budget alerts keep you informed
✅ **Professional** - No embarrassing outages during launch

## Current Architecture Limits

**Tested for:** 20 concurrent users
**Safe for:** Up to 30 users (with minor lag)
**Danger zone:** 50+ users (needs room system)

If you go viral (100+ users), we'll need to implement user limits or room system within 24-48 hours.

---

## Launch Day Best Practices

1. **Launch during your daytime** (so you can monitor)
2. **Keep Firebase Console open** on second screen/tab
3. **Have laptop/computer ready** (easier to debug than phone)
4. **Start small** - Tweet to small audience first, then bigger accounts
5. **Monitor for 1-2 hours** before going to sleep

Good luck! 🚀

