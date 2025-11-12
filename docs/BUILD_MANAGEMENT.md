# Build Management & App Store Workflow

**Date Created:** November 12, 2025  
**Author:** Development Team  
**Project:** Interlude iOS App

---

## Overview

This document explains how to manage development and production builds of Interlude using a **hybrid approach** combining Git branches and Xcode build configurations.

### The Hybrid Approach

- **Git Branches** = Safety & separation of code versions
- **Build Configurations** = Automatic hiding of dev tools
- **Result** = Clean production builds with full dev capabilities

---

## The Two Branches

### `development` Branch
- **Purpose:** Your daily workspace and experimentation playground
- **Contains:** All features, dev tools, experimental code
- **Safety:** Changes here don't affect production
- **Usage:** 90% of your time

### `app-store` Branch
- **Purpose:** Production-ready, stable code for App Store
- **Contains:** Only tested, approved features
- **Safety:** Protected from breaking changes
- **Usage:** For merging stable features and building releases

---

## Local File Structure

### Important: One Physical Location
Your project lives in one folder:
```
/Users/siddharth/Documents/🟡 Ongoing projects/🟣 Interlude/
```

Git doesn't duplicate the folder. Instead, it **swaps file contents** when you switch branches.

### What Changes When Switching Branches
- **File contents** update automatically
- **Cursor reloads** the changed files
- **Same folder structure** remains

### What Stays the Same
- Physical location on disk
- Folder structure
- Number of copies (always one)

---

## Build Configurations

### Debug Mode
- **When:** Daily development and testing
- **Shows:** All dev tools, settings, playground, test buttons
- **How to Use:** Default when pressing Play in Xcode
- **Code Visibility:** All `#if DEBUG` blocks are included

### Release Mode
- **When:** Building for App Store or testing production
- **Shows:** Clean app, no dev tools
- **How to Use:** Change scheme in Xcode to "Release"
- **Code Visibility:** All `#if DEBUG` blocks are excluded

### The Magic: `#if DEBUG`

Dev tools are wrapped in compiler flags:

```swift
struct HomeView: View {
    var body: some View {
        // Normal app UI (always visible)
        DrawingCanvas()
        InfoButton()
        
        #if DEBUG
        // Dev tools (only in Debug mode)
        SettingsButton()
        #endif
    }
}
```

**Result:**
- Debug build: Shows settings button
- Release build: Button completely removed from compiled app

---

## Daily Workflow

### Phase 1: Regular Development (Most Common)

**Step 1: Start Coding**
```bash
# Make sure you're on development branch
git checkout development
```

**Step 2: Code in Cursor**
- Open any file
- Add features, experiment, test
- Save changes

**Step 3: Test in Xcode**
- Press Play (uses Debug scheme by default)
- All dev tools are visible
- Test your changes

**Step 4: Commit Your Work**
```bash
# Save your changes
git add .
git commit -m "Describe what you did"

# Optional: Push to remote backup
git push origin development
```

---

### Phase 2: Preparing a Feature for Production

**Step 1: Test Thoroughly on Development**
- Make sure feature works perfectly
- No crashes, no bugs
- Ready for users

**Step 2: Switch to App Store Branch**
```bash
git checkout app-store
```
- Cursor automatically reloads files
- You're now looking at production code

**Step 3: Merge Your Feature**
```bash
git merge development
```
- Brings your tested feature into main
- May need to resolve conflicts (Cursor will show them)

**Step 4: Test in Release Mode**
- In Xcode: Click scheme dropdown (top middle)
- Select "Interlude" > "Edit Scheme"
- Change "Build Configuration" to "Release"
- Build and run
- **Verify:** No dev tools should be visible

**Step 5: Commit Production Version**
```bash
git add .
git commit -m "Merged feature X for production"
git push origin app-store
```

**Step 6: Return to Development**
```bash
git checkout development
```
- Back to your playground
- All dev tools visible again

---

### Phase 3: Building for App Store

**Prerequisites:**
- All features tested on `main` branch
- Release build tested and verified clean
- No crashes or critical bugs

**Step 1: Ensure You're on App Store Branch**
```bash
git checkout app-store
git status  # Verify clean working tree
```

