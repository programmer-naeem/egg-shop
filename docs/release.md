# Building for the shop's phone

## 1. Make a signing key, once

```bash
keytool -genkey -v -keystore android/egg-shop.jks -keyalg RSA -keysize 2048 -validity 10000 -alias egg-shop
```

**Keep this file and its password somewhere safe, outside this computer too.** Android updates an app only when the key is the same. With a new key the old app must be removed first, and its books go with it.

## 2. Tell the build about it

Create `android/key.properties` (git ignores it, and the `.jks`):

```properties
storeFile=egg-shop.jks
storePassword=…
keyAlias=egg-shop
keyPassword=…
```

## 3. Build

```bash
flutter build apk --release
```

The app is `build/app/outputs/flutter-apk/app-release.apk`. Before each new version, raise `version` in `pubspec.yaml`, both parts: `1.0.1+2`.

Add this key's SHA-1 to Google Cloud as well: [google_drive_setup.md](google_drive_setup.md), step 7.

## The APK from CI

Each push builds `egg-shop-test-apk`, under the run's artifacts on GitHub. It is for trying the app only: every build has a different key, so it cannot update an installed app.
