# GitHub Setup & CI/CD Build Instructions

## Step 1: Create Repository on GitHub

1. Go to [github.com/new](https://github.com/new)
2. Enter repository name: `e-ngaji-smart` (or your choice)
3. **Important**: DO NOT initialize with README, .gitignore, or license (we already have these)
4. Click "Create repository"

## Step 2: Push Your Code to GitHub

Copy and run these commands in the terminal:

```powershell
# Add GitHub as remote
git remote add origin https://github.com/YOUR_USERNAME/e-ngaji-smart.git

# Push local main branch to GitHub
git branch -M main
git push -u origin main
```

**Replace `YOUR_USERNAME`** with your actual GitHub username.

## Step 3: Automatic APK Building via GitHub Actions

Once pushed, GitHub Actions will automatically:
- ✅ Build debug APK
- ✅ Build release APK (signed)
- ✅ Run tests
- ✅ Generate artifacts

### Check Build Status
1. Go to your repository on GitHub
2. Click "Actions" tab
3. Wait for workflows to complete (usually 5-10 minutes)

### Download APK Artifacts

After build completes:
1. Click the latest workflow run
2. Scroll to "Artifacts" section
3. Download:
   - `app-debug.apk` (for testing)
   - `app-release.apk` (for distribution)

## Step 4: Test on Device/Emulator

```bash
# Install debug APK on connected device
adb install build\app\outputs\apk\app-debug.apk

# Or use emulator
flutter run -d <emulator_id>
```

## What Gets Built Automatically

GitHub Actions runs these workflows:
- **Debug APK**: `build-apk.yml` - Builds unoptimized APK for testing
- **Release APK**: `build-apk-release.yml` - Builds signed release APK

Both workflows are configured in `.github/workflows/` and trigger on every push.

## Troubleshooting

### "Invalid GitHub token" error
- Update repository secrets in GitHub Settings → Secrets
- Add `GITHUB_TOKEN` if needed

### "Gradle build failed"
- Check workflow logs in GitHub Actions
- Common fixes:
  - Ensure `android/local.properties` has correct SDK paths
  - Verify Java version compatibility

### APK won't install
- Ensure device API level ≥ 21
- Clear app cache: `adb uninstall com.example.flutter_application_1`
- Reinstall APK

## Next Steps After Build

1. ✅ Test APK on device
2. ✅ Verify Quran seeding works (Admin Debug Screen - "🚀 Seed Complete Quran")
3. ✅ Test all features:
   - Leaderboard & badges
   - Teacher dashboard
   - Student submissions
4. ✅ Share APK with classmates
5. ✅ Gather feedback for v2
