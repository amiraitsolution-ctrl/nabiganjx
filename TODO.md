# NabiganjX — Delivery Outcomes

## 1. Shared storefront shell
- [ ] All pages share the NabiganjX brand identity, navy/gold palette, Hind Siliguri + Inter typography, responsive header, announcement/ticker, mobile drawer, breadcrumbs, footer and demo-mode notice.
- [ ] Home, Back, Breadcrumb and Footer navigation work through relative links with no broken placeholder page.
- [ ] `manus-routes.json` declares the complete static page route set.

## 2. Premium homepage
- [ ] Homepage includes announcement bar, animated breaking-news ticker, logo/header, search, Nabiganj location selector, login/register, wishlist/cart controls, category navigation, promotional hero, featured categories, trending products, new arrivals, second-hand products, local shops, recommendations, offers, seller CTA, delivery CTA, testimonials and footer.
- [ ] Hero and seller campaign use planned visual assets; product imagery is high quality and does not render broken URLs.

## 3. Product discovery and details
- [ ] Products page supports search, category filter, condition filter, price-range inputs and sort controls.
- [ ] Product cards expose product image, seller, rating, price, discount/condition and working wishlist/cart actions.
- [ ] Product details supports multiple thumbnails, title, price, discount, seller information, condition, description, specifications, stock, quantity, add to cart, buy now, heart and share actions, related products and seller products.
- [ ] Used products visibly disclose Like New, Excellent, Good or Fair condition.

## 4. Wishlist, cart and checkout
- [ ] Wishlist and cart work in demo mode and persist through localStorage.
- [ ] Cart supports quantity updates, item removal, subtotal, delivery charge and total.
- [ ] Checkout collects customer name, mobile number and delivery address; COD is available and bKash/Nagad/online payment are clearly marked future placeholders.
- [ ] Order confirmation states that no real payment/order was processed without a backend.

## 5. Shops and categories
- [ ] Categories page presents local marketplace categories with counts and links.
- [ ] Shops page supports shop search/filter and shows shop owner, location, rating, products and delivery cue.
- [ ] Shop details shows a shop profile, seller trust information, products and navigation back to discovery.

## 6. Customer experience
- [ ] Customer login/register/profile pages provide validated frontend-only forms and never store passwords.
- [ ] My Orders shows demo order history; order tracking exposes Processing, Confirmed, Packed, Shipped, Out for Delivery, Delivered and Cancelled states with Nabiganj Parcel-ready wording.
- [ ] Help, Contact and About pages provide complete, non-placeholder customer content.

## 7. Seller experience
- [ ] Seller login/register support shopkeeper, individual seller, home-based entrepreneur, student/young entrepreneur, homemaker and small-business contexts.
- [ ] Seller dashboard includes sales overview, order management, product list, commission overview and profile/shop cues.
- [ ] Add Product validates title, price, stock, category, condition, description and image URL fields; it is clearly marked as a frontend demonstration.

## 8. Admin experience
- [ ] Admin dashboard includes total products, sellers, customers, orders, sales overview, seller approval, product moderation, category management, order management, commission settings, reports and announcement management.
- [ ] Every admin mutation is identified as a frontend demonstration until a secure backend exists.

## 9. Responsive quality and motion
- [ ] Layout works on mobile, tablet, laptop and desktop widths.
- [ ] Hero, ticker, card hover, heart, add-to-cart, scroll reveal, loading skeleton and drawer interactions are lightweight and reduced-motion aware.
- [ ] Forms have accessible labels, visible focus states and meaningful feedback.

## 10. Delivery documentation
- [ ] README explains local run instructions, GitHub Pages deployment, demo-mode limitations and future backend/database/payment integration points.
- [ ] HTTP checks and code inspection show no major missing page, asset or route errors before checkpoint.
