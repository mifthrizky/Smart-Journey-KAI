<div align="center">

<img src="assets/branding/jelajah_app_icon_1024.png" alt="Jelajah Nusantara App Icon" width="88" />

# ✦ Jelajah Nusantara ✦

**Smart Journey & Gamification Ecosystem for Access by KAI**

*Turning every kilometer of rail travel into an interactive, rewarding story.*

<p>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47.8-4F46E5?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.47.8" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.13.7-2563EB?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.13.7" /></a>
  <a href="https://flame-engine.org"><img src="https://img.shields.io/badge/Flame-1.35.1-7C3AED?style=flat-square" alt="Flame 1.35.1" /></a>
  <a href="https://riverpod.dev"><img src="https://img.shields.io/badge/Riverpod-3.3.2-0EA5E9?style=flat-square" alt="Riverpod 3.3.2" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-10B981?style=flat-square" alt="MIT License" /></a>
  <a href="https://mifthrizky.github.io/jelajah-nusantara-smart-journey/"><img src="https://img.shields.io/badge/Live_Demo-GitHub_Pages-F59E0B?style=flat-square&logo=githubpages&logoColor=white" alt="Live Demo" /></a>
</p>

<p>
  <a href="#overview">Overview</a> ·
  <a href="#purpose">Purpose</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#tech-stack">Tech Stack</a> ·
  <a href="#getting-started">Setup</a> ·
  <a href="#license">License</a>
</p>

</div>

---

<a id="overview"></a>

## ◈ What Is This Project?

**Jelajah Nusantara** is an interactive, **frontend-only Flutter prototype** designed to elevate the passenger experience on **Access by KAI** through a unified **Smart Journey** and **Gamification** ecosystem.

Instead of treating a train booking as a one-off transaction, the prototype connects every stage of the rail journey—from active ticket management and personalized preferences to a live onboard companion, arrival celebrations, loyalty rewards, and playable in-journey mini-games—into a single cohesive mobile experience.

> [!NOTE]
> **Frontend Pitching Prototype** — All train schedules, live GPS/progress telemetry, `Poin Rail`, rewards, referrals, and `RailFood` partner offers run on deterministic local simulation data with versioned local persistence. No backend server, authentication, payment gateway, live KAI API, or external AI API is required.

---

<a id="purpose"></a>

## ◈ What Is It Used For?

Jelajah Nusantara is built for **product pitching, stakeholder demos, and digital customer-lifecycle validation**:

- **End-to-End Customer Lifecycle Demo** — Demonstrates the full *Assist → Accompany → Recognize → Reward → Re-engage* loop in a repeatable, self-contained app.
- **Business Model Canvas (BMC) Validation** — Validates digital value propositions, partner offer vertical slices (`RailFood` & merchant vouchers), loyalty retention mechanics (`Paspor Harian`, streaks, daily missions, badges, challenges), and local engagement event logging.
- **Playable Onboard Entertainment** — Shows how lightweight rail-themed mini-games (`Rail Adventure` and `Rail Rush`) can turn travel downtime into loyalty progression.

### Customer Journey Flow

```text
Tiket Saya ──▸ Smart Journey ──▸ Home & Journey Assistant (Loko)
      │
      ▼
Live Journey ──▸ Station Guide & RailFood ──▸ Achievement Unlocked
      │
      ▼
Rewards Wallet ──▸ Jelajah Nusantara (Paspor Harian · Koleksi · Mini-Games)
      │
      ▼
Re-engagement ──▸ Saved Next-Trip Inspiration
```

### Core Modules

