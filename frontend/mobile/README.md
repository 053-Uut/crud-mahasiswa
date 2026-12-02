# Frontend Flutter — Data Mahasiswa

Aplikasi mobile-first berbasis Flutter (Material 3, tema biru-putih) untuk mengelola
data mahasiswa melalui REST API.

## Menjalankan

Pastikan backend sudah berjalan di `http://localhost:3000`.

```bash
flutter pub get
flutter run -d chrome --web-port=5000
```

Alamat API default: `http://localhost:3000/api`. Ubah dengan:

```bash
flutter run -d chrome --web-port=5000 --dart-define=API_BASE_URL=http://localhost:3000/api
```

## Struktur `lib`

- `config/` — konfigurasi alamat API.
- `models/` — model `Mahasiswa`.
- `services/` — komunikasi HTTP dan penanganan error.
- `state/` — `MahasiswaStore` sebagai sumber data bersama Dashboard dan daftar.
- `pages/` — shell + bottom navigation, Dashboard, daftar, detail, form tambah/edit.
- `widgets/` — komponen UI yang dapat dipakai ulang.
- `utils/` — transisi halaman dan logika filter.
- `theme/` — tema dan palet warna.

## Pengujian

```bash
flutter analyze
flutter test
```

Uji integrasi dengan backend aktif:

```bash
flutter test test/api_integration_test.dart --dart-define=RUN_API_TEST=true
```

Dokumentasi lengkap ada di `../../README.md`.
