# Nabiganj X Android test APK

This branch builds a debug APK for private device testing, not a Play Store release.

## Build it
1. Open the repository's Actions tab.
2. Select **Build Nabiganj X Android APK**.
3. Choose **Run workflow** and branch **mobile-app**.
4. Wait for the workflow to finish successfully.
5. Open the completed run and download the artifact named **Nabiganj-X-Android-Test-APK**.
6. Extract the ZIP and install app-debug.apk on your Android phone. Android may ask you to allow installation from that browser/file manager.

A push to mobile-app also triggers a build when app source files change.

## Important
- The APK is debug-signed for testing on your own Android device, not for public release.
- The separate Admin Control Center is not included.
- Existing Supabase integration is retained; no service-role key is added.
- This is a Capacitor WebView wrapper around the current web marketplace. Backend-dependent flows still need device QA; demo-only features remain demos.
- A separate signed release build and full QA are required before public distribution.
