# Nabiganj X — Android & iOS app

This mobile wrapper uses **Capacitor 8** around the existing Nabiganj X website. The website UI, routes, and existing Supabase project remain the source of truth. No database migration or production data change is part of this setup.

## App identity

- Display name: Nabiganj X
- Android application ID / iOS bundle ID: `com.nabiganj.x`
- Capacitor major version: `8.x` (all Capacitor packages resolve within the same major version)
- Web assets: generated into `www/` from the existing website files

## Build the native projects

Requirements:
- Node.js 22+
- Android: Android Studio and Android SDK
- iOS: macOS with Xcode 26+ and Xcode Command Line Tools

From the repository root:

```bash
npm install
npm run build:mobile
npx cap add android
npx cap add ios
npx cap sync
```

Open the native projects:

```bash
npx cap open android
npx cap open ios
```

For later website updates, run `npm run cap:sync` before rebuilding the native app.

## Important implementation notes

- The mobile bundle is copied from the existing website; this avoids redesigning or duplicating the marketplace.
- The app continues to use the existing Nabiganj X Supabase project and its current tables, Auth, and RLS policies.
- The Supabase publishable key is intended for public clients; never add a service-role or secret key to the app.
- Product catalog, login, orders, seller tools, and support still require network access to Supabase.
- No payment provider, new database table, or change to live order logic is introduced by this wrapper.
- Native push notifications, camera/gallery upload, deep links, app icons/splash screens, and store signing are follow-up tasks before store release.

## Release checklist

- [ ] Generate Android and iOS native projects on a machine with the required SDKs
- [ ] Test customer login, product browsing, cart, COD checkout, order tracking, seller flow, and support
- [ ] Verify keyboard, safe-area, status-bar, and back-button behavior on real devices
- [ ] Add final app icon and splash assets
- [ ] Configure Android signing and Apple signing
- [ ] Complete Play Store and App Store privacy / review requirements


## Cloud build artifacts

The GitHub Actions workflow at `.github/workflows/mobile-builds.yml` builds both targets on pushes to `mobile-app-foundation`, pull requests to `main`, and manual workflow dispatch:

- `nabiganj-x-android-debug`: Android debug APK for device testing. It is not a Play Store-signed release.
- `nabiganj-x-ios-simulator`: unsigned iOS Simulator app bundle for simulator testing. It cannot be installed on a physical iPhone or submitted to the App Store.

A physical-device iOS IPA and store-ready Android AAB require release signing. Apple distribution requires an Apple Developer account and signing certificates/provisioning profile; Android release signing requires a private keystore. Add those as encrypted GitHub Actions secrets only when the owner is ready. Never commit signing files, passwords, Supabase service-role keys, or other secrets to the repository.
