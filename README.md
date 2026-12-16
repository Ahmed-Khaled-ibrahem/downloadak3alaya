<div align="center">

<img src="assets/images/logo.png" alt="Downloadak 3alaya logo" width="96" />

# Downloadak 3alaya · داونلودك عليا

**A bilingual (Arabic / English) catalogue and ordering web app, built with Flutter and Supabase.**

Customers browse a library of titles, fill a cart measured in gigabytes, and order it for delivery on a hard drive.

![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-Postgres%20%7C%20Auth%20%7C%20Realtime-3FCF8E?logo=supabase&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod%203-4B5EAA)

[Live site](https://downlodak3alaya.eg-app.online/)

</div>

![Home page](docs/screenshots/home.jpg)

| Catalogue (English, dark) | Catalogue (Arabic, right-to-left, light) |
|---|---|
| ![Catalogue in English](docs/screenshots/catalogue.jpg) | ![Catalogue in Arabic](docs/screenshots/catalogue-arabic.jpg) |

## The idea

Many people would rather receive a large library on a hard drive than download it over a slow or limited connection. That makes this an unusual shop: the price depends on **size in GB**, and the cart has to **fit on a disk**.

## Features

**For customers**

- Browse by category and genre, with recently added, top rated and frequently ordered rows
- Search that ignores Arabic spelling variants (`أ / إ / آ / ا`, `ة / ه`, `ى / ي`, diacritics)
- Filter by category, genre and quality, sort five ways, and share the result as a link
- Cart with live total size, price and a breakdown by category
- Warning when the cart is close to the real usable space of a 250 GB to 4 TB drive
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
    UI["Views"] --> P["Riverpod providers"]
    P --> R["Repositories and services"]
    P --> S[("Supabase")]
    R --> S
    S -- "Realtime: cart, favourites, orders" --> P
```

```text
lib/
├── app/         app setup, router, theme, shared helpers
├── const/       categories, genres and qualities
├── model/       data models
├── providers/   Riverpod state, grouped by feature
├── repo/        database access
├── service/     authentication and profile
└── view/        screens and widgets, grouped by feature
```

**Details worth a look**

- [`filter_provider.dart`](lib/providers/items/filter_provider.dart) and [`item_filter.dart`](lib/model/item_filter.dart): filters kept in sync with the URL
- [`filtered_items_provider.dart`](lib/providers/items/filtered_items_provider.dart): Arabic text normalization for search
- [`show_harddisk_alert/`](lib/view/cart/show_harddisk_alert): advertised versus usable disk capacity
- [`cart_provider.dart`](lib/providers/cart/cart_provider.dart): cart synced across devices with Supabase Realtime

## Run it locally

You need Flutter 3.47 or newer and Chrome.

```bash
git clone https://github.com/Ahmed-Khaled-ibrahim/downloadak3alaya.git
cd downloadak3alaya
cp .env.example .env        # then fill in your Supabase URL and publishable key
flutter pub get
flutter run -d chrome --dart-define-from-file=.env
```

To use your own backend, create a Supabase project and put its URL and publishable key in `.env`. The app expects these objects, which are not yet provided as migrations:

- **Tables:** `items`, `frequent_items`, `profiles`, `cart_items`, `favourites`, `orders`, `order_items`, `global`, `withdrawals`
- **Functions:** `create_order_with_items`, `cart_category_summary`, `get_item_stats`

Check and test:

```bash
flutter analyze
flutter test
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
