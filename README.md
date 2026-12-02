# CRUD Data Mahasiswa

Aplikasi CRUD Data Mahasiswa menggunakan Flutter dan REST API untuk tugas praktikum
**Pemrograman Berbasis Platform**. Project ini terdiri dari backend Express.js + TypeScript
dengan database MySQL (Laragon) dan frontend Flutter yang berjalan di Chrome.

<p align="center">
  <img src="docs/preview-dashboard.png" width="31%" alt="Dashboard" />
  <img src="docs/preview-data.png" width="31%" alt="Data Mahasiswa" />
  <img src="docs/preview-detail.png" width="31%" alt="Detail Mahasiswa" />
</p>

<p align="center">
  <a href="docs/preview-form.png">Form tambah/edit</a> ·
  <a href="docs/preview-filter.png">Panel filter</a> ·
  <a href="docs/preview-desktop.png">Tampilan Chrome layar lebar</a>
</p>

---

## 1. Fitur Aplikasi

### Dashboard
- Total mahasiswa, jumlah laki-laki, dan jumlah perempuan.
- Jumlah dan sebaran program studi beserta persentasenya.
- Statistik dihitung langsung dari data REST API, bukan data statis.
- Tombol muat ulang dan pull-to-refresh.

### Data Mahasiswa
- Daftar mahasiswa berbentuk kartu (mobile-first).
- Pencarian berdasarkan nama atau NPM.
- Filter program studi dan semester.
- Pilihan program studi: **Informatika**, **Teknik Sipil**, dan **Teknik Industri**.
- Tombol tambah (FloatingActionButton) yang menempel pada area konten,
  sehingga tidak terlalu jauh saat dibuka di Chrome layar lebar.
- Edit dan hapus data langsung dari kartu.
- Dialog konfirmasi sebelum menghapus.

### Detail & Form
- Halaman detail mahasiswa dengan informasi lengkap dan animasi Hero.
- Halaman tambah dan edit dengan pilihan jenis kelamin, program studi, dan semester.
- Notifikasi berhasil/gagal (SnackBar).
- Loading indicator, skeleton, dan tampilan data kosong.
- Validasi input di frontend dan backend.
- Bottom navigation Dashboard dan Data Mahasiswa dengan transisi halus.
- Seluruh operasi CRUD terhubung ke REST API dan MySQL (bukan data statis).

## 2. Teknologi

| Bagian | Teknologi |
| --- | --- |
| Backend | Node.js, Express.js, TypeScript |
| Database | MySQL 8 (Laragon) |
| ORM | Drizzle ORM + Drizzle Kit |
| Validasi | Zod |
| Frontend | Flutter, Dart, Material 3 |
| HTTP Client | package `http` |
| CORS | origin `http://localhost:5000` |

Versi yang dipakai saat pengujian:

- Node.js `v26.1.0`
- npm `11.13.0`
- Flutter `3.47.5` (Dart `3.13.4`)
- MySQL `8.4.3` (Laragon)

## 3. Struktur Folder

```text
crud-mahasiswa/
├── backend/
│   ├── drizzle/                    # File migrasi SQL dari Drizzle Kit
│   ├── src/
│   │   ├── config/env.ts           # Pembacaan konfigurasi .env
│   │   ├── controllers/            # Handler request/response
│   │   ├── db/
│   │   │   ├── index.ts            # Koneksi MySQL + Drizzle
│   │   │   ├── schema.ts           # Schema tabel mahasiswa
│   │   │   └── seed.ts             # Data contoh (opsional)
│   │   ├── middlewares/            # Penanganan error & 404
│   │   ├── routes/                 # Definisi endpoint
│   │   ├── services/               # Logika database
│   │   ├── utils/                  # HttpError
│   │   ├── validators/             # Validasi input dengan Zod
│   │   ├── app.ts                  # Konfigurasi Express + CORS
│   │   └── server.ts               # Entry point server
│   ├── tests/api.test.mjs          # Uji otomatis seluruh endpoint
│   ├── .env.example
│   ├── drizzle.config.ts
│   ├── package.json
│   └── tsconfig.json
├── frontend/mobile/
│   ├── lib/
│   │   ├── config/api_config.dart      # Alamat REST API
│   │   ├── models/mahasiswa.dart       # Model data
│   │   ├── services/                   # MahasiswaService + ApiException
│   │   ├── state/mahasiswa_store.dart  # Sumber data bersama Dashboard & daftar
│   │   ├── pages/
│   │   │   ├── main_shell.dart         # Bottom navigation
│   │   │   ├── dashboard_page.dart     # Statistik dari API
│   │   │   ├── mahasiswa_list_page.dart# Pencarian + filter
│   │   │   ├── mahasiswa_detail_page.dart
│   │   │   └── mahasiswa_form_page.dart
│   │   ├── widgets/                    # Header, card, filter, dialog, dll.
│   │   ├── utils/                      # Transisi halaman + logika filter
│   │   ├── theme/app_theme.dart        # Tema biru-putih Material 3
│   │   └── main.dart
│   ├── test/                           # Unit, widget, dan uji integrasi API
│   └── pubspec.yaml
├── docs/                               # Screenshot pratinjau
├── .gitignore
└── README.md
```

