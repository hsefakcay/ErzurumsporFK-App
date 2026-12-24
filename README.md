<div align="center">

<img src="assets/images/erzurumspor_logo.png" alt="Erzurumspor FK" width="120"/>

# Erzurumspor FK — Fan App

**Dadaşların cebindeki kulüp · The club in every Dadaş's pocket**

A fan-made concept app that brings Erzurumspor FK's news, fixtures, squad, store and club life together in one dark-and-gold mobile experience — always in sync with the club's own website.

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Cloud_Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Tests](https://img.shields.io/badge/tests-141_passing-2EA043?style=for-the-badge&logo=githubactions&logoColor=white)](test)
[![Season](https://img.shields.io/badge/season-2026%2F27-F2CA50?style=for-the-badge)](#)

<img src="docs/screenshots/home.jpg" width="200" alt="Ana sayfa"/>&nbsp;
<img src="docs/screenshots/results.jpg" width="200" alt="Sonuçlar"/>&nbsp;
<img src="docs/screenshots/shop.jpg" width="200" alt="Mağaza"/>&nbsp;
<img src="docs/screenshots/wallpapers.jpg" width="200" alt="Duvar kağıtları"/>

</div>

> [!IMPORTANT]
> This is an **unofficial, fan-made concept app** with **no official affiliation** with Erzurumspor FK. The club name, crest and related marks belong to their respective owners.
> Bu uygulama bir taraftar tarafından geliştirilen **konsept** bir uygulamadır; **kulüple resmi bir bağı yoktur.**

---

## 💡 Why this app?

The club already publishes great content — news, squad photos, board members, facilities and a store. It is just scattered across websites that were never built for a phone. This app puts all of it in one place, **without asking the club to maintain anything new**:

- 📰 A story posted on **erzurumsporfk.org** appears in the app within minutes — no second CMS, no double entry.
- 🛍️ Every jersey links straight to its page on **ErzStore**, so the app drives traffic to the official store.
- ⚽ Fixtures, results and standings follow the current season on their own.
- ✈️ No signal at the stadium? The last loaded news, matches and squad are still there.

---

## ✨ Features

| | Feature | What you get |
|---|---|---|
| 🏠 | **Home** | The next match with a countdown (or today's result) first, then the latest club stories |
| 📰 | **News** | Live from the club website: the full archive with category filters (Maç, Transfer, Sağlık Raporu…) and endless scrolling, article view, sharing and a link to the original post |
| 📅 | **Season Centre** | Next match with a **Passo ticket button**, upcoming fixtures, this season's league and cup results, and the top five of the Süper Lig table |
| 👥 | **Squad** | The 2026-27 first team (26 players), technical staff and support staff, ordered like the club website |
| 🛍️ | **Store** | The 2026-27 match jerseys as full-bleed posters; one tap opens that exact product on ErzStore |
| 🏛️ | **Board** | The president and all 16 board members with photos and roles |
| 🏟️ | **Facilities** | Club training ground gallery (19 photos) and the High Altitude Camp Centre on Palandöken |
| 🖼️ | **Wallpapers** | Six club wallpapers browsed like stories (tap or swipe), saved straight to your gallery |
| ✈️ | **Offline mode** | The last loaded news, fixtures, results, table and squad stay available, with a clear "offline" banner |
| 📲 | **Social & Contact** | One tap to the club's channels, phone and e-mail |

Screens show clear **loading and error** states, and the native launch screen blends into the animated splash without a white flash.

---

## 📸 Screenshots

<div align="center">

| Splash | Home | Fixtures |
|:---:|:---:|:---:|
| <img src="docs/screenshots/splash.jpg" width="220" alt="Açılış"/> | <img src="docs/screenshots/home.jpg" width="220" alt="Ana sayfa"/> | <img src="docs/screenshots/fixture.jpg" width="220" alt="Fikstür"/> |
| **Results** | **Standings** | **Squad** |
| <img src="docs/screenshots/results.jpg" width="220" alt="Sonuçlar"/> | <img src="docs/screenshots/standings.jpg" width="220" alt="Puan durumu"/> | <img src="docs/screenshots/squad.jpg" width="220" alt="Kadro"/> |
| **All news** | **Article** | **Store** |
| <img src="docs/screenshots/all_news.jpg" width="220" alt="Tüm haberler"/> | <img src="docs/screenshots/news.jpg" width="220" alt="Haber detayı"/> | <img src="docs/screenshots/shop.jpg" width="220" alt="Mağaza"/> |
| **Board** | **Facilities** | **Wallpapers** |
| <img src="docs/screenshots/board.jpg" width="220" alt="Yönetim kurulu"/> | <img src="docs/screenshots/facilities.jpg" width="220" alt="Tesisler"/> | <img src="docs/screenshots/wallpapers.jpg" width="220" alt="Duvar kağıtları"/> |

<img src="docs/screenshots/drawer.jpg" width="220" alt="Menü"/>

</div>

---

## 🌐 Where the data comes from

```mermaid
flowchart LR
    WP["erzurumsporfk.org<br/>WordPress REST API"] -->|news · board · facilities| APP(("Fan App"))
    TSDB["TheSportsDB"] -->|fixtures · results · table| APP
    FS[("Cloud Firestore")] -->|players · staff| APP
    APP -->|"Hemen Al"| STORE["erzurumsporfkstore.org"]
    APP -->|"Bilet Al"| PASSO["Passo"]
```

| Source | Used for | Notes |
|---|---|---|
| **Club website** — `erzurumsporfk.org/wp-json/wp/v2` | News, board of directors, facilities | Read live; the newest post becomes the featured story. Images load directly from the site. |
| **[TheSportsDB](https://www.thesportsdb.com/)** — free key `123` | Fixtures, results, league table | Team `134272`, league and season resolved at runtime. The free key allows about 10 requests in a short burst, so played matches ship with the app and responses are reused from disk. |
| **Cloud Firestore** — `teams/erzurumspor/{players,staffs}` | Squad and staff | Synced from [`tool/firestore/squad.json`](tool/firestore/squad.json) with one command (see below). |
| **ErzStore** — `erzurumsporfkstore.org` | Store showcase | Curated jersey list with deep links; no prices, no checkout in the app. |

---

## 🏗️ Architecture

**Clean Architecture + Repository Pattern.** Pages depend only on interfaces; concrete repositories are wired by hand in `main.dart` (no DI package).

```
lib/
├── core/            # constants (AppUrls, ClubSiteApi, SportsDbApi…), theme, HTML/Turkish text & date helpers
├── data/
│   ├── offline/        # OfflineHttpClient, DiskStore, ResultsArchive
│   └── repositories/   # WordPressNews/Club, FirebaseSquad, Match & Standings (TheSportsDB), StaticShop, Mock*
├── domain/
│   ├── models/         # NewsArticle, NewsPage, Match, MatchResults, LeagueInfo, Standing, Player, StaffMember, BoardMember, Facility, Product
│   └── repositories/   # I*Repository interfaces
└── presentation/
    ├── pages/          # home, all_news, news_detail, fixture, squad, shop, board, facilities, wallpapers, about, splash
    └── widgets/        # app bar, bottom nav, drawer, loading/empty/error views
tool/
├── firestore/       # squad.json + sync_squad.mjs (dependency-free Node script)
├── sportsdb/        # update_results.mjs — refreshes the bundled match results
└── wallpapers/      # build.sh — turns design/wallpapers into phone-sized WebP
test/                # 29 test files · models, parsers, repositories, widgets
```

**Highlights**
- **No backend to run.** The club website *is* the CMS; Firestore only holds the squad.
- **Defensive parsing.** HTML is turned into clean text, WordPress pages are parsed into typed models, and every network call fails soft into an empty state.
- **Offline first aid.** Successful API responses are written to disk and served when the network, the server or the API limit fails.
- **Caching.** News and match data are cached for 10 minutes in memory, board/facility pages for the session; failures are never cached.
- **Design tokens everywhere.** Colors, spacing, radii and type come from `AppColors`, `AppSpacing`, `AppRadius` and `AppTextStyles`.

---

## 🎨 Design

A custom **Prestige Dark** theme built on Material 3 tokens, inspired by the club's gold, sky blue and navy.

| Token | Color | Usage |
|---|---|---|
| `primary` | ![#F2CA50](https://placehold.co/15x15/F2CA50/F2CA50.png) `#F2CA50` | Gold — CTAs, highlights |
| `primaryContainer` | ![#D4AF37](https://placehold.co/15x15/D4AF37/D4AF37.png) `#D4AF37` | Gold gradients |
| `secondary` | ![#AFC8F0](https://placehold.co/15x15/AFC8F0/AFC8F0.png) `#AFC8F0` | Sky blue — secondary accents |
| `surface` | ![#131313](https://placehold.co/15x15/131313/131313.png) `#131313` | Near-black background |

Typography: **Lexend** for headlines and labels, **Inter** for body text.

---

## 🛠️ Tech Stack

| Area | Packages |
|---|---|
| Framework | Flutter 3.50 · Dart 3.14 · `material_ui` |
| Data | `http` · `cloud_firestore` · `firebase_core` |
| UI | Lexend + Inter (bundled) · `cached_network_image` · `font_awesome_flutter` |
| Device | `url_launcher` · `share_plus` · `gal` · `path_provider` |
| Quality | `flutter_lints` · `flutter_test` (with `http/testing` mocks) |

---

## 🚀 Getting Started

**Prerequisites:** Flutter `3.50+`, Xcode (iOS) or Android Studio.

```bash
git clone https://github.com/hsefakcay/ErzurumsporFK-App.git
cd ErzurumsporFK-App
flutter pub get
flutter run
```

The Firebase client configuration (`lib/firebase_options.dart`) is included; access is protected by Firestore/Storage rules — public read, writes only for users with the `admin` custom claim.

### Updating the squad

Edit [`tool/firestore/squad.json`](tool/firestore/squad.json), then:

```bash
# Dry run — reads Firestore and prints what would be added, updated or deleted
node tool/firestore/sync_squad.mjs

# Apply — one atomic batch; needs a service account key kept OUTSIDE the repo
GOOGLE_APPLICATION_CREDENTIALS=~/keys/erzurumspor-app.json node tool/firestore/sync_squad.mjs --apply
```

### Updating match results

```bash
# Adds newly played matches to assets/data/results.json; waits between requests
node tool/sportsdb/update_results.mjs
```

### Quality checks

```bash
flutter analyze
flutter test
dart format lib test   # line width 100
```

---

## 🗺️ Roadmap

Next up: pull-to-refresh and live score updates, a ticket guide page and simple match details. Goal notifications and a match-day screen for club staff are planned for after the club's approval. See **[ROADMAP.md](ROADMAP.md)** for the full plan.

---

## 🤝 Contributing

1. Branch off `main`: `feature/…`, `fix/…`, `chore/…`, `docs/…`, `refactor/…`, `test/…`
2. Use [Conventional Commits](https://www.conventionalcommits.org/) — `feat: add news detail page`
3. Keep `flutter analyze` clean and `flutter test` green
4. Open a pull request into `main`

---

<div align="center">

**Hüseyin Sefa Akçay**

[![GitHub](https://img.shields.io/badge/GitHub-hsefakcay-181717?style=for-the-badge&logo=github)](https://github.com/hsefakcay)

Made with 💙🤍 by a fan, for **Erzurumspor FK** fans — not an official club product.

⭐ Star the repo if you'd like to see it on the pitch!

</div>
