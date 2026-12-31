# INROUTINE — Complete Flutter App (Mobile-Only Cloud Build Ready)

This package contains a **complete 7-screen Flutter/Dart application** for Android and iOS (with a seamless ~1-second ribbon opening splash screen):
- **Dashboard** (Greeting, level/rank card, animated EXP bar, daily completion %, two-column interactive checklists — customizable blank first column heading + dedicated Holidays column — with undo & haptic feedback, 7-day consistency bars)
- **My Routines** (Create, delete, duplicate routines, schedule types including School / Work Days & Holidays / Exam Gaps, add/delete tasks, toggle completion with duplicate-reward prevention)
- **Calendar & Holidays** (Interactive monthly calendar, 2nd/4th Saturday & Sunday rules, custom weekend chips, one-tap national holiday presets, and manual single-day or multi-day Holiday / Exam Gap entries)
- **Explore** (8-category routine library with preview sheet and one-tap editable import)
- **Progression & Achievements** (Exact `100 + (Level - 1) × 50` curve, 7-rank hierarchy, all 7 achievements with bonus EXP & unlock dates, share milestone)
- **Personal Analytics** (Real-data KPIs, pure-Flutter bar & area charts for weekly productivity, 14-day completions, and 30-day cumulative EXP)
- **Settings** (Cloud Backup & Verified Login setup reference, Dark/Light theme, 12h/24h time toggle, notification toggles, JSON Export/Share/Copy/Import backup compatible with both web and mobile backups, Reset/Delete dialogs, About/Privacy/Terms)

> Note: Pre-compiled APK/AAB/IPA binaries are NOT inside this ZIP. Use GitHub Actions (included!) or Codemagic in your phone browser to compile them in the cloud with no laptop required.
>
> This Flutter package runs **offline-first out of the box** so GitHub Actions builds cleanly right away without requiring `google-services.json`. To enable verified Email/Phone/Google login and cloud sync, follow **`docs/firebase-setup.md`**.

---

## Publish to Google Play Using ONLY Your Phone

### Step 1 — Upload to GitHub
1. Create a **Private** repository on **github.com** (for example: `inroutine-app`).
2. Extract this ZIP on your phone (Files app or ZArchiver) and upload all files & folders (including `.github/workflows/`!) to your GitHub repo.

### Step 2 — Generate a quick test APK (optional, instant)
1. In your GitHub repo, tap **Actions → Build INROUTINE Android App → Run workflow**.
2. Wait ~5 minutes.
3. Download `inroutine-debug-apk`, unzip, and install it on your Android phone to test!

### Step 3 — Generate your Play Store signing key (one time only)
1. In GitHub, tap **Actions → Generate Android Upload Keystore → Run workflow**.
2. Enter a strong password (write it down safely!) and alias `upload`.
3. Download `my-upload-keystore-KEEP-PRIVATE` (save it somewhere permanent — Google requires the same key for every future update!).
4. Open `keystore_base64.txt`, copy the whole text, then go to **Repo Settings → Secrets and variables → Actions → New repository secret** and add these 4 secrets:
   - `ANDROID_KEYSTORE_BASE64` (paste contents of `keystore_base64.txt`)
   - `KEYSTORE_PASSWORD` (your password)
   - `KEY_ALIAS` (`upload`)
   - `KEY_PASSWORD` (your password)

### Step 4 — Build your Signed Play Store `.aab`
1. Run **Actions → Build INROUTINE Android App → Run workflow** again.
2. When complete, download **`inroutine-playstore-aab`** (contains `app-release.aab`).

### Step 5 — Host your Privacy Policy (free)
1. In your GitHub repo, create a small **public** repo or enable **Settings → Pages** pointing at `docs/` (use `docs/privacy-policy.html` — remember to update the contact email inside it first!).

### Step 6 — Upload to Google Play Console (phone browser, Desktop Site ON)
1. Open **play.google.com/console** (turn on **Desktop site** in Chrome/Safari).
2. Register your Developer Account ($25 one-time fee) and verify identity using your phone camera.
3. Create app **INROUTINE**, upload `app-release.aab`, paste your Privacy Policy URL, upload icon (512×512), feature graphic (1024×500), and screenshots.
4. Complete Data Safety, Content Rating, and Ads declaration (No ads).
5. New personal accounts must run a **14-day closed test with at least 12 opted-in testers** before unlocking Production release.

---

## Local Build Commands (if using a laptop later)
```bash
flutter create --org com.inroutine --project-name inroutine --platforms=android,ios .
flutter pub get
flutter test
flutter build apk --release
flutter build appbundle --release
# iOS (macOS + Xcode only):
flutter build ipa --release
```
