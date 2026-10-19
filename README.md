# Jelajah Nusantara — Smart Journey & Gamification

> Optimalisasi pengalaman perjalanan pada Access by KAI melalui ekosistem Smart Journey dan gamifikasi untuk meningkatkan engagement dan loyalitas pelanggan.

Jelajah Nusantara adalah prototype aplikasi Flutter yang menyatukan pendamping perjalanan, visualisasi perjalanan, achievement, loyalty journey, serta dua mini-game bertema kereta. Prototype ini dirancang sebagai konsep pengembangan pengalaman digital Access by KAI dari sebelum keberangkatan hingga setelah perjalanan selesai.

![Gambaran produk Jelajah Nusantara](reference/img/00_Jelajah%20Nusantara%20presentation.png)

## Nilai utama

- **Jelajah Nusantara** mencatat progres jarak dan destinasi menjadi milestone, badge, serta reward.
- **Journey Assistant** menghadirkan karakter Loko dengan percakapan dan rekomendasi perjalanan berbasis data demo.
- **Live Journey** memvisualisasikan rute, progres perjalanan, station guide, dan pengingat kedatangan.
- **Achievement** merayakan perjalanan selesai dan memperbarui progres eksplorasi secara idempotent.
- **Rail Adventure** mengubah perjalanan menjadi endless runner dengan skin lokomotif, coin, obstacle, boost, dan pergantian suasana kota.
- **Rail Rush** menghadirkan puzzle rotasi rel lima level dengan timer, hint, combo, rating bintang, Daily Rail, dan badge.

## Alur demo

```text
Home
├── Journey Assistant
└── Live Journey
    ├── Station Guide & reminder
    └── Simulasi tiba di Yogyakarta
        └── Achievement Unlocked
            └── Jelajah Nusantara
                └── Yogyakarta Stage
                    ├── Rail Adventure
                    └── Rail Rush
```

Route utama:

| Fitur | Route |
|---|---|
| Home | `/home` |
| Journey Assistant | `/assistant` |
| Live Journey | `/journey/live` |
| Achievement | `/journey/achievement` |
| Jelajah Nusantara | `/jelajah` |
| Rail Adventure | `/games/train-runner` |
| Rail Rush | `/games/puzzle-jalur` |

## Business Model Canvas

### Key Partners

- **Ekosistem perjalanan:** KAI Group, penyedia transportasi first–last mile, OTA, dan travel ecosystem.
- **Ekosistem pariwisata:** dinas pariwisata, pengelola destinasi, KAI Wisata, hotel, dan attraction partners.
- **Ekosistem loyalty:** KAI Services/RailFood, mitra F&B, merchant, dan UMKM lokal.
- **Ekosistem teknologi:** penyedia AI, payment, dan digital ecosystem.
- **Akademik dan inovasi:** Student Innovation Team Politeknik Manufaktur Bandung.

### Key Activities

- Menghitung jarak dan mencatat destinasi perjalanan.
- Mengelola poin, badge, milestone, achievement, challenge, reward, dan benefit.
- Memberikan rekomendasi perjalanan dan personalisasi berdasarkan preferensi.
- Menyampaikan informasi serta progres perjalanan melalui Live Journey.
- Mengembangkan Rail Adventure dan Rail Rush, location-based content, challenge, serta engagement monitoring.

### Key Resources

- **Platform dan teknologi:** Access by KAI, API dan data infrastructure, location-based services, AI/personalization engine, serta gamification engine.
- **Data:** booking, rute, jadwal, customer journey, data operasional, dan interaksi pelanggan.
- **Loyalty ecosystem:** Railpoin, Access Membership, merchant/reward ecosystem, serta basis pengguna Access by KAI.

### Value Propositions

- Pengalaman perjalanan end-to-end yang lebih personal, interaktif, dan menyenangkan.
- Achievement berdasarkan jarak, destinasi, event, dan milestone.
- Rekomendasi rute serta panduan stasiun/destinasi dalam satu journey assistant.
- Visualisasi progres perjalanan melalui peta interaktif.
- Gamifikasi berbasis lokasi yang mendorong eksplorasi, engagement, dan perjalanan berulang.
- Reward yang menghubungkan aktivitas digital dengan ekosistem loyalty.

### Customer Relationships

- Pendampingan dan rekomendasi perjalanan personal.
- Journey serta achievement tracking.
- Engagement berbasis event dan post-journey.
- Loyalty reward dan benefit.
- Siklus hubungan: **Assist → Accompany → Recognize → Reward → Re-engage**.

### Channels

- Access by KAI sebagai kanal digital utama.
- Journey Assistant, Live Journey, Jelajah Nusantara, achievement, dan Railpoin di dalam aplikasi.
- Push notification dan personalized journey notification.
- Email dan loyalty campaign.
- Digital touchpoint serta e-boarding di stasiun.

### Customer Segments

