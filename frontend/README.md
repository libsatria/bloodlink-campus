# BloodLink Campus — Frontend

Frontend aplikasi BloodLink Campus dikembangkan menggunakan Flutter dan Dart.

## Fitur

- Halaman login dan autentikasi pengguna.
- Dashboard berdasarkan peran pengguna: pendonor, penerima, dan admin.
- Pengelolaan profil pengguna.
- Pembuatan dan pengelolaan permintaan darah.
- Riwayat dan detail permintaan darah.
- Integrasi dengan backend melalui REST API.

## Teknologi

- Flutter
- Dart
- Material Design 3
- HTTP untuk komunikasi API
- Shared Preferences untuk penyimpanan token autentikasi

## Persyaratan

- Flutter SDK
- Dart SDK
- Backend BloodLink Campus yang telah berjalan

## Instalasi

Masuk ke direktori frontend:

```bash
cd frontend
```

Instal dependensi:

```bash
flutter pub get
```

## Menjalankan Aplikasi

Jalankan aplikasi melalui Google Chrome:

```bash
flutter run -d chrome --web-port=64084
```

## Konfigurasi API

Alamat backend diatur melalui `lib/services/api_config.dart`.

Alamat default untuk pengembangan lokal:

```text
http://localhost:3000/api
```

Untuk deployment, alamat backend dapat diganti ketika proses build:

```bash
flutter build web --release --dart-define=API_BASE_URL=https://<DOMAIN_BACKEND>/api
```

## Pengujian

Jalankan seluruh pengujian Flutter:

```bash
flutter test
```

Analisis kode:

```bash
flutter analyze
```

## Dokumentasi Utama

Petunjuk instalasi lengkap, konfigurasi database, backend, dan deployment tersedia pada [README utama](../README.md).

---

*BloodLink Campus — Frontend Application.*