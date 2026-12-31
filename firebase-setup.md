# INROUTINE — Connecting Flutter to Firebase Auth & Cloud Sync

Your INROUTINE Flutter ZIP is intentionally **offline-first out of the box** so that GitHub Actions builds your Android APK cleanly without failing on missing Firebase config files (`google-services.json`).

Follow these steps whenever you are ready to connect your Android/iOS app to the same **Firebase** backend used by your web app.

---

## 1. Enable Sign-In Providers in Firebase Console (Required)

Open the Firebase Console for your project (`velvety-gradient-c4flp`) and go to:

**Authentication → Sign-in method**

1. **Google**: Already works on the web app; for Android you will also add your app's SHA-1 and SHA-256 fingerprints below.
2. **Email/Password**: Toggle **Enable** and save.
   - Note: Firebase Authentication sends a **verification link** to the user's email address (not a 6-digit email OTP code unless you attach a custom email backend).
3. **Phone**: Toggle **Enable** and save.
   - Sends a real 6-digit SMS verification code.
   - For free testing without billing, add test phone numbers and codes under **Phone numbers for testing** in the Firebase Console. Production SMS sending requires the Firebase Blaze plan.

---

## 2. Register Your Android App in Firebase

1. In Firebase Console, go to **Project settings → Your apps → Add app → Android**.
2. Enter the package name matching your Flutter app: `com.inroutine.inroutine` (or update it to match your `android/app/build.gradle(.kts)` `applicationId`).
3. Add your debug (and later release/Play App Signing) **SHA-1** and **SHA-256** fingerprints — required for Google Sign-In and Phone SMS verification on Android.
4. Download **`google-services.json`**.
5. Do **not** commit real private credentials or secrets publicly; if your repository is private, place the file at `android/app/google-services.json`. For CI/CD, store it base64-encoded as a GitHub Actions secret and decode it during the workflow.

---

## 3. Connect Flutter Packages (When Ready)

Add these packages to `pubspec.yaml`:

```yaml
dependencies:
  firebase_core: ^3.12.0
  firebase_auth: ^5.5.0
  cloud_firestore: ^5.6.0
  google_sign_in: ^6.2.2
```

Then generate `lib/firebase_options.dart` using the FlutterFire CLI on a machine with Dart/Node (or configure manually from your Firebase Console app settings):

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=velvety-gradient-c4flp
```

And initialize Firebase in `lib/main.dart` before `runApp`:

```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

Use the named Firestore database ID configured for your web app (`ai-studio-inroutine-c112fc63-927e-4d82-b9fb-68b64fa92952`) so both web and mobile apps read and write the exact same cloud records:

```dart
final db = FirebaseFirestore.instanceFor(
  app: Firebase.app(),
  databaseId: 'ai-studio-inroutine-c112fc63-927e-4d82-b9fb-68b64fa92952',
);
```

---

## 4. Security Rules Checklist

- Keep Firestore Security Rules owner-isolated so each signed-in user can only read/write documents under `/users/{request.auth.uid}` and its subcollections (`routines`, `completions`, `achievements`, `holidays`).
- Require verified accounts (`email_verified == true` or non-null `phone_number`).
- Normalize completion document IDs replacing `::` with `__` (matching the web app's `sanitizeDocId` helper) so IDs satisfy the rule regex `^[a-zA-Z0-9_\-]+$`.
- Always review and test your deployed `firestore.rules` in the Firebase Console Rules Playground before publishing your app widely.
