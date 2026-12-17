<div align="center">

<img src="branding/logo.png" alt="Downloadak 3alaya logo" width="96" />

# Downloadak 3alaya · داونلودك عليا

**A bilingual (Arabic / English) catalogue and ordering web app, built with Flutter and Supabase.**

Customers browse a library of titles, fill a cart measured in gigabytes, and order it for delivery on a hard drive.

![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%7C%20Auth%20%7C%20Realtime-3FCF8E?logo=supabase&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod%203-4B5EAA)

[Live site](https://downlodak3alaya.eg-app.online/)

</div>

![Home page in English with the dark theme](docs/screenshots/home.jpg)

| English, dark theme | Arabic, right-to-left, light theme |
|---|---|
| ![Search page in English, filtered by category and sorted by rating](docs/screenshots/catalogue.jpg) | ![The same search page in Arabic](docs/screenshots/catalogue-arabic.jpg) |
| Filters live in the URL, so any search can be shared as a link | The whole layout is mirrored, not only the text |

| Home on a phone | Catalogue on a phone | Item details |
|:---:|:---:|:---:|
| <img src="docs/screenshots/phone-home.jpg" width="240" alt="Home page on a phone"> | <img src="docs/screenshots/phone-catalogue.jpg" width="240" alt="Catalogue on a phone, with prices and ratings"> | <img src="docs/screenshots/phone-item.jpg" width="240" alt="Details of an item on a phone"> |

## The idea

Many people would rather receive a large library on a hard drive than download it over a slow or limited connection. That makes this an unusual shop: the price depends on **size in GB**.

## Features

**For customers**

- Browse by category and genre, with recently added, top rated and frequently ordered rows
- Search that ignores Arabic spelling variants (`أ / إ / آ / ا`, `ة / ه`, `ى / ي`, diacritics)
- Filter by category, genre and quality, sort five ways, and share the result as a link
- Cart with live total size, price and a breakdown by category
- Favourites grouped by category, order history and one-tap reorder
- Email sign-up with a one-time code, and Google sign-in
- Arabic and English with full right-to-left layout, light and dark themes, responsive design

**For admins**

- Catalogue statistics and charts
- Order management with status changes and a WhatsApp shortcut to the customer
- Add, edit and delete items
- Earnings and withdrawal records
- Global price per GB and discount settings

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter (web) |
| State management | Riverpod 3 |
| Navigation | go_router, with filters stored in the URL |
| Backend | Supabase: Postgres, Auth, Realtime, Row Level Security |
| Localization | easy_localization |
| Interface | material_ui, google_fonts, flutter_animate, flutter_svg, video_player |

## How it works

```mermaid
flowchart LR
    UI["Presentation: widgets"] --> P["Presentation: Riverpod notifiers"]
    P --> R["Data: repositories"]
    P --> D["Domain: models and rules"]
    R --> D
    R --> S[("Supabase")]
    S -- "Realtime: cart, favourites, orders" --> R
```

```text
lib/
├── core/        config, router, theme, errors, formatters, shared widgets, site shell
├── data/        Supabase client, error mapping, realtime helpers
└── features/
    ├── auth/        each feature has up to three folders:
    ├── catalog/       data/          repositories, the only code that talks to Supabase
    ├── cart/          domain/        plain Dart models and rules, such as the price
    ├── favourites/    presentation/  notifiers, screens and widgets
    ├── orders/
    ├── profile/
    └── admin/
```

**Rules that keep it clean**:

1. Widgets never import `supabase_flutter`. Only `data/` folders do.
2. Repositories are normal classes given by a provider.
3. Repositories throw typed errors (`AppException`). They never return `[]` to hide a failure.
4. Prices are calculated in one function, `PricingSettings.quoteFor`, and the server has the final word.

**Details worth a look**

- [`item_filter_provider.dart`](lib/features/catalog/presentation/providers/item_filter_provider.dart) and [`item_filter.dart`](lib/features/catalog/domain/item_filter.dart): filters kept in sync with the URL
- [`arabic_normalizer.dart`](lib/features/catalog/domain/arabic_normalizer.dart): Arabic text normalization for search
- [`cart_provider.dart`](lib/features/cart/presentation/providers/cart_provider.dart): cart synced across devices with Supabase Realtime

## Run it locally

You need Flutter 3.47 or newer and Chrome.

```bash
git clone https://github.com/Ahmed-Khaled-ibrahim/downloadak3alaya.git
cd downloadak3alaya
cp .env.example .env        # then fill in your Supabase URL and publishable key
flutter pub get
flutter run -d chrome --dart-define-from-file=.env
```

To use your own backend, put the URL and publishable key of a Supabase project in `.env`. The tables, functions and access rules are in [`supabase/migrations`](supabase/migrations), with made-up items in [`seed.sql`](supabase/seed.sql). To run everything locally, with Docker:

```bash
supabase start
```

The migration was reconstructed from an old dump and from the queries in the app. It is not a copy of the live database, so do not push it to the live project. Compare it with the output of `supabase db pull` first. The later migrations only add to the database and are safe for the live project. Run `20261216000002_place_order.sql` before deploying, because the app needs it to place orders, and `20261216000003_close_old_order_path.sql` after. `20261216000004_protect_roles_and_orders.sql` can run at any time.

Check:

```bash
flutter analyze
```

## Build for production

```bash
flutter build web --release --pwa-strategy none --dart-define-from-file=.env
```

The output is in `build/web`. The release steps, including renaming the main script so browsers do not use an old cached copy, are in [`tobuild.md`](tobuild.md).

## Author

**Ahmed Khaled Ibrahim** 

## Notice

Titles, posters and trademarks shown in the screenshots belong to their respective owners. This repository does not contain any films or series.