| Module | Route | Highlights |
|---|---|---|
| **Home** | `/home` | Passenger dashboard, active trip shortcut, `Poin Rail` balance, exploration progress, and `Game Perjalanan` entry |
| **Tiket Saya** | `/tickets` | Boarding pass, demo e-ticket, Smart Journey preferences, and interactive onboard facility cards |
| **Journey Assistant** | `/assistant?source=...` | Contextual **Loko** companion with deterministic responses tailored to the originating screen |
| **Live Journey** | `/journey/live` | Real-time simulated route map, speed/distance telemetry, station timeline, Station Guide, reminder, and `RailFood` demo |
| **Achievement Unlocked** | `/journey/achievement` | Full-screen arrival celebration unlocking distance milestones, city medallions, and journey rewards idempotently |
| **Rewards Wallet** | `/rewards` | Available, locked, and redeemed benefits (`Free Meal`, `Priority Boarding`, merchant perks) with redemption confirmation |
| **Jelajah Nusantara** | `/jelajah?section=today\|explore\|collection` | Loyalty hub combining `Paspor Harian` check-in streaks, daily missions, exploration tabs, badges, challenges, and games |
| **Rail Adventure** | `/games/train-runner` | Flame-powered endless runner with locomotive skins, city themes, jump/duck/boost controls, coins, and route missions |
| **Rail Rush** | `/games/puzzle-jalur` | 5-level rotating-track puzzle with interactive tutorial, timer, hints, combos, `Daily Rail`, and collectible stamps |
| **Account** | `/account` | Customer lifecycle center, loyalty summary, saved activities, and one-tap safe demo reset |

*Unknown routes resolve to a branded recovery page with direct navigation back to Home.*

---

<a id="screenshots"></a>

## ◈ Page Screenshots

Captured at iPhone 16 portrait proportions (`393×852` logical px).

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/01-home.png" alt="Home Dashboard" width="220" /><br/>
      <b>Home</b><br/>
      <sub><code>/home</code> · Active trip, Poin Rail &amp; hub</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/02-tiket-saya.png" alt="Tiket Saya" width="220" /><br/>
      <b>Tiket Saya</b><br/>
      <sub><code>/tickets</code> · Boarding pass &amp; Smart Journey</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/03-journey-assistant.png" alt="Journey Assistant" width="220" /><br/>
      <b>Journey Assistant (Loko)</b><br/>
      <sub><code>/assistant</code> · Contextual travel guidance</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/04-live-journey.png" alt="Live Journey" width="220" /><br/>
      <b>Live Journey</b><br/>
      <sub><code>/journey/live</code> · Map, speed &amp; timeline</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/05-station-guide.png" alt="Station Guide and RailFood" width="220" /><br/>
      <b>Station Guide &amp; RailFood</b><br/>
      <sub>Next-stop info &amp; partner offer slice</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/06-achievement.png" alt="Achievement Unlocked" width="220" /><br/>
      <b>Achievement Unlocked</b><br/>
      <sub><code>/journey/achievement</code> · Arrival milestone</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/07-rewards-wallet.png" alt="Rewards Wallet" width="220" /><br/>
      <b>Rewards Wallet</b><br/>
      <sub><code>/rewards</code> · Redeemable journey perks</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/08-jelajah-today.png" alt="Jelajah Hari Ini" width="220" /><br/>
      <b>Jelajah · Hari Ini</b><br/>
      <sub><code>/jelajah?section=today</code> · Paspor Harian</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/09-jelajah-explore.png" alt="Jelajah Eksplorasi" width="220" /><br/>
      <b>Jelajah · Eksplorasi</b><br/>
      <sub><code>/jelajah?section=explore</code> · Milestones &amp; games</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/10-rail-adventure.png" alt="Rail Adventure Game" width="220" /><br/>
      <b>Rail Adventure</b><br/>
      <sub><code>/games/train-runner</code> · Flame endless runner</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/11-rail-rush.png" alt="Rail Rush Game" width="220" /><br/>
      <b>Rail Rush</b><br/>
      <sub><code>/games/puzzle-jalur</code> · Track rotation puzzle</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/12-account.png" alt="Account Lifecycle Center" width="220" /><br/>
      <b>Account</b><br/>
      <sub><code>/account</code> · Lifecycle center &amp; demo reset</sub>
    </td>
  </tr>
</table>

---

<a id="tech-stack"></a>

## ◈ Tech Stack

