# BloodLink Campus

**Aplikasi Donor Darah Berbasis Web untuk Lingkungan Kampus**

BloodLink Campus merupakan aplikasi berbasis web yang dirancang untuk membantu menghubungkan pendonor darah dengan penerima yang membutuhkan darah di lingkungan kampus. Aplikasi ini dikembangkan sebagai proyek mata kuliah Pemrograman Berbasis Platform.

## Fitur Utama

- Autentikasi pengguna: registrasi dan login.
- Tiga peran pengguna: pendonor, penerima, dan admin.
- Pengelolaan profil pengguna.
- Pembuatan dan pengelolaan permintaan darah.
- Riwayat dan detail permintaan darah.
- Pembatalan permintaan darah sesuai aturan sistem.
- Tampilan dashboard berdasarkan peran pengguna.
- Validasi akses berdasarkan autentikasi dan otorisasi.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Frontend | Flutter, Dart |
| Backend | Node.js, Express.js |
| Database | MySQL / MariaDB |
| Komunikasi API | HTTP, JSON |
| Autentikasi | JSON Web Token (JWT) |
| Koneksi database | mysql2 |

## Struktur Proyek

```text
bloodlink-campus/
├── backend/
│   ├── src/
│   │   ├── config/
│   │   ├── controllers/
│   │   ├── middlewares/
│   │   ├── routes/
│   │   ├── services/
│   │   └── utils/
│   ├── .env.example
│   └── package.json
├── database/
│   └── 01_schema.sql
├── frontend/
│   ├── assets/
│   ├── lib/
│   │   ├── models/
│   │   ├── pages/
│   │   └── services/
│   └── pubspec.yaml
├── .gitignore
└── README.md
```

## Persyaratan Sistem

Pastikan perangkat telah memiliki:

- Node.js dan npm.
- Flutter SDK dan Dart SDK.
- MySQL atau MariaDB.
- Git.
- Browser modern seperti Google Chrome.

phpMyAdmin dapat digunakan untuk mempermudah pengelolaan database.

## Instalasi dan Konfigurasi

### 1. Clone Repository

```bash
git clone <URL_REPOSITORY>
cd bloodlink-campus
```

### 2. Persiapkan Database

Buat database dengan nama:

```sql
CREATE DATABASE bloodlink_campus
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;
```

Import file berikut melalui phpMyAdmin atau MySQL:

```text
database/01_schema.sql
```

Pastikan database `bloodlink_campus` sudah dibuat sebelum mengimpor skema.

### 3. Konfigurasi Backend

Masuk ke direktori backend:

```bash
cd backend
```

Instal dependensi:

```bash
npm install
```

Salin template konfigurasi:

**PowerShell (Windows):**

```powershell
Copy-Item .env.example .env
```

Edit file `.env` dan sesuaikan konfigurasi database serta keamanan aplikasi.

Variabel lingkungan:

| Variabel | Keterangan |
|---|---|
| PORT | Port server backend |
| NODE_ENV | Mode aplikasi |
| DB_HOST | Host database |
| DB_PORT | Port database |
| DB_USER | Pengguna database |
| DB_PASSWORD | Kata sandi database |
| DB_NAME | Nama database |
| JWT_SECRET | Secret untuk penandatanganan JWT |
| JWT_EXPIRES_IN | Masa berlaku JWT |
| CLIENT_URL | Origin frontend yang diizinkan oleh CORS |

Gunakan `JWT_SECRET` yang kuat dan unik, terutama untuk deployment produksi. Jangan membagikan atau mengunggah file `.env`.

Jalankan backend dalam mode pengembangan:

```bash
npm run dev
```

Untuk menjalankan server:

```bash
npm start
```

Periksa kesehatan API melalui:

```text
http://localhost:3000/api/health
```

### 4. Konfigurasi Frontend

Buka terminal baru dan masuk ke direktori frontend:

```bash
cd frontend
```

Instal dependensi Flutter:

```bash
flutter pub get
```

Jalankan aplikasi melalui Chrome:

```bash
flutter run -d chrome --web-port=64084
```

Secara default, frontend menggunakan alamat API:

```text
http://localhost:3000/api
```

Alamat tersebut dapat diubah melalui konfigurasi `API_BASE_URL` ketika membangun aplikasi.

## API Endpoints

Base URL lokal:

```text
http://localhost:3000/api
```

### Health Check

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/health` | Memeriksa status API |

### Authentication

| Method | Endpoint | Keterangan |
|---|---|---|
| POST | `/auth/register` | Registrasi pengguna |
| POST | `/auth/login` | Login pengguna |
| GET | `/auth/me` | Mendapatkan informasi pengguna terautentikasi |

### User

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `/users/me` | Melihat profil pengguna |
| PUT | `/users/me` | Memperbarui profil pengguna |

### Blood Requests

Semua endpoint permintaan darah memerlukan autentikasi JWT.

| Method | Endpoint | Keterangan |
|---|---|---|
| POST | `/blood-requests` | Membuat permintaan darah |
| GET | `/blood-requests` | Melihat daftar permintaan darah |
| GET | `/blood-requests/:id` | Melihat detail permintaan |
| PUT | `/blood-requests/:id` | Memperbarui permintaan |
| PATCH | `/blood-requests/:id/cancel` | Membatalkan permintaan |

Endpoint yang dilindungi memerlukan header:

```http
Authorization: Bearer <JWT_TOKEN>
```

Hak akses setiap endpoint mengikuti peran dan aturan otorisasi yang diterapkan pada backend.

## Build Flutter Web

Untuk membangun aplikasi web dengan alamat backend deployment:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://<DOMAIN_BACKEND>/api
```

Ganti `<DOMAIN_BACKEND>` dengan alamat backend yang sebenarnya.

Pastikan konfigurasi CORS backend mengizinkan origin frontend yang digunakan.

## Keamanan dan Privasi

- File `.env` tidak boleh diunggah ke repository publik.
- Gunakan secret JWT yang kuat dan berbeda untuk lingkungan produksi.
- Jangan memasukkan data pribadi atau data kesehatan donor sungguhan ke repository publik.
- Gunakan data dummy untuk demonstrasi dan pengujian.
- File seed database tidak disertakan dalam dokumentasi instalasi publik.

## Pengembangan

Proyek ini masih dapat dikembangkan lebih lanjut, termasuk peningkatan fitur, pengujian, pengalaman pengguna, dan deployment.

## Identitas Pengembang

**Satrialdi Ergufandi**  
Program Studi Informatika (S1)  
Fakultas Teknik  
Universitas Negeri Padang

---

*BloodLink Campus — Proyek Pemrograman Berbasis Platform.*