# Nabiganj X — Mobile App Workstream

## Goal
Deliver a smooth, mobile-first installable marketplace experience while preserving the existing public website and keeping the Admin Control Center separate.

## Confirmed product decisions
- Keep the existing Nabiganj X visual identity and Supabase project.
- Customer-facing app only; never embed the admin/control panel in the app navigation.
- Cash on Delivery is the only checkout payment method for now.
- Keep the marketplace, product detail, cart, checkout, order tracking, seller directory, customer account and support chat flows.
- Preserve existing product, seller and order data. No destructive database changes.

## Work plan
1. PWA foundation: install metadata, app icon, safe service-worker cache versioning and iOS home-screen metadata.
2. Mobile UX: responsive layouts, comfortable touch targets, sticky bottom navigation, safe-area spacing, reduced-motion support and accessible focus states.
3. Customer journeys: browse/search, product detail, cart, COD checkout, guest/order lookup where supported, seller directory and support chat.
4. Reliability: loading/empty/error states, offline fallback, realtime chat updates where the existing Supabase policies support them.
5. QA: iPhone Safari, Android Chrome, narrow screens, tablet/desktop regression; verify existing public site and separate control center.
6. Release: test branch review first; merge/deploy only after functional and security checks.

## Important security and integration checks
- Never expose service-role keys in frontend code.
- Verify Row Level Security policies for orders, profiles, products, seller applications and messages.
- Do not claim chat is realtime until Supabase Realtime subscription and authorization are tested.
- Do not invent delivery charges or payment methods; use configured backend values.
- Native app-store packaging is a separate later step; this workstream starts with an installable PWA that works on iPhone and Android.

## Current status
- Work is isolated on the `mobile-app` branch; production `main` is untouched.
- PWA manifest now references the dedicated app icon.
- Full mobile interaction and device QA remain to be implemented and verified.