| Layer | Technology | Usage |
|---|---|---|
| **Framework** | Flutter `3.47.8` | Cross-platform UI targeting Web & Android |
| **Language** | Dart `3.13.7` (`sdk: ^3.10.7`) | Strongly typed application & game logic |
| **State Management** | `flutter_riverpod` `^3.3.2` | Shared session state, controllers, and reactive UI |
| **Navigation** | `go_router` `^17.5.0` | Declarative routing with Web hash URL support (`/#/tickets`) |
| **2D Game Engine** | `flame` `^1.35.1` | Gameplay loop, parallax themes, physics, and sprites in **Rail Adventure** |
| **Audio** | `audioplayers` `^6.7.1` | Local background music and sound effects for both mini-games |
| **Local Storage** | `shared_preferences` `^2.5.5` | Versioned local persistence (`jelajahNusantara.v2`, `railRush.v2`) |
| **Visuals & Motion** | `CustomPainter` & Flutter Animations | Native route maps, track boards, gauges, and transitions |
| **Typography & Assets** | Nunito + WebP | Lossy WebP panoramas & lossless WebP sprites/badges for lean bundles |
| **CI/CD & Hosting** | GitHub Actions · Vercel · GitHub Pages | Automated analyze, test, Web release build, and deployment |

---

<a id="getting-started"></a>

## ◈ Getting Started

### Prerequisites

- **Flutter SDK** `3.47.8` (or compatible Dart SDK `^3.10.7`)
- **Google Chrome** (for Web preview) or an **Android emulator / device**

### 1. Clone & Install Dependencies

```bash
git clone https://github.com/mifthrizky/jelajah-nusantara-smart-journey.git
cd jelajah-nusantara-smart-journey
flutter pub get
```

### 2. Run Locally

```bash
# Run on Chrome (recommended for pitching & mobile viewport simulation)
flutter run -d chrome

# Or run on a connected Android device / emulator
flutter run
```

> [!TIP]
> For the best mobile presentation on Chrome, open DevTools Device Toolbar and set the viewport to **`393×852`** logical pixels (iPhone 16).

### 3. Validate & Test

```bash
flutter analyze --no-pub
flutter test --no-pub
```

Guarded responsive viewports: `360×800`, `390×844`, `393×852`, `430×932`, and Android `1080×2400`.

### 4. Reset Demo State

To reset all local progress cleanly between live pitch runs:

1. Open **Account** (`/account`)
2. Scroll to **Mode Demo** → tap **Atur ulang demo**
3. Confirm to clear journey progress, rewards, wallet state, daily check-ins, Loko chat history, game progress, and event journal, then return to Home

---

<details>
<summary><b>▸ Build, Deployment &amp; BMC Validation Details</b></summary>

<br/>

### Web Deployment (Vercel & GitHub Pages)

- **Primary Web**: Deployed automatically to **Vercel** via `.github/workflows/deploy-vercel.yml` on push to `main` (root `--base-href /`, hash routing enabled). Required repository secrets:
  ```text
  VERCEL_TOKEN
  VERCEL_ORG_ID
  VERCEL_PROJECT_ID
  ```
- **GitHub Pages Fallback**: `.github/workflows/deploy-web.yml` builds and publishes to [GitHub Pages](https://mifthrizky.github.io/jelajah-nusantara-smart-journey/):
  ```bash
  flutter build web --release --no-pub --no-wasm-dry-run \
    --base-href /jelajah-nusantara-smart-journey/
  ```

### Android Release Build & Signing

- **Application ID**: `com.mifthrizky.jelajahnusantara`
- **Version**: `1.0.0+1`
- Configure signing via `android/key.properties` (see `android/key.properties.example`) or environment variables:
  ```text
  JELAJAH_KEYSTORE_PATH
  JELAJAH_STORE_PASSWORD
  JELAJAH_KEY_ALIAS
  JELAJAH_KEY_PASSWORD
  ```
  *(Never commit keystore files or credentials.)*

```bash
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```

### Business Model Canvas (BMC) Scope

- **Validated in Prototype**: End-to-end value proposition, customer relationship lifecycle, simulated partner slices (`RailFood` & merchant vouchers), retention mechanics (`Paspor Harian`, streaks, missions, badges, challenges), and local engagement event journaling.
- **Out of Prototype Scope**: Real KAI operational APIs, user accounts, payment gateways, live partner integrations, and production backend analytics.

</details>

---

## ◈ Team

Developed as a frontend pitching prototype for **Jelajah Nusantara** by:

- **Ega Nugraha Firdaus**
- **Hanifah Nur Habibah**
- **Miftah Rizky Alamsyah**

---

<a id="license"></a>

## ◈ License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for full details.

```text
Copyright (c) 2026 Kyy0x0
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, subject to the MIT License terms.
```
