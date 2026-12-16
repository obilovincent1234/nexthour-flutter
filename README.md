# Nexthour — Flutter App

Video streaming Flutter application for NextHour (matches the Nexthour PHP/Laravel web app).

## Build locally

```bash
flutter pub get
flutter build apk --release
```

Requires Flutter 3.44+ (stable), Java 17, Android SDK 36.

## GitHub Actions (CI)

`.github/workflows/flutter.yml` runs on every push to `main` and PR:
sets up Java 17 + Flutter, runs `flutter pub get`, `flutter analyze`, builds a **release APK**, and uploads it as a workflow artifact. Pushing a tag like `v3.0.0` also attaches the APK to a GitHub Release.

### Secrets (Settings → Secrets and variables → Actions)

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -w0 android/app/appname.jks` |
| `ANDROID_STORE_PASSWORD` | store password from `nexthour.properties` |
| `ANDROID_KEY_PASSWORD` | key password |
| `ANDROID_KEY_ALIAS` | key alias |
| `GOOGLE_SERVICES_JSON_BASE64` | `base64 -w0 android/app/google-services.json` (optional) |

> Signing files (`appname.jks`, `nexthour.properties`, `google-services.json`, `GoogleService-Info.plist`) are **git-ignored** and injected from secrets in CI. Without the keystore secret the release build is unsigned.

## Auto-import (website)

The web app auto-imports TMDB trending titles daily (metadata + partner direct/embed links). See `docs/AUTO-IMPORT.md` in the web repo / `config/autoimport.php`.

# ci ping
