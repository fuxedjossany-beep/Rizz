# RIZZ — Buyer & Seller App

RIZZ is a premium sneaker, fashion and tech marketplace for Angola, built with
Flutter. This repository contains **v1.7.0 of the RIZZ experience**: a unified
account that can shop and sell, a seller workspace fed by the same catalogue and
orders the buyer sees, and the 2026 UI/UX proposal (single entry screen with its
own artwork, light animated launch screen, seller delivery zones and real
promotion codes).

> Design source: [RIZZ on Figma](https://www.figma.com/design/GS5uzsqTikL1NCkYZkuNM5/Untitled?node-id=20-161)
> Auth + seller flow: [node 46-257](https://www.figma.com/design/GS5uzsqTikL1NCkYZkuNM5/Untitled?node-id=46-257)
> UI language: Portuguese (Angola, `pt_AO`) · Currency: Kwanza (`Kz`)

---

## What's included

A fully interactive, offline-first marketplace — not static screens. Every list,
filter, cart operation, checkout, order, setting and seller action is backed by
real state and persisted locally with `SharedPreferences`. Accounts, stores and
photos live on the device: any valid-looking phone/password signs in, a seller
creates a real storefront and publishes products with photos picked from the
phone. No backend or network dependency is required.

### Screens

| Area | Screen | Highlights |
| --- | --- | --- |
| Auth | `splash_screen.dart`, `splash_art.dart` | Light paper launch screen; the “r” appears first, then the rest of the wordmark forms; routes by saved session |
| Auth | `login_screen.dart`, `auth_art.dart` | Single entry: cream bag artwork, Google/Apple with their own local accounts, phone sheet, last-method chip, legal footer |
| Auth | `phone_auth_sheet.dart` | One phone + password sheet that enters or creates the account |
| Home | `home_screen.dart` | Location header, dark filter button, green promo hero, curated rails |
| Explore | `explore_screen.dart` | Search, category chips, price filter, sorting |
| Product | `product_screen.dart` | Gallery, sizes, colours, stock state, wide delivery card, related items |
| Store | `store_screen.dart` | Store cover, rating, follow/unfollow, catalogue |
| Cart | `cart_screen.dart` | Per-store grouping, quantity steppers, coupons, totals |
| Checkout | `checkout_screen.dart` | Step indicator, address, Padrão/Expresso, payment, terms, order placement |
| Orders | `orders_screen.dart`, `order_detail_screen.dart`, `order_success_screen.dart` | History, tracking timeline, reorder, payment summary |
| Favorites | `favorites_screen.dart` | Saved products, empty state |
| Profile | `profile_screen.dart` | Stats, edit profile, menu, sign-out |
| Wallet | `wallet_screen.dart` | Balance, top-up, transaction history with filters |
| Addresses | `addresses_screen.dart` | Add / edit / delete / set default |
| Notifications | `notifications_screen.dart` | Buyer/seller audiences, deep links, read/unread |
| Settings | `settings_screen.dart` | Notification & security preferences (persisted) |
| Coupons | `coupons_screen.dart` | Available offers |
| Help | `help_screen.dart` | FAQ accordions, support |
| Seller | `seller_dashboard_screen.dart` | Revenue, balance, attention list, live store status |
| Seller | `seller_products_screen.dart` | Catalogue inventory, search + filters, edit/restock/pause/delete |
| Seller | `seller_new_product_screen.dart` | Publish with real photos (camera roll), cover choice and stock |
| Seller | `seller_orders_screen.dart` | Buyer orders filtered by store, tabs with counts |
| Seller | `seller_order_detail_screen.dart` | Customer, items, totals, timeline, “Marcar como enviado/entregue” |
| Seller | `seller_finance_screen.dart` | Revenue, escrow, available balance and per-order movements |
| Seller | `seller_store_screen.dart` | Real cover/name/bio/location editing, persisted open/closed toggle |
| Seller | `seller_shipping_screen.dart` | Base delivery fee, free-delivery threshold, store pickup, per-zone fees |
| Seller | `seller_promotions_screen.dart` | Store campaigns with real codes the cart accepts, pause/activate |

### Core capabilities

- **Auth & sessions** — one phone, one account, one entry screen. Google and
  Apple never fall back to the phone form: each opens its own provider account
  saved on this device, links to the single account already here, or creates a
  local “Conta Google”/“Conta Apple”. The phone form lives in a sheet with a
  single “Continuar” that enters or creates the account. A store is a property
  of the account, so comprador/vendedor is just the active surface: switch modes
  without logging out. The account registry (`rizz.accounts.v1`) remembers the
  store created for each account; a new number starts with no store and never
  inherits another merchant's storefront. The last entry method and phone are
  remembered for the chip on the entry screen.
- **Delivery & promotions** — each store keeps its own shipping settings (base
  fee that drives checkout, free-delivery threshold, store pickup, named zones
  with fee and lead time) and its own promotion codes (percent, fixed or free
  delivery). Active seller codes join the platform coupons in the cart and are
  listed on the buyer's Coupons screen; pausing a campaign disables its code.
- **Real stores** — onboarding creates a store with its own id, name, bio,
  location and cover photo; it becomes active immediately and can be edited in
  **A minha loja**. Every store is isolated: seller products and orders are
  filtered by its id, and checkout only blocks articles from the buyer's own
  store.
- **Real photos** — product galleries and store covers are picked from the
  device with `image_picker`, downscaled and stored as data URIs. The same
  `RizzImage` widget renders bundled seed assets and device photos.
- **Seller workspace** — dashboard, live inventory from the shared catalogue
  (edit, restock, pause, delete), real product publishing, buyer orders filtered
  by store, order transitions that update the buyer timeline, and a finance view
  derived from the same orders.
- **Search & discovery** — full-text search, category filtering, price range,
  sorting (relevance, price, rating, newest) and related products.
- **Cart** — line items keyed by product + size + colour, quantity capped by
  current stock, delivery charged once per store, coupon validation.
- **Checkout** — address selection, delivery options, Multicaixa/reference/cash
  and **Saldo RIZZ**, stock validation, wallet debit, transaction record, order
  creation, cart clearing, buyer notification and a success screen.
- **Persistence** — catalogue, cart, favourites, orders, addresses, profile,
  followed stores, notifications, wallet, seller status and settings all survive
  restarts.
- **Localisation** — `flutter_localizations` with `pt_AO`, Portuguese date and
  currency formatting, clamped text scaling for accessibility.

---

## Architecture

Feature-first structure with a thin shared core and a Riverpod state layer.

```
lib/
├── main.dart                 # Bootstraps SharedPreferences + ProviderScope
├── app/
│   ├── app.dart              # MaterialApp.router, theme, locale pt_AO
│   ├── app_router.dart       # GoRouter route map (shell + pushed routes)
│   └── app_shell.dart        # StatefulShellRoute scaffold with cart badge
├── core/
│   ├── theme/                # Colours + Material 3 theme + typography
│   ├── supabase/             # Cloud client, project config and init
│   ├── utils/formatters.dart # Kwanza currency, dates, pluralisation
│   ├── utils/photo_picker.dart # Device photo → compact data URI
│   └── widgets/              # Reusable UI (cards, chips, buttons, nav, sheets)
├── data/
│   ├── models/               # Product, Store, Cart, Order, Address, Coupon…
│   ├── seed_data.dart        # 20 products, 4 seed stores, seed orders/activity
│   ├── seller_data.dart      # SellerOrder adapter over buyer Order
│   └── catalog_repository.dart # Search / filter / sort / related logic
├── features/
│   ├── auth/                 # Splash, single entry screen, phone sheet, painted art
│   ├── seller/               # Seller shell, dashboard, products, orders, finance, store, shipping, promotions
│   └── <area>/               # One folder per buyer screen area
└── state/
    ├── providers.dart        # Catalogue, orders, checkout, wallet, notifications
    ├── auth.dart             # Accounts, entry methods, store creation/editing, mode switching
    ├── preferences.dart      # Shared SharedPreferences provider
    ├── seller_settings.dart  # Per-store shipping zones and promotion codes
    └── seller_providers.dart # Store products and orders derived from buyer state
```

### State management

Riverpod 3 `Notifier` controllers:

| Provider | Responsibility |
| --- | --- |
| `authProvider` | Session, store status/open, active mode (comprador/vendedor) |
| `lastAuthMethodProvider` | Last entry method (Google / Apple / phone) for the entry chip |
| `lastAuthPhoneProvider` | Last phone used on this device, prefills the phone sheet |
| `shippingSettingsProvider` | Per-store free-delivery threshold, pickup and delivery zones |
| `sellerPromotionsProvider` | Per-store promotion codes synced into the coupon catalogue |
| `catalogProductsProvider` | Single catalogue source, persisted (`rizz.catalog.v2`) |
| `storesProvider` | Seed partners + stores created on this device (`rizz.stores.v1`) |
| `cartProvider` | Cart lines, quantities, coupons, totals |
| `favoritesProvider` | Favourite product IDs |
| `ordersProvider` | Buyer orders, per-store statuses, timeline events |
| `addressesProvider` | Address CRUD + default address |
| `profileProvider` | Name, phone, email, wallet balance, points |
| `followedStoresProvider` | Followed store IDs |
| `notificationsProvider` | Buyer/seller notifications with deep links |
| `walletProvider` | Transactions, including checkout debits |
| `settingsProvider` | Notification & security preferences |
| `checkoutProvider` | Stock validation, wallet charge, order + notifications |
| `sellerProductsProvider` | Catalogue products filtered by the active store |
| `sellerOrdersProvider` | Buyer orders projected as `SellerOrder` + transitions |

`SharedPreferences` is injected once in `main.dart` and exposed through
`sharedPreferencesProvider`; persistence keys are namespaced `rizz.*` (for
example `rizz.cart.v1`, `rizz.orders.v2`, `rizz.catalog.v2`, `rizz.stores.v1`,
`rizz.accounts.v1`, `rizz.auth.lastMethod`, `rizz.seller.shipping.v1`,
`rizz.seller.promotions.v1` and `rizz.auth.v3`).

### Routing

`GoRouter` with two `StatefulShellRoute.indexedStack` shells (buyer and seller),
a `refreshListenable` tied to the auth controller, and gates that explain why a
route is unavailable. Detail routes are pushed above the shell.

```
/splash               Launch screen (routes by saved session)
/login                Single entry: art, Google/Apple, phone sheet, last-method chip
/                     Buyer home (buyer shell)
/explore              Explore  (?sort= &category= &focus=1)
/favorites            Favorites
/cart                 Cart
/profile              Profile
/seller               Seller dashboard (seller shell)
/seller/products      Seller products
/seller/products/new  New product (pushed)
/seller/orders        Seller orders
/seller/orders/:id    Seller order detail (pushed)
/seller/finance       Seller finance (pushed)
/seller/shipping      Seller delivery fees, pickup and zones (pushed)
/seller/promotions    Seller coupon campaigns (pushed)
/seller/store         Seller store
/product/:id          Product detail
/store/:id            Store
/checkout             Checkout
/order-success/:id    Order success
/orders               Orders list
/orders/:id           Order detail
/wallet               Wallet
/addresses            Addresses
/notifications        Notifications
/settings             Settings
/coupons              Coupons
/help                 Help
```

---

## Design system

**Palette** (`lib/core/theme/rizz_colors.dart`)

| Token | Value | Use |
| --- | --- | --- |
| `canvas` | `#F4F0E6` | Warm app background |
| `ink` | `#0C1310` | Primary text |
| `orange` | `#E2691C` | Single action accent (primary CTA) |
| `green` | `#14503B` | Deep-green accents |
| `card` | `#FFFFFF` | Surfaces |
| `muted` | `#5F5A50` | Secondary text (6.02:1 on canvas) |
| `mutedLight` | `#6F6A5E` | Tertiary text (≈4.7:1 on canvas) |

**Typography** — bundled `Sora` (display/headings) and `Manrope` (body).

---

## Seed marketplace

- **20 products** across 4 partner stores: Kota Studio, Miuu Tech, Atelier, RIZZ.
- **Prices** in Kwanza, e.g. *Sapatilha Urban 01 — 32 500 Kz*.
- **Stock** is global per product. Kota Studio starts with Urban 01 at 3 units,
  Field 02 at 8, Court 03 at 15, Retro 04 at 0 (sold out) and Rider 05 at 6.
- **Wallet balance** seeded at `286 500 Kz`.
- **Coupons**: `RIZZ10` (10% off), `BEMVINDO` (5 000 Kz off, min 20 000 Kz),
  `FRETEGRATIS` (free delivery).
- Product images are transparent WebP renders; store covers are JPG.
- Seed orders, notifications and wallet transactions are created on first launch
  so the dashboard and finance view have real data to show.
- **Local accounts:** the entry screen offers Google, Apple and phone. Google
  and Apple each open their own local account (or link the single account
  already on the device, or create “Conta Google”/“Conta Apple”) and never show
  the phone sheet. The phone sheet accepts any number with 9+ digits and a
  password with 4+ characters, entering or creating the account for that number.
  The registry keeps the store created for each account; another account never
  inherits it.
- **Create and sell:** open **Abre a tua loja** in Perfil (or switch to seller
  mode), add a cover, name, bio and location, then publish a product with at
  least one photo. The store becomes active immediately and the product appears
  in the buyer catalogue under its own identity.
- **Cross-account purchase:** on phone A create a store and publish a product;
  sign out, sign in with phone B and buy from A's store. Checkout only blocks
  articles whose `storeId` matches the buyer's own store.
- **Seed seller data:** the Kota Studio seed account keeps 5 products with real
  stock states and 4 orders (2 to prepare, 1 on the way, 1 delivered). The
  dashboard and finance screen derive every number from those orders, including
  the `37 000 Kz` available for withdrawal.
- **Photo storage:** picked photos are downscaled to 1280 px at JPEG quality 72
  and saved as data URIs, so a handful of products keeps the local database
  small.
- **UI refresh (v1.2):** Login, Home, Product, Checkout, Seller Resumo and
  Seller Produtos follow the approved proposal. The RIZZ wordmark was removed
  from the top corners; the identity now lives in the centred splash screen.
- **Visual polish (v1.4.1):** no emoji anywhere in the app. Orange is now a
  single action accent — black/ink carries navigation, chips, statuses and
  selected states, and neutrals (`sand`, `canvasDeep`) replace the old orange
  tints on seller, profile, checkout, wallet, coupons, orders and settings.
  The palette orange was also desaturated (`#F26B0F` → `#E2691C`) and the active
  tab is a sand pill instead of an orange one.
- **Symbol diet (v1.4.2):** menus, lists and status cards no longer repeat
  decorative icons. Profile, settings, wallet, seller dashboard, seller store,
  finance, checkout, cart, help and notifications use text + chevron rows
  (`RizzListRow` / `RizzMenuGroup`); icons remain only where they carry an
  action or a unique anchor (back, search, filter, favourite, cart, share,
  security lock). Inline fields also validate per field and state the required
  inputs up front. `mutedLight` moved from `#8A8578` to `#6F6A5E` for contrast.
- **Real marketplace (v1.5.0):** onboarding creates a real, isolated storefront
  with its own id, cover, bio and location; product photos and store covers are
  picked from the device; the seller storefront edits real data and the public
  store URL uses the real id. Every “(demo)” label, review gate, approval
  shortcut and prefilled credential hint was removed from the UI.
- **Single entry and real seller settings (v1.6.0):** the login/sign-up tabs and
  the “Bem-vindo” form were replaced by one entry screen with a painted backdrop
  (smiling orange bag, terracotta sun, arcs, dunes), Google and Apple as primary
  actions, phone in a sheet, a “Última entrada com …” chip and terms/privacy in
  the footer. `/signup` was removed. **Envio e entregas** and **Cupões e
  promoções** are now real per-store screens: the base fee updates the store's
  checkout fee, and active promotion codes are accepted by the cart and listed
  in buyer coupons.
- **Light splash and true provider entries (v1.7.0):** the dark launch screen was
  replaced by off-white paper with faint topographic lines. The “rizz” wordmark
  is painted: the “r” appears alone, then “i”, “z”, “z” form and the orange dot
  slides into place. Google and Apple now have their own flows — they open a
  provider account, attach to the device's single account, or create a local
  provider account, and none of them opens the phone sheet. The entry artwork
  was redrawn to match the brand reference: cream tote with an orange side
  panel, double black handles with grommets, orange smile, sparkles, sun and
  arcs.

All marketplace data is local — there is no backend or network dependency at
runtime. The Supabase client is started when a project is configured, but the
screens do not read or write it yet.

---

## Getting started

Requires Flutter `3.47+` / Dart `3.13+`.

```bash
cd rizz_app
flutter pub get

# Run on Chrome (no Android SDK required)
flutter run -d chrome

# Or on a connected device / emulator
flutter run

# Static release build for the web
flutter build web --release

# Android release APK (requires Android SDK + JDK 17)
flutter build apk --release
```

The release web build is served from `build/web` (for example with
`python -m http.server 8080 --directory build/web`).

The Android APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

### Supabase

The app starts the Supabase client at launch (`lib/core/supabase/`) and falls
back to local-only when the network or the project is unavailable. Nothing in
the current UI depends on it yet: accounts, stores, products and orders still
live in `SharedPreferences`, so the marketplace opens offline.

- **Project:** `https://aoshfdkhecrmtfihzlus.supabase.co`
- **Key:** `sb_publishable_…` in `lib/core/supabase/supabase_config.dart`. It is
  a publishable client key, protected by row level security; rotate it in the
  Supabase dashboard if needed.
- **Another project:** build with
  `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=…`.

The tables are in [`supabase/schema.sql`](supabase/schema.sql): profiles, stores,
products and orders, with RLS and a trigger that creates the profile when a user
signs up. Apply it once in **SQL Editor** on an empty project. Wiring the state
layer to read and write these tables is the next step; the schema already
matches the app's ids and payloads (`text` ids, `jsonb` order items).

> The release build currently uses the **debug signing key** (see
> `android/app/build.gradle.kts`) so it can be sideloaded for testing. Generate a
> proper keystore before publishing to a store.
>
> This app has no native (C/C++) sources, so `ndkVersion` is intentionally left
> unset — the NDK is not required to build it.

### Quality gates

```bash
flutter analyze   # No issues found
flutter test      # 55 tests passing
```

Test coverage includes:

- `formatters_test.dart` — Kwanza currency + date formatting
- `cart_test.dart` — totals, per-store delivery, coupons, quantity limits
- `catalog_test.dart` — search, category/price filtering, sorting, related items
- `seed_data_test.dart` — product/store/category integrity, asset existence, orders, coupons
- `auth_test.dart` — accounts per account key, provider entries creating/linking local accounts, no phone fallback, store creation/editing, persistence, legacy migration
- `marketplace_test.dart` — stock validation, wallet debit, transactions, seller/buyer sync, store isolation
- `seller_settings_test.dart` — per-store shipping settings and seller promotion codes reaching the cart
- `mode_gate_test.dart` — mode gates and in-place switching
- `widget_test.dart` — guest home screen smoke test
- `seller_flow_test.dart` — entry screen → phone sheet → buyer mode → switch to seller → shared products → orders → enviado → entregue

---

## Notes & limitations

- **Auth is local to the device.** The account registry maps an account key to
  its name and store; credentials are not verified against a server. The
  Supabase client is initialised but local accounts do not create Supabase
  sessions yet. Swap `AuthController` for a real API when a backend exists.
- **Stores are real within the app.** Creating a store generates a unique id,
  persists it in `rizz.stores.v1`, and opens selling immediately. There is no
  review step or shared seeded store behind the scenes.
- **Photos stay on the device.** Product and cover photos are stored as data
  URIs inside `SharedPreferences`; there is no upload or CDN yet.
- **Payments are local.** “Saldo RIZZ” really debits the seeded wallet and
  writes a transaction; Multicaixa, reference and cash are recorded as the
  chosen method but never touch the RIZZ balance.
- **Local-first.** State is seeded and persisted locally; wiring to a real API
  would replace `seed_data.dart` / `catalog_repository.dart` and the controllers
  in `state/providers.dart`.
- **Windows desktop build** needs Visual Studio with the "Desktop development
  with C++" workload, which is not installed here.
