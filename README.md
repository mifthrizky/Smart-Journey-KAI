# Jelajah Nusantara — Smart Journey & Gamification

> Optimalisasi pengalaman perjalanan pada Access by KAI melalui ekosistem Smart Journey dan gamifikasi untuk meningkatkan engagement dan loyalitas pelanggan.

Jelajah Nusantara adalah prototype Flutter frontend-only yang mematangkan customer lifecycle dari tiket aktif, personalisasi, pendamping perjalanan, achievement, reward, hingga re-engagement. Seluruh jadwal, tracking, reward, Poin Rail, referral, dan partner offer adalah data simulasi untuk pitching.

## Produk

- **Tiket Saya** menjelaskan konteks perjalanan dan preferensi Smart Journey.
- **Journey Assistant** menghadirkan Loko dengan percakapan deterministik sesuai halaman asal.
- **Live Journey** memvisualisasikan progres, Station Guide, reminder, dan RailFood demo.
- **Achievement & Rewards Wallet** menutup lifecycle recognition–reward secara idempotent.
- **Jelajah Nusantara** menyatukan Paspor Harian, misi, eksplorasi, koleksi, badge, dan challenge.
- **Rail Adventure** adalah endless runner dengan skin lokomotif, coin, jump, duck, boost, tema kota, dan misi.
- **Rail Rush** adalah puzzle rotasi rel lima level dengan tutorial, timer, hint, combo, Daily Rail, dan badge.
- **Account** menjadi lifecycle center sekaligus menyediakan reset aman untuk demo berulang.

```text
Tiket Saya → Smart Journey → Home / Journey Assistant
→ Live Journey → Station Guide / RailFood
→ Achievement → Rewards Wallet
→ Jelajah → Paspor Harian / Koleksi / Rail Adventure / Rail Rush
→ Simpan inspirasi perjalanan berikutnya
```

## Route utama

| Fitur | Route |
|---|---|
| Home | `/home` |
| Journey Assistant | `/assistant?source=home|tickets|liveJourney|jelajah` |
| Tiket Saya | `/tickets` |
| Live Journey | `/journey/live` |
| Achievement | `/journey/achievement` |
| Rewards Wallet | `/rewards` |
| Jelajah — Hari Ini | `/jelajah?section=today` |
| Jelajah — Eksplorasi | `/jelajah?section=explore` |
| Jelajah — Koleksi | `/jelajah?section=collection` |
| Account | `/account` |
| Rail Adventure | `/games/train-runner` |
| Rail Rush | `/games/puzzle-jalur` |

Route tidak dikenal menampilkan halaman error bermerek dengan jalan kembali ke Home.

## Business Model Canvas

Prototype membuktikan bagian BMC yang dapat divalidasi melalui produk digital:

- **Value proposition:** pengalaman perjalanan end-to-end yang personal, interaktif, dan gamified.
- **Customer relationship:** Assist → Accompany → Recognize → Reward → Re-engage.
- **Partner value:** RailFood dan reward merchant direpresentasikan sebagai vertical slice simulasi.
- **Retention:** Paspor Harian, streak, daily mission, badge, challenge, dan inspirasi perjalanan berikutnya.
- **Revenue evidence:** partner offer, reward redemption, dan re-engagement dicatat dalam event journal lokal untuk kebutuhan pitch.

Key Partner, Cost Structure, integrasi operasional, dan revenue production tidak dipalsukan sebagai fitur aktif. Implementasi production nantinya membutuhkan backend, akun, API KAI, payment, analytics, dan persetujuan partner.

## Teknologi dan arsitektur

- Flutter 3.47.8 / Dart 3.13.7
- Riverpod untuk state dan controller
- GoRouter dengan hash routing Web
- Flame untuk Rail Adventure
- Audioplayers untuk audio lokal
- Shared Preferences untuk persistence lokal berversi
- Flutter Animation dan CustomPainter untuk motion serta visual native

Tidak ada backend, login, payment gateway, live KAI API, atau AI API.

## Menjalankan aplikasi

```bash
flutter pub get
flutter run -d chrome
```

Untuk viewport demo iPhone 16 gunakan `393×852` logical pixels. Panduan rekaman ada di [docs/iphone16-recording-runbook.md](docs/iphone16-recording-runbook.md).

## Validasi

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build web --release --no-pub --no-wasm-dry-run \
  --base-href /jelajah-nusantara-smart-journey/
```

Viewport yang dijaga: `360×800`, `390×844`, `393×852`, `430×932`, dan Android `1080×2400`.

## Build dan distribusi

- Package Android: `com.mifthrizky.jelajahnusantara`
- Version: `1.0.0+1`
- Web utama: Vercel melalui `.github/workflows/deploy-vercel.yml`
- Web: [GitHub Pages](https://mifthrizky.github.io/jelajah-nusantara-smart-journey/)
- Fallback workflow: `.github/workflows/deploy-web.yml`

Deployment Vercel berjalan otomatis pada push ke `main` setelah analyzer,
seluruh test, dan build Web release lulus. Tambahkan repository secrets berikut
sebelum menjalankan workflow:

```text
VERCEL_TOKEN
VERCEL_ORG_ID
VERCEL_PROJECT_ID
```

Bundle Vercel dibangun untuk root domain (`--base-href /`) dan tetap memakai
hash routing, sehingga tautan seperti `/#/tickets` aman dibuka langsung.

Signing Android membaca `android/key.properties` atau environment berikut:

```text
JELAJAH_KEYSTORE_PATH
JELAJAH_STORE_PASSWORD
JELAJAH_KEY_ALIAS
JELAJAH_KEY_PASSWORD
```

Gunakan `android/key.properties.example` sebagai template. Keystore dan password tidak boleh dikomit.

```bash
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```

## Reset demo

Masuk ke **Account → Mode Demo → Atur ulang demo**. Konfirmasi akan menghapus journey, reward, wallet, daily check-in, percakapan Assistant, progres Rail Adventure, Rail Rush, serta event journal, menunggu persistence selesai, lalu kembali ke Home.

## Aset

Runtime hanya mendaftarkan aset yang digunakan. Panorama memakai WebP lossy; badge, Loko, skin, dan aset transparan memakai WebP lossless. Master app icon ada di `assets/branding/jelajah_app_icon_1024.png`; sumber PNG desain lama tetap dipertahankan tetapi tidak dibundel.

## Dokumentasi

- [Design specification](docs/design-spec.md)
- [Page map](docs/page-map.md)
- [Asset manifest](docs/asset-manifest.md)
- [Implementation plan](docs/implementation-plan.md)
- [Final demo checklist](docs/final-demo-checklist.md)
- [BMC Smart Journey validation](docs/bmc-smart-journey-validation.md)

## Tim

- Ega Nugraha Firdaus
- Hanifah Nur Habibah
- Miftah Rizky Alamsyah

Dikembangkan sebagai frontend pitching prototype untuk Jelajah Nusantara.