**Step 2: Configure Xcode for Release**
- Open project in Xcode
- Select "Any iOS Device" as destination (not simulator)
- Scheme: "Interlude"
- Build Configuration: "Release"

**Step 3: Archive the App**
- Menu: Product > Archive
- Wait for build to complete
- Organizer window opens automatically

**Step 4: Validate Archive**
- In Organizer, select your archive
- Click "Validate App"
- Fix any issues reported

**Step 5: Upload to App Store Connect**
- Click "Distribute App"
- Choose "App Store Connect"
- Follow prompts to upload

**Step 6: Tag the Release**
```bash
# Create version tag
git tag -a v1.0.0 -m "App Store release version 1.0.0"
git push origin v1.0.0
git push origin app-store
```

---

## Common Commands Reference

### Branch Operations
```bash
# See current branch
git branch

# Switch branches
git checkout app-store
git checkout development

# Create new feature branch (if needed)
git checkout -b feature/new-effect

# Merge feature into development
git checkout development
git merge feature/new-effect
```

### Viewing Differences
```bash
# Compare file between branches
git diff app-store development Interlude/Interlude/HomeView.swift

# See what changed in a file
git diff HomeView.swift

# View commit history
git log --oneline
```

### Saving Work
```bash
# Temporary save (when switching branches with unsaved work)
git stash
git checkout app-store
git stash pop  # Restore when back

# Permanent save
git add .
git commit -m "Your message"
```

---

## Dev Tools Protected by #if DEBUG

### Files Modified
1. **HomeView.swift**
   - Settings button toggle
   - `showSettings` state

2. **InfoSheetView.swift**
   - Settings navigation button
   - Developer controls section

3. **SettingsView.swift**
   - Entire file wrapped (dev-only view)
   - Gradient controls
   - Color pickers
   - Dev tools section

4. **DrawingCanvasView.swift**
   - Settings gesture recognizer

### Production Features (Always Visible)
- ✅ Drawing canvas
- ✅ Real-time collaboration
- ✅ Info button & sheet
- ✅ Audio toggle
- ✅ Onboarding flow
- ✅ Mesh gradient background

### Dev-Only Features (Debug Mode)
- 🔧 Settings panel
- 🔧 Effects playground
- 🔧 Test notification button
- 🔧 Onboarding reset
- 🔧 Color theme controls
- 🔧 Gradient parameter sliders

---

## Xcode Scheme Configuration

### Debug Scheme (Default)
**Build Configuration:** Debug  
**Optimization:** None (faster builds)  
**Defines:** `DEBUG=1`  
**Code Visibility:** All `#if DEBUG` code included

### Release Scheme
**Build Configuration:** Release  
**Optimization:** Full (-O)  
**Defines:** None  
**Code Visibility:** All `#if DEBUG` code excluded  
**Result:** Smaller app size, faster performance, no dev tools

### How to Switch Schemes
1. Click scheme dropdown (next to Play button)
2. Select "Interlude"
3. Choose "Edit Scheme..."
4. Under "Run" > "Build Configuration"
5. Select "Debug" or "Release"

---

## Testing Checklist

### Before Merging to App Store Branch
- [ ] Feature works perfectly in Debug mode
- [ ] No crashes or errors
- [ ] Firebase sync working
- [ ] Onboarding flow tested
- [ ] No console warnings

### Before App Store Submission
- [ ] Build in Release mode from `app-store` branch
- [ ] No dev tools visible
- [ ] Settings button hidden
- [ ] Info sheet shows only user-facing content
- [ ] Test on real device (not simulator)
- [ ] Onboarding appears on fresh install
- [ ] Audio plays correctly
- [ ] Drawing canvas responsive
- [ ] Real-time sync working
- [ ] App icon and launch screen correct
- [ ] No debug logs in console

---

## Troubleshooting

### "I don't see my changes after switching branches"
- Cursor should reload automatically
- Try: Cmd+Shift+P > "Reload Window"
- Or restart Cursor

### "Git won't let me switch branches"
- You have unsaved changes
- Solution: `git stash` (temporary save)
- Or: `git commit` (permanent save)

