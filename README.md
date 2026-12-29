# DapurKos (`dapurkos_app`)

Aplikasi mobile Flutter bertema "Katalog Resep Hemat Anak Kos" yang membantu mahasiswa/penghuni kos menemukan resep berdasarkan anggaran harian dan bahan yang tersedia, menyimpan catatan modifikasi resep secara lokal maupun cloud, serta mengelola favorit dan ulasan.

## Fitur Utama
- Autentikasi & Navigasi: Splash screen, alur login/register dengan Firebase Auth (`AuthGate`), serta navigasi utama aplikasi.
- Beranda & Eksplorasi: Quick-picks bahan, dashboard preview, dan pencarian resep terintegrasi TheMealDB API (dengan caching dan penanganan rate limit / HTTP 429).
- Filter Bahan & Detail Resep: Penyaringan resep berdasarkan bahan yang dimiliki serta halaman detail resep lengkap.
- Catatan Modifikasi Pribadi: Penyimpanan catatan modifikasi secara offline menggunakan SQLite (`sqflite`) dan sinkronisasi cloud ke Cloud Firestore.
- Favorit, Ulasan & Status Sinkronisasi: Pengelolaan daftar favorit, pengiriman ulasan ke Firebase, serta indikator status sinkronisasi.
- UI Adaptif & Dark Mode: Antarmuka berwarna dengan dukungan Dark Mode.

## Tech Stack & Arsitektur
- Framework & Bahasa: Flutter & Dart
- State Management: Provider (`RecipeProvider` dan modul pendukung)
- Backend & Penyimpanan: Firebase Auth, Cloud Firestore, dan SQLite (`sqflite`)
- API Eksternal: TheMealDB
- Pengujian & Alat: `flutter analyze`, `flutter test`, dan build rilis Android (APK & AAB)

## Struktur Proyek (Ringkas)
```text
dapurkos_app/
├── android/            # Konfigurasi Gradle & build Android
├── assets/             # Font, ikon, dan aset gambar
├── lib/                # Kode utama (UI, Provider, service API, SQLite/Firestore)
├── test/               # Unit & widget test
├── pubspec.yaml        # Dependensi dan konfigurasi aset
└── README.md
```

## Cara Menjalankan
1. Unduh atau clone repository, lalu masuk ke folder proyek.
2. Jalankan `flutter pub get` untuk memasang dependensi.
3. Pastikan konfigurasi Firebase (`google-services.json`) sudah tersedia di `android/app/`.
4. Jalankan `flutter run` untuk pengujian atau `flutter build apk --release` / `flutter build appbundle --release` untuk build rilis.

## Tim Pengembang
- Rika Aprilianti (241011077)
- Alfiana Muhsin (241011086)
- Ahmad Fauzi Salman (241011092)
