<div align="center">

<img src="assets/images/erzurumspor_logo.png" alt="Erzurumspor FK Logo" width="120"/>


# Erzurumspor FK

**Fan-made Concept App · Taraftar uygulaması (konsept)**


[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.9-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![License](https://img.shields.io/badge/License-MIT-gold?style=for-the-badge)](LICENSE)

</div>

---

> [!IMPORTANT]
> This is an **unofficial, fan-made concept app**. It has **no official affiliation** with Erzurumspor FK.
> Club name, logo and related marks belong to their respective owners.
> Bu uygulama bir taraftar tarafından geliştirilmiş **konsept** bir uygulamadır; **kulüple resmi bir bağı yoktur.**

## 📱 About

**Erzurumspor FK Fan App** is a concept mobile application for Erzurumspor FK supporters, built with Flutter for a premium fan experience. The app keeps supporters connected with their club — from live fixture results to exclusive wallpapers — all wrapped in a sleek dark-mode design inspired by the club's iconic gold and navy colors.

> *"Stay close to the club you love — wherever you are."*

---

## ✨ Features

| Feature | Description |
|---|---|
| 🏠 **Home Feed** | Latest news, upcoming match card, and featured banners |
| 📅 **Fixtures & Standings** | Full match schedule and live league table |
| 👥 **Squad** | Player profiles, head coach card, and support staff list |
| 🛍️ **Club Shop** | Product showcase linking to the club store |
| 🖼️ **Wallpapers** | Download exclusive HD club wallpapers to your device |
| 📲 **Social & Contact** | Quick links to the club's social media channels |

---

## 📸 Screenshots

<div align="center">

| Home | Home | Fixtures |
|------|----------|-------|
| <img width="200" alt="Home" src="https://github.com/user-attachments/assets/ed5d317b-6250-4fe9-8396-1a0658a7ff8e" /> | <img width="200" alt="Home" src="https://github.com/user-attachments/assets/48763206-f502-4a00-b6c0-52045e2f8f23" /> | <img width="200" alt="Fixtures" src="https://github.com/user-attachments/assets/d05dfab6-f2bd-4b43-b452-6519218ce363" /> |

| Standings | Squad | Squad |
|-----------|------|------------|
| <img width="200" alt="Standings" src="https://github.com/user-attachments/assets/04a2188d-c304-4ade-ac68-98f43d3482be" /> | <img width="200" alt="Squad" src="https://github.com/user-attachments/assets/7e8b97b7-7b5f-42ab-9c1b-67de0b8a4235" /> | <img width="200" alt="Squad" src="https://github.com/user-attachments/assets/cc21d8e0-083a-4d1b-b6d3-8ff66534dd00" /> |

| <img width="200" alt="Drawer" src="https://github.com/user-attachments/assets/313af8f3-79ef-49f6-87a0-1c7abaf1a9bc" /> |

</div>

---

## 🏗️ Architecture

The project follows **Clean Architecture** principles with a clear separation of concerns:

```
lib/
├── core/
│   ├── constants/          # App-wide constants (spacing, radius, assets)
│   └── theme/              # Design system (colors, typography, theme)
│
├── data/
│   └── repositories/       # Firebase & mock data sources
│
├── domain/
│   ├── models/             # Pure data models (Player, Match, News…)
│   └── repositories/       # Repository interfaces
│
└── presentation/
    ├── pages/              # Feature screens (home, fixture, squad, shop…)
    └── widgets/            # Shared reusable widgets & drawer
```

### Design Patterns
- **Repository Pattern** — clean data-source abstraction (Firebase ↔ Mock)
- **Widget Composition** — fine-grained, reusable UI components
- **Material Design 3** — full M3 token system with custom dark theme

---

## 🛠️ Tech Stack

### Core
| Package | Purpose |
|---|---|
| [Flutter](https://flutter.dev) | Cross-platform UI framework |
| [Dart 3.9](https://dart.dev) | Language |

### Firebase
| Package | Purpose |
|---|---|
| `firebase_core` | Firebase initialization |
| `cloud_firestore` | News & squad data |
| `firebase_storage` | Media assets |

### UI & UX
| Package | Purpose |
|---|---|
| `google_fonts` | Premium typography |
| `flutter_svg` | Vector icon rendering |
| `cached_network_image` | Efficient image loading & caching |
| `font_awesome_flutter` | Social media icons |

### Utilities
| Package | Purpose |
|---|---|
| `url_launcher` | In-app external links |
| `gal` | Save wallpapers to device gallery |
| `path_provider` | File system access |
| `flutter_cache_manager` | Advanced caching layer |

---

## 🌐 Data Sources & API

Match fixtures and league standings are fetched in real-time from **[TheSportsDB](https://www.thesportsdb.com/)** — a free, community-driven sports data API.

| Data | Endpoint | Details |
|---|---|---|
| Upcoming Matches | `eventsnext.php?id=134272` | Next scheduled matches for Erzurumspor FK |
| Past Results | `eventslast.php?id=134272` | Most recent match results |
| League Info | derived from `eventsnext.php` / `eventslast.php` | League & season resolved dynamically (`LeagueInfo`) |
| League Standings | `lookuptable.php?l={leagueId}&s={season}` | Standings for the team's current league |

```
Base URL: https://www.thesportsdb.com/api/v1/json/123
Team ID:  134272  (Erzurumspor FK)
League:   resolved at runtime (fallback: 4339 — Süper Lig)
```

> 📰 **News & Squad data** are managed via **Cloud Firestore** for real-time updates without requiring an app release.

---

## 🎨 Design System

The app features a custom **Prestige Dark Theme** built on Material Design 3 tokens:

| Token | Color | Usage |
|---|---|---|
| `primary` | ![#F2CA50](https://placehold.co/15x15/F2CA50/F2CA50.png) `#F2CA50` | Gold — CTAs, highlights |
| `secondary` | ![#AFC8F0](https://placehold.co/15x15/AFC8F0/AFC8F0.png) `#AFC8F0` | Blue — secondary actions |
| `surface` | ![#131313](https://placehold.co/15x15/131313/131313.png) `#131313` | Near-black background |
| `goldStart` | ![#D4AF37](https://placehold.co/15x15/D4AF37/D4AF37.png) `#D4AF37` | Gradient start |

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) `>=3.x`
- [Firebase CLI](https://firebase.google.com/docs/cli) configured
- A Firebase project with Firestore & Storage enabled

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/hsefakcay/ErzurumsporFK-App.git
cd ErzurumsporFK-App

# 2. Install dependencies
flutter pub get

# 3. Add your Firebase configuration
# Place google-services.json → android/app/
# Place GoogleService-Info.plist → ios/Runner/

# 4. Run the app
flutter run
```

### Firebase security rules

`firestore.rules` and `storage.rules` allow public reads and restrict writes to users with the `admin` custom claim.

```bash
firebase deploy --only firestore:rules,storage
```

### Quality checks

```bash
flutter analyze
flutter test
```
---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Branch off `main` using a prefix: `feature/…`, `fix/…`, `chore/…`, `docs/…`, `refactor/…`, `test/…`
2. Use [Conventional Commits](https://www.conventionalcommits.org/): `feat: add news detail page`, `fix: …`
3. Make sure `flutter analyze` and `flutter test` pass
4. Open a Pull Request into `main`

See [ROADMAP.md](ROADMAP.md) for planned work.

---

## 👨‍💻 Developer

<div align="center">

**Hüseyin Sefa Akçay**

[![GitHub](https://img.shields.io/badge/GitHub-hsefakcay-181717?style=for-the-badge&logo=github)](https://github.com/hsefakcay)

</div>

---

<div align="center">

Made with ❤️ by a fan, for **Erzurumspor FK** fans — not an official club product

⭐ Star this repo if you like the project!

</div>