### "Dev tools showing in Release build"
- Check scheme: Must be "Release"
- Verify `#if DEBUG` wrapping is correct
- Clean build: Xcode > Product > Clean Build Folder

### "Merge conflicts after git merge"
- Cursor will highlight conflicts
- Edit files to resolve
- Run: `git add .` then `git commit`

### "Xcode scheme not showing Release option"
- Edit Scheme > Run > Build Configuration
- Should show Debug and Release options
- If missing, check project build settings

---

## Quick Reference

| Task | Command/Action |
|------|----------------|
| **Start coding** | `git checkout development` |
| **Test dev build** | Xcode: Debug scheme + Play |
| **Save work** | `git add . && git commit -m "message"` |
| **Prepare for App Store** | `git checkout app-store` |
| **Merge stable feature** | `git merge development` |
| **Test production** | Xcode: Release scheme + Play |
| **Build for App Store** | Product > Archive (on app-store branch) |
| **Back to coding** | `git checkout development` |

---

## Visual Workflow Diagram

```
┌─────────────────────────────────────────────────────┐
│                   DEVELOPMENT                        │
│  ┌──────────────────────────────────────────────┐   │
│  │  Daily Coding & Experimentation              │   │
│  │  • Add features                              │   │
│  │  • Test with dev tools                       │   │
│  │  • Break things safely                       │   │
│  └──────────────────────────────────────────────┘   │
│                        │                             │
│                        │ Feature Ready & Tested      │
│                        ↓                             │
│  ┌──────────────────────────────────────────────┐   │
│  │  git checkout app-store                      │   │
│  │  git merge development                       │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────┐
│                    APP STORE                         │
│  ┌──────────────────────────────────────────────┐   │
│  │  Production Code                             │   │
│  │  • Stable features only                      │   │
│  │  • Dev tools wrapped in #if DEBUG            │   │
│  └──────────────────────────────────────────────┘   │
│                        │                             │
│                        │ Ready for Users             │
│                        ↓                             │
│  ┌──────────────────────────────────────────────┐   │
│  │  Build in Release Mode                       │   │
│  │  • Dev tools excluded                        │   │
│  │  • Optimized for performance                 │   │
│  │  • Ready for App Store                       │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
                         │
                         ↓
                  App Store Connect
```

---

## App Store Submission Checklist

### Pre-Submission
- [ ] All testing completed on `app-store` branch
- [ ] Release build verified clean (no dev tools)
- [ ] Version number updated in Xcode
- [ ] Screenshots prepared (if needed)
- [ ] App description ready
- [ ] Privacy policy updated

### Xcode Configuration
- [ ] Bundle identifier correct
- [ ] Team/signing configured
- [ ] App icon all sizes included
- [ ] Launch screen configured
- [ ] Supported orientations set
- [ ] iOS deployment target set

### Build Settings
- [ ] Archive from `app-store` branch only
- [ ] Release configuration selected
- [ ] Validation passed in Organizer
- [ ] Upload successful

### Post-Submission
- [ ] Tag release in git: `git tag v1.0.0`
- [ ] Push tag: `git push origin v1.0.0`
- [ ] Document release notes
- [ ] Return to development: `git checkout development`

---

## Best Practices

### DO's ✅
- Always code on `development` branch
- Commit frequently with clear messages
- Test thoroughly before merging to `app-store`
- Use Release builds to verify production readiness
- Tag releases with version numbers
- Keep `app-store` stable and deployable

### DON'Ts ❌
- Don't code directly on `app-store`
- Don't merge untested features to `app-store`
- Don't submit Debug builds to App Store
- Don't force push to `app-store`
- Don't delete `#if DEBUG` flags manually
- Don't skip testing Release builds

---

## Support & Resources

### Xcode Documentation
- Build Configurations: Xcode > Help > Search "configurations"
- Schemes: Xcode > Help > Search "schemes"

### Git Resources
- Official Git docs: https://git-scm.com/doc
- Git branching: https://git-scm.com/book/en/v2/Git-Branching

### App Store Connect
- App submission: https://developer.apple.com/app-store/submissions/

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | Nov 12, 2025 | Initial documentation |

---

**Last Updated:** November 12, 2025  
**Maintained By:** Development Team