- **Segmen utama:** pengguna aplikasi kereta eksisting, pelaku perjalanan antarkota Jawa dan Sumatra, serta frequent traveler.
- **Segmen potensial:** leisure/tourism dan international traveler, pemudik, pengguna muda dan digital-savvy, business/middle-class traveler, serta luxury/VVIP segment.

### Cost Structure

- Pengembangan aplikasi, gamifikasi, AI/personalization, integrasi API, dan pengelolaan data.
- Infrastruktur, operasional, maintenance, serta monitoring sistem.
- Pengembangan konten dan fitur.
- Railpoin, reward, benefit, kampanye pemasaran, serta event activation.

### Revenue Streams

- **Direct/incremental:** pembelian tiket berulang, cross-selling layanan perjalanan tambahan, ancillary travel services, dan partner-based commercial opportunities.
- **Indirect:** customer retention, engagement yang lebih tinggi, peningkatan purchase frequency, dan customer lifetime value.
- Siklus nilai: **pengalaman lebih baik → engagement → retensi → loyalitas → repeat journey → business return**.

## Status prototype

Implementasi saat ini adalah **frontend-only pitching prototype** dengan mock data deterministik dan state lokal. Fitur yang sudah dapat didemokan:

- Home dashboard dan navigasi utama.
- Percakapan Journey Assistant dengan typing indicator.
- Live Journey, Station Guide, reminder, dan simulasi kedatangan.
- Achievement cinematic dan progres Jelajah.
- Badge, milestone, Explore More, dan game selector.
- Rail Adventure yang playable dengan lima skin, coin economy, jump, duck, boost, obstacle, serta tiga tema perjalanan.
- Rail Rush yang playable dengan lima level, timer 60 detik, hint, combo, Daily Rail, rating bintang, persistence lokal, dan reward akhir.
- Layout responsif untuk `360×800`, `390×844`, `393×852` (iPhone 16), dan `430×932` logical pixels.

Prototype belum terhubung ke backend, autentikasi, pembayaran, AI generatif, jadwal kereta langsung, live tracking operasional, akun Access by KAI, atau Railpoin produksi. Seluruh jadwal, posisi, tarif, reward, dan respons assistant harus diperlakukan sebagai data demonstrasi.

## Teknologi

- Flutter dan Dart
- Riverpod untuk state management
- GoRouter untuk navigasi
- Flame untuk gameplay Rail Adventure
- Audioplayers untuk musik dan efek suara lokal
- Shared Preferences untuk progres lokal Rail Rush
- CustomPainter dan Flutter Animation untuk visual serta motion

Tidak ada backend dependency pada repository ini.

## Menjalankan aplikasi

Prasyarat: Flutter SDK yang kompatibel dengan Dart `^3.10.7` dan browser Chrome untuk target Web.

```bash
flutter pub get
flutter run -d chrome
```

Untuk memilih port yang tetap:

```bash
flutter run -d chrome --web-port 56823
```

Build Web release:

```bash
flutter build web --release --no-wasm-dry-run
```

## Validasi

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build web --debug --no-pub --no-wasm-dry-run
```

Target utama prototype adalah Web. Project Android tersedia, tetapi build Android memerlukan versi JDK yang kompatibel dengan Flutter/Gradle pada mesin pengembang.

## Rekaman demo iPhone 16

Repository menyediakan alur rekaman pada viewport `393×852` logical pixels. Panduan lengkap terdapat di [docs/iphone16-recording-runbook.md](docs/iphone16-recording-runbook.md).

```powershell
.\tool\recording\preflight_iphone16.ps1
.\tool\recording\launch_iphone16_session.ps1
```

File rekaman mentah tidak disimpan di Git karena ukurannya besar.

## Struktur project

```text
lib/
├── app/                 # app shell dan routing
├── core/                # theme, constants, dan utilities
├── data/                # model dan mock data
├── features/            # seluruh layar dan game
└── shared/              # state serta reusable widgets
assets/
├── audio/               # musik dan sound effect lokal
├── fonts/               # font lokal
└── images/              # artwork aplikasi dan game
docs/                    # specification, manifest, dan laporan validasi
reference/               # gambar, HTML, teks, dan video referensi
test/                    # unit, widget, flow, dan responsive tests
tool/recording/          # preflight serta konfigurasi rekaman demo
```

## Dokumentasi

- [Design specification](docs/design-spec.md)
- [Page map](docs/page-map.md)
- [Asset manifest](docs/asset-manifest.md)
- [Implementation plan](docs/implementation-plan.md)
- [Phase 6 validation](docs/phase-6-validation.md)
- [Rail Adventure validation](docs/train-runner-validation.md)
- [Rail Rush validation](docs/puzzle-jalur-validation.md)

## Tim

- Ega Nugraha Firdaus
- Hanifah Nur Habibah
- Miftah Rizky Alamsyah

Dikembangkan sebagai frontend prototype untuk kebutuhan pitching dan validasi konsep Jelajah Nusantara.
