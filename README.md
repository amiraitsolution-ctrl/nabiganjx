# NabiganjX — নবীগঞ্জের বাজার

NabiganjX is a Bengali-first, premium multi-vendor marketplace frontend for Nabiganj, Sylhet. It is intentionally frontend-only: HTML5, CSS3 and vanilla JavaScript are used, with demo data and browser `localStorage` for the cart and wishlist.

## What is included

The project has a real entry point for every major experience: storefront home, products, product details, categories, shops, shop details, wishlist, cart, checkout, customer auth/profile/orders/tracking, seller auth/dashboard/add-product, and admin dashboard. Shared UI and behavior live in `assets/js/app.js` and `assets/css/style.css`; images live in `images/`; each page remains independently addressable under `pages/`.

The default interface is Bengali, with an `EN / বাংলা` control in the navigation. The current English toggle is intentionally lightweight and focuses on the shared navigation/utility layer while the core marketplace copy stays Bengali-first.

## Run locally

From the project root:

```bash
python3 -m http.server 3000
```

Open `http://localhost:3000/`. A static server is recommended because relative paths, query-string product details and GitHub Pages behavior should be tested over HTTP rather than `file://`.

## Demo-mode limitations

No password is stored in localStorage. Customer/seller login, seller publishing, admin moderation, contact forms and profile updates only show frontend confirmation. Checkout supports a simulated Cash on Delivery flow; bKash, Nagad and online payments are clearly marked future integrations. Order tracking is a demonstration timeline and is prepared for a future Nabiganj Parcel service.

## GitHub Pages deployment

1. Create a GitHub repository and push the project contents to its default branch.
2. In GitHub, open **Settings → Pages**.
3. Choose **Deploy from a branch**, select the default branch and the `/ (root)` folder, then save.
4. Wait for the Pages workflow to publish. Because the project uses relative links and no server-side routing, all root and `/pages/*.html` URLs work on GitHub Pages.
5. If a repository is served below a project subpath, keep the existing relative asset paths unchanged; do not convert them to root-absolute URLs.

## Later backend integrations

A production version should add secure authentication and roles, seller/customer tables, product inventory and moderation, image storage, order/payment records, delivery status webhooks, bKash/Nagad/online payment providers, notification/email service, admin audit logs, commission settlement and real-time Nabiganj Parcel tracking. Those services should replace the local demo state rather than exposing credentials in browser code.

## Project structure

```text
/
├── index.html
├── pages/                 # independent storefront, customer, seller and admin pages
├── assets/css/style.css   # design system, responsive layout and motion
├── assets/js/app.js       # demo data, shared components, routing and interactions
├── images/                # local prototype imagery
├── manus-routes.json      # managed preview route manifest
├── plan.md               # architecture and design direction
├── TODO.md               # delivery outcomes and acceptance criteria
└── README.md
```
