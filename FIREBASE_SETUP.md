# Firebase setup for Rido-O (proper stack)

The Flutter app is ready for Firebase — the code is already wired
(`lib/firebase_service.dart`, `kUseFirebase` flag, guarded OTP screen).
What is still missing is the Firebase project itself, because creating it
needs a click in the Firebase Console (signed in as Rajab Ali,
dailyurducorner@gmail.com). Do these steps in order:

## 1. Create the Firebase project
1. Open https://console.firebase.google.com/ (already signed in).
2. Click **Add project** (or **Create a project**).
3. Project name: `Rido-O`. Click Continue.
4. Google Analytics: **OFF** (not needed). Click Create project.
5. Wait for "Your new project is ready", click Continue.
6. Note the **Project ID** (shown in Project settings, e.g. `rido-o-xxxxx`).

## 2. Enable Phone Authentication (real SMS OTP)
1. In the project: left menu **Build → Authentication → Get started**.
2. Tab **Sign-in method** → **Phone** → **Enable** → Save.
3. ⚠️ **Blaze / billing:** Phone Auth on new Firebase projects asks for the
   Blaze (pay-as-you-go) plan. Do NOT enable billing here by yourself —
   Blaze is the service Aji named for paying Google for Maps + OTP.
   If Firebase asks for Blaze, stop and tell Aji: the OTP step needs his
   Blaze setup before real SMS codes can be sent. The app keeps using the
   demo code 1234 until then.

## 3. Create the Cloud Firestore database
1. Left menu **Build → Firestore Database → Create database**.
2. Start in **production mode**. Location: `asia-south1` (Mumbai — closest
   to Pakistan). Click Enable.
3. No collections needed yet — the app creates `rides`, `drivers`,
   `deposits`, `complaints`, `notifications` itself.

## 4. Register the Android app and download the config
1. Project home → **Add app → Android** (the `</>` icon).
2. Android package name: `com.ridoo.app`. App nickname: `Rido-O`.
   (SHA-1 is not needed for Phone Auth in this setup.)
3. Click **Register app**, then **Download google-services.json**.
4. Put the file at `android/app/google-services.json` in the repo
   (it is git-ignored — never commit it to a public place outside this repo).
5. Click Next through the SDK steps (already in the app) → Continue.

## 5. Switch the app to real Firebase
1. In `android/app/build.gradle.kts`, uncomment:
   `id("com.google.gms.google-services")`
2. In `android/settings.gradle.kts`, add to the `plugins` block:
   `id("com.google.gms.google-services") version "4.4.2" apply false`
3. In `lib/firebase_service.dart`, set `kUseFirebase = true`.
4. (Optional, recommended) Run `flutterfire configure` to generate
   `lib/firebase_options.dart` and use `DefaultFirebaseOptions` — see the
   comment in `ensureInitialized()`.
5. Commit + push to `main`. GitHub Actions builds a new release APK
   automatically — the OTP screen then sends real SMS codes.

## 6. Still missing after this (not part of Firebase)
- **Google Maps API key** (real map instead of the placeholder panel) —
  comes from Google Cloud, paid via Blaze. Add the key in
  `android/app/src/main/AndroidManifest.xml` (meta-data
  `com.google.android.geo.API_KEY`) when it exists.
- **Play Store upload** — Google Play Console developer account ($25
  one-time), later, per Aji: build first, upload later.