## 4. Prasyarat

Pastikan tools berikut sudah terinstal:

1. **Node.js** dan npm.
2. **Flutter SDK** beserta Chrome.
3. **Laragon** dengan MySQL berjalan di `localhost:3306`.
4. Git (opsional).

Cek instalasi:

```bash
node -v
npm -v
flutter --version
```

## 5. Menjalankan Database

1. Buka **Laragon**, lalu klik **Start All** agar MySQL berjalan.
2. Buka Terminal Laragon atau Command Prompt, masuk ke folder MySQL Laragon, lalu buat database:

```sql
CREATE DATABASE IF NOT EXISTS crud_mahasiswa
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

Atau melalui menu **Database** di Laragon (klik kanan → Create database → `crud_mahasiswa`).

3. Konfigurasi default project memakai kredensial Laragon:

| Pengaturan | Nilai |
| --- | --- |
| Host | `localhost` |
| Port | `3306` |
| User | `root` |
| Password | *(kosong)* |
| Database | `crud_mahasiswa` |

Jika MySQL Laragon Anda memakai password, ubah nilai `DB_PASSWORD` pada `backend/.env`.

> Tabel **tidak dibuat manual**. Tabel `mahasiswa` dibuat otomatis oleh migrasi Drizzle ORM.

## 6. Menjalankan Backend

```bash
cd backend
npm install
```

Salin file environment:

```bash
# Windows (Command Prompt / PowerShell)
copy .env.example .env

# macOS / Linux
cp .env.example .env
```

Isi `backend/.env`:

```env
PORT=3000
NODE_ENV=development

DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=
DB_NAME=crud_mahasiswa

CORS_ORIGIN=http://localhost:5000
```

Jalankan migrasi untuk membuat tabel:

```bash
npm run db:migrate
```

Opsional, isi 5 data contoh:

```bash
npm run db:seed
```

> Data pada `seed.ts` bersifat fiktif untuk demonstrasi. Data mahasiswa asli
> hanya disimpan di database lokal dan tidak disertakan di repository.

Jalankan server:

```bash
npm run dev
```

Jika berhasil akan muncul:

```text
[DB] Terhubung ke MySQL localhost:3306/crud_mahasiswa
[SERVER] REST API berjalan di http://localhost:3000
[SERVER] CORS diizinkan untuk: http://localhost:5000
```

Cek server melalui browser: <http://localhost:3000/api/health>

### Script Backend

| Perintah | Fungsi |
| --- | --- |
| `npm run dev` | Menjalankan server dengan auto-reload |
| `npm run build` | Compile TypeScript ke folder `dist` |
| `npm start` | Menjalankan hasil build |
| `npm run db:generate` | Membuat file migrasi baru dari schema |
| `npm run db:migrate` | Menjalankan migrasi ke MySQL |
| `npm run db:seed` | Menambahkan data contoh (jika tabel kosong) |
| `npm run db:studio` | Membuka Drizzle Studio |
| `npm run typecheck` | Memeriksa tipe TypeScript |

## 7. Menjalankan Frontend Flutter

Buka terminal baru (backend tetap berjalan):

```bash
cd frontend/mobile
flutter pub get
flutter run -d chrome --web-port=5000
```

Aplikasi terbuka di Chrome pada <http://localhost:5000>.

Alamat API default adalah `http://localhost:3000/api` (lihat
`lib/config/api_config.dart`). Jika alamat API berbeda, jalankan:

```bash
flutter run -d chrome --web-port=5000 --dart-define=API_BASE_URL=http://localhost:3000/api
```

> **Penting:** backend harus berjalan sebelum aplikasi Flutter dibuka, karena semua data
> diambil langsung dari REST API.

## 8. Endpoint REST API

Base URL: `http://localhost:3000/api`

| Method | Endpoint | Keterangan |
| --- | --- | --- |
| GET | `/health` | Cek status server |
| GET | `/mahasiswa` | Ambil semua mahasiswa |
| GET | `/mahasiswa?search=ahmad` | Cari berdasarkan nama atau NPM |
| GET | `/mahasiswa/:id` | Ambil detail satu mahasiswa |
| POST | `/mahasiswa` | Tambah mahasiswa |
| PUT | `/mahasiswa/:id` | Ubah data mahasiswa |
| DELETE | `/mahasiswa/:id` | Hapus mahasiswa |

### Contoh Request POST/PUT

```json
{
  "npm": "2210012345",
  "nama": "Ahmad Fauzi",
  "jenisKelamin": "Laki-laki",
  "programStudi": "Informatika",
  "semester": 3
}
```

### Contoh Response Berhasil

```json
{
  "success": true,
  "message": "Mahasiswa berhasil ditambahkan",
  "data": {
    "id": 1,
    "npm": "2210012345",
    "nama": "Ahmad Fauzi",
    "jenisKelamin": "Laki-laki",
    "programStudi": "Informatika",
    "semester": 3
  }
}
```

