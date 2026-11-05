# Final Demo Checklist — Jelajah Nusantara 1.0.0

## Preflight

- [ ] Gunakan build release, browser zoom 100%, viewport 393×852, dan state demo awal.
- [ ] Pastikan tidak ada DevTools, debug banner, cursor, notifikasi sistem, atau microphone capture.
- [ ] Pastikan musik/SFX aktif dan tidak clipping.
- [ ] Uji cold start: boot shell → Cinematic Departure → Home tanpa white flash.

## Flow pitch

- [ ] Home menampilkan tiket berikutnya, progres, dan Aktivitas Hari Ini.
- [ ] Loko membuka Journey Assistant dan bottom tab tetap mengikuti halaman asal.
- [ ] Tiket Saya membuka e-ticket, preferensi, fasilitas, lalu Live Journey; back kembali ke Tiket.
- [ ] Station Guide membuka, reminder berubah, dan RailFood dapat ditambahkan sekali.
- [ ] Arrival membuka Achievement; +515 KM, milestone, dan reward tidak berlipat saat replay.
- [ ] Rewards Wallet membuka detail dan simulasi penggunaan voucher.
- [ ] Jelajah menampilkan Hari Ini, Eksplorasi, Koleksi, filter kategori, badge, dan challenge.
- [ ] Rail Adventure: pilih skin yang dimiliki, jump, duck, boost, audio, pause, restart, dan city transition.
- [ ] Rail Rush: tutorial, rotasi, hint, route validation, result, campaign, dan Daily Rail.
- [ ] Account menampilkan lifecycle summary dan reset demo hanya berjalan setelah konfirmasi.
- [ ] Setelah reset, Home kembali ke journey aktif dan tidak ada reward/streak/game progress/event tersisa.

## Responsiveness dan lifecycle

- [ ] Tidak ada overflow pada 360×800, 390×844, 393×852, 430×932, dan Android 1080×2400.
- [ ] Background/resume mem-pause audio, timer, dan game dengan benar.
- [ ] Reduced motion menampilkan state final tanpa loop panjang.
- [ ] Keyboard Web dan focus ring tetap dapat digunakan.
- [ ] Offline refresh tetap membuka aplikasi serta state lokal.

## Release gates

- [x] `flutter analyze --no-pub` bersih.
- [x] Seluruh 129 test lulus.
- [x] Web release memakai base href `/jelajah-nusantara-smart-journey/`.
- [x] Web bundle 53.71 MiB; runtime assets ≤30 MB; startup precache ≤1.5 MB.
- [x] Konfigurasi release hanya membaca keystore dari luar repository.
- [ ] APK dan AAB signed memiliki SHA-256 dan signature terverifikasi.
- [ ] APK dipasang pada Android 12+.
- [ ] GitHub Pages dapat dibuka dan hash deep link aman.
- [ ] Working tree hanya memuat perubahan produk yang disengaja sebelum commit/push.

Artefak Android lokal berhasil dikompilasi, tetapi sengaja tetap unsigned sampai
release keystore diberikan:

- APK unsigned: 73.90 MiB, SHA-256 `CA5E05BC0E006A2656F7F76F516461762577376E0EF7B645F4CCB5DB65047F2C`.
- AAB unsigned: 72.20 MiB, SHA-256 `FA0AF23075BD5F5C0A1CF69C7AE7D701A26D5A0FC49419081461827E437CF870`.
- Web ZIP: 33.31 MiB, SHA-256 `D81A6457F864AB90F732B667E3E0BC5908E8F5580C360DF29D05C922D53EF73F`.

## Known limitations

- Data perjalanan, tracking, jadwal, harga, RailFood, reward, Poin Rail, referral, dan Assistant adalah simulasi.
- Persistence hanya lokal dan belum tersinkron ke akun.
- Tidak ada backend, payment, push notification production, KAI API, AI API, atau analytics production.
- Waktu check-in harian mengikuti jam perangkat; production harus memakai waktu server.
