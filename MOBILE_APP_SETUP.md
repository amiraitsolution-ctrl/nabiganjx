# Nabiganj X — Android & iOS app

This mobile wrapper uses **Capacitor 8** around the existing Nabiganj X website. The website UI, routes, and existing Supabase project remain the source of truth. No database migration or production data change is part of this setup.

## App identity

- Display name: Nabiganj X
- Android application ID / iOS bundle ID: `com.nabiganj.x`
- Capacitor version: `8.6.3`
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