### Contoh Response Gagal Validasi

```json
{
  "success": false,
  "message": "Validasi input gagal",
  "errors": [
    { "field": "npm", "message": "NPM harus berupa angka sebanyak 5 sampai 20 digit" }
  ]
}
```

### Status Code

| Kode | Arti |
| --- | --- |
| 200 | Berhasil mengambil/mengubah/menghapus data |
| 201 | Berhasil menambahkan data |
| 400 | Input tidak valid |
| 404 | Data/endpoint tidak ditemukan |
| 409 | NPM sudah terdaftar |
| 500 | Kesalahan server/database |

## 9. Struktur Tabel `mahasiswa`

| Kolom | Tipe | Keterangan |
| --- | --- | --- |
| `id` | INT | Primary key, auto increment |
| `npm` | VARCHAR(20) | Unik, tidak boleh kosong |
| `nama` | VARCHAR(100) | Nama lengkap |
| `jenis_kelamin` | ENUM('Laki-laki','Perempuan') | Jenis kelamin |
| `program_studi` | VARCHAR(100) | Program studi |
| `semester` | INT | Semester 1–14 |

File migrasi berada di `backend/drizzle/`. Untuk mengubah struktur tabel:

```bash
# 1. Edit src/db/schema.ts
# 2. Buat file migrasi
npm run db:generate
# 3. Terapkan ke database
npm run db:migrate
```

## 10. Alur Integrasi

```text
Flutter (Chrome :5000)
        │  HTTP + JSON (package http)
        ▼
Express.js REST API (:3000)
        │  Drizzle ORM
        ▼
MySQL Laragon (:3306) — database crud_mahasiswa
```

- `MahasiswaService` mengirim request HTTP ke backend.
- Backend memvalidasi input dengan Zod, lalu memanggil service database.
- Drizzle ORM menjalankan query ke MySQL.
- Response JSON dikembalikan ke Flutter dan ditampilkan sebagai kartu/notifikasi.

## 11. Pengujian

### Uji seluruh endpoint API

Pastikan backend berjalan, lalu:

```bash
cd backend
node tests/api.test.mjs
```

Pengujian mencakup health check, daftar, tambah, NPM duplikat, validasi, detail,
ubah, pencarian, hapus, data terhapus (404), dan ID tidak valid (400).

### Uji Flutter

```bash
cd frontend/mobile
flutter analyze
flutter test
```

`flutter test` menjalankan unit test model, widget test Dashboard (statistik dari respons API),
dan unit test logika pencarian/filter.

Uji integrasi Flutter → REST API → MySQL (backend harus aktif):

```bash
flutter test test/api_integration_test.dart --dart-define=RUN_API_TEST=true
```

### Checklist manual di Chrome

1. Tab **Dashboard** menampilkan total, jumlah laki-laki/perempuan, dan sebaran program studi
   yang sesuai dengan isi database.
2. Bottom navigation berpindah antara Dashboard dan Data Mahasiswa dengan animasi.
3. Ketik nama/NPM di kolom pencarian → daftar terfilter.
4. Pilih filter program studi dan semester → jumlah hasil dan daftar berubah.
5. Klik kartu mahasiswa → halaman detail menampilkan data dari endpoint detail.
6. Klik **Tambah** → isi form → **Simpan Data** → data muncul dan statistik Dashboard ikut berubah.
7. Dari halaman detail, klik **Edit Data Mahasiswa** → ubah data → data dan statistik diperbarui.
8. Klik ikon hapus / **Hapus Data** → muncul dialog konfirmasi → data hilang.
9. Kosongkan database → tampilan “Belum ada data mahasiswa” muncul.
10. Matikan backend → tarik untuk refresh → muncul pesan gagal memuat data.

## 12. Troubleshooting

| Masalah | Solusi |
| --- | --- |
| `Tidak dapat terhubung ke server` | Pastikan `npm run dev` berjalan di port 3000 |
| Error CORS | Pastikan aplikasi dibuka di `http://localhost:5000` dan `CORS_ORIGIN` sama |
| `Access denied for user 'root'` | Sesuaikan `DB_USER`/`DB_PASSWORD` di `backend/.env` |
| `Tabel mahasiswa belum tersedia` | Jalankan `npm run db:migrate` |
| `NPM sudah terdaftar` (409) | Gunakan NPM lain yang belum ada di database |
| Port 3000 dipakai aplikasi lain | Hentikan aplikasi tersebut atau ubah `PORT` |
| Port 5000 dipakai | Hentikan proses lain, lalu jalankan ulang Flutter |
| Halaman web kosong | Tunggu proses compile, lalu refresh; cek Console browser |

## 13. Catatan Keamanan & Git

- File `backend/.env` **tidak di-upload** karena sudah masuk `.gitignore`.
- Gunakan `backend/.env.example` sebagai template konfigurasi.
- Folder `node_modules`, `build`, dan `.dart_tool` juga diabaikan.
- Project ini belum di-commit atau di-push ke GitHub.
