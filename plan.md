# NabiganjX — Implementation Plan

## Product direction
NabiganjX হবে নবীগঞ্জ, সিলেটের জন্য বাংলা-প্রথম মাল্টি-ভেন্ডর মার্কেটপ্লেস ফ্রন্টএন্ড। এই ডেলিভারিতে কোনো backend, database, authentication server বা live payment থাকবে না; localStorage-ভিত্তিক cart/wishlist/demo state এবং স্পষ্ট demo-mode notice থাকবে। পরে API, database ও payment integration বসানোর মতো modular structure রাখা হবে।

## Visual exploration
- Editorial Souk — 0.07: স্থানীয় বাজারের উষ্ণতা, হাতে-ছোঁয়া texture এবং premium commerce rhythm একসঙ্গে।
- Quiet Nordic Commerce — 0.05: পরিষ্কার whitespace, কম অলংকার এবং পণ্য-প্রধান hierarchy।
- Civic Utility Bazaar — 0.06: দ্রুত কাজের flow, বেশি status signal এবং utility-first panels।

**Chosen direction: Editorial Souk.**

### Design Movement
Premium editorial commerce with the warmth of a neighborhood bazaar: asymmetric hero compositions, layered paper-like surfaces, restrained gold accents and candid local-market photography.

### Core Principles
1. Local trust first: seller, location, condition and delivery information always visible.
2. Calm premium density: generous spacing and clear hierarchy instead of noisy marketplace clutter.
3. Action clarity: every card has one primary action and one lightweight secondary action.
4. Demo honesty: frontend-only operations are labeled without interrupting the shopping flow.

### Color Philosophy
Deep navy establishes reliability and evening-market sophistication. Champagne gold is reserved for trust moments, price emphasis and focus states. Soft mist background keeps cards readable and gives product imagery room to breathe; leafy green and terracotta act as small local-market accents.

### Layout Paradigm
An editorial rail rather than a single centered grid: left-aligned section intros, horizontal product rails, asymmetric hero split, and dashboard layouts that use a strong side navigation rail. On small screens, the rails collapse into touch-friendly stacked cards.

### Signature Elements
- Navy announcement strip with a slim gold moving ticker.
- Gold “N” market-mark built from two opposing chevrons, used in the logo badge and compact favicon treatment.
- Soft corner labels such as “নবীগঞ্জে জনপ্রিয়” and “ব্যবহৃত · Like New” as trust metadata.

### Interaction Philosophy
Interactions should feel like browsing a well-curated local shop: gentle lift, clear feedback, no aggressive motion. Cart and wishlist actions update immediately in demo mode, with short toast confirmations and persistent localStorage state.

### Animation
Use 180–260ms ease-out transitions for cards, buttons and drawer states; ticker and hero movement are slow and low-contrast. Scroll reveal is opacity + 12px translate only. Respect `prefers-reduced-motion` by disabling looping ticker/hero motion and keeping state changes instantaneous.

### Typography System
Use Hind Siliguri for Bengali headings, labels and body copy; use Inter for Latin prices, metadata and utility text. Headings use 700–800 weight with tight line-height; body uses 400–500; numeric prices use Inter 700 for scanability.

### Brand Essence
The neighborhood marketplace that makes Nabiganj’s everyday commerce feel dependable and close. Personality: warm, assured, enterprising.

### Brand Voice
Headlines sound local and optimistic, CTAs are direct and useful. Examples: “নবীগঞ্জের ভালো জিনিস, এক স্ক্রলে আপনার ঘরে” and “আজই স্থানীয় বিক্রেতার সঙ্গে যুক্ত হোন”.

### Wordmark & Logo
A compact navy square with a champagne-gold “N” formed from two market-stall chevrons, paired with a custom letter-spaced NabiganjX wordmark and a small Bengali descriptor beneath.

### Signature Brand Color
Champagne Gold `#C9A96E`, used sparingly enough to remain ownable and premium.

## Implementation approach
- Plain static HTML5 pages under `/pages/`, shared CSS under `/assets/css/`, shared state and components under `/assets/js/`.
- A single `app.js` owns navigation helpers, demo data, search/filtering, localStorage, cart/wishlist, language toggle, toast, mobile drawer and page-specific bindings.
- `components.js` renders shared header, announcement bar, breadcrumbs, footer, product cards, shop cards and empty states without unsafe HTML interpolation for user-entered values.
- Each required page remains a real HTML entry point with relative links, functional back/home/breadcrumb/footer navigation.
- Product and shop details use query parameters (`product-details.html?id=...`, `shop-details.html?id=...`) while keeping all routes static-host friendly.
- `manus-routes.json` declares the root and all major page paths for the managed preview.
- Responsive breakpoints: compact mobile, tablet, wide desktop. Mobile gets a bottom action rail on product details and a slide-out navigation drawer.

## Page groups
1. Storefront: home, products, product details, categories, shops, shop details, wishlist, cart, checkout.
2. Customer: login, register, orders, tracking, profile.
3. Seller: login, register, dashboard, add product.
4. Operations: admin dashboard, about, contact, help.

## Demo data and behavior
Use realistic Bengali sample names, prices in ৳, condition labels and Nabiganj/Sylhet delivery copy. Cart and wishlist persist to localStorage; checkout simulates COD confirmation only and never claims a real order/payment. Seller/admin forms validate on the client, show demo notices and store no passwords.

## Delivery and verification
- Static development server via `python3 -m http.server 3000` declared through Webdev runtime.
- Verify diagnostics for HTML/CSS/JS, route manifest, key HTTP paths, console-safe code inspection, responsive screenshots for home/products/dashboard and GitHub Pages relative-link readiness.
- Save the completed project to the canonical remote as the delivery checkpoint.
