# GitHub Pages Setup for Privacy Policy

**Required URL:** https://it-siddharth.github.io/interlude-privacy-policy/privacy.html

---

## Option 1: Create New GitHub Pages Repository (RECOMMENDED)

### Step 1: Create New Repo
1. Go to https://github.com/new
2. **Repository name:** `interlude-privacy-policy`
3. **Description:** Privacy Policy for Interlude iOS App
4. **Public** (required for GitHub Pages)
5. **Don't** initialize with README
6. Click "Create repository"

### Step 2: Upload Privacy Policy
```bash
# From your Interlude project directory
cd "/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude"

# Create a new directory for the privacy policy repo
mkdir -p ~/Desktop/interlude-privacy-policy
cp privacy.html ~/Desktop/interlude-privacy-policy/

# Initialize and push
cd ~/Desktop/interlude-privacy-policy
git init
git add privacy.html
git commit -m "Add privacy policy"
git branch -M main
git remote add origin https://github.com/it-siddharth/interlude-privacy-policy.git
git push -u origin main
```

### Step 3: Enable GitHub Pages
1. Go to https://github.com/it-siddharth/interlude-privacy-policy
2. Click **Settings**
3. Scroll to **Pages** (left sidebar)
4. Under "Source":
   - Branch: **main**
   - Folder: **/ (root)**
5. Click **Save**
6. Wait 2-3 minutes for deployment
7. Visit: https://it-siddharth.github.io/interlude-privacy-policy/privacy.html
8. Verify the page loads correctly

---

## Option 2: Use Current Repo with gh-pages Branch

### Step 1: Create gh-pages Branch
```bash
cd "/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude"

# Create orphan gh-pages branch
git checkout --orphan gh-pages

# Remove all files from staging
git rm -rf .

# Add only privacy policy
git add privacy.html
git commit -m "Add privacy policy for GitHub Pages"
git push origin gh-pages

# Switch back to app-store branch
git checkout app-store
```

### Step 2: Configure GitHub Pages
1. Go to https://github.com/it-siddharth/Interlude_Latest_Working
2. Click **Settings** → **Pages**
3. Under "Source":
   - Branch: **gh-pages**
   - Folder: **/ (root)**
4. Click **Save**
5. Your privacy policy will be at:
   - https://it-siddharth.github.io/Interlude_Latest_Working/privacy.html

⚠️ **Note:** This doesn't match the expected URL in APP_STORE_INFO.md  
You'll need to update the URL or use Option 1

---

## Option 3: Quick Test with Existing Repo (FASTEST)

If GitHub Pages is already enabled on your current repo:

```bash
cd "/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude"

# Just push privacy.html to the app-store branch
git add privacy.html
git commit -m "Add privacy policy for GitHub Pages"
git push origin app-store
```

Then enable GitHub Pages:
1. Go to repo Settings → Pages
2. Source: **app-store** branch, **/ (root)** folder
3. Save

URL will be: https://it-siddharth.github.io/Interlude_Latest_Working/privacy.html

---

## ✅ After Setup

Once your privacy policy is live:

1. **Test the URL:** Open it in a browser and verify it loads
2. **Update App Store Connect:** Use the exact URL when submitting
3. **Keep it accessible:** Don't delete or make the repo private

---

## 🔧 Recommended: Option 1

Use Option 1 (separate repo) because:
- ✅ Clean, dedicated privacy policy repo
- ✅ Matches the URL in your APP_STORE_INFO.md
- ✅ Easier to update independently
- ✅ More professional

---

## 📝 Commands for Option 1 (Copy-Paste Ready)

```bash
# Step 1: Create directory and copy file
mkdir -p ~/Desktop/interlude-privacy-policy
cp "/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude/privacy.html" ~/Desktop/interlude-privacy-policy/
cd ~/Desktop/interlude-privacy-policy

# Step 2: Initialize git
git init
git add privacy.html
git commit -m "Add privacy policy for Interlude iOS app"
git branch -M main

# Step 3: Create repo on GitHub first, then:
git remote add origin https://github.com/it-siddharth/interlude-privacy-policy.git
git push -u origin main

# Step 4: Enable GitHub Pages in repo settings
# Step 5: Test URL after 2-3 minutes
```

---

**Next:** After privacy policy is live, you can proceed with App Store submission!


