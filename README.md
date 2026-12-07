# BarberHouse – Aplikasi Booking Barbershop

Stack: **Express.js + TypeScript** (REST API) · **MySQL** · **Cloudinary** (upload gambar) · **Flutter** (mobile)

## 1. Backend
```bash
cd backend
npm install
cp .env.example .env        # isi DB_*, JWT_SECRET, CLOUDINARY_*
# import database/database.sql ke MySQL (phpMyAdmin / mysql -u root < database/database.sql)
npm run seed                # buat akun uji + 3 layanan
npm run dev                 # http://localhost:3000 (tsx watch)
# produksi: npm run build && npm start
```
Akun uji: `admin@barberhouse.com / admin123` (admin) · `user@barberhouse.com / user123` (customer)

Cloudinary: daftar gratis di cloudinary.com → Dashboard → salin Cloud name, API Key, API Secret ke `.env`.

Struktur folder backend:
```
backend/
├── database/        database.sql, seed.ts
└── src/
    ├── config/       db.ts, cloudinary.ts
    ├── controllers/  auth-controller.ts, booking-controller.ts, service-controller.ts
    ├── helpers/      response.ts
    ├── middleware/   auth-, upload-, validate-, error-middleware.ts
    ├── routes/       auth-routes.ts, booking-routes.ts, service-routes.ts
    ├── types/        express.d.ts, user.ts, service.ts, booking.ts, error.ts
    └── index.ts
```

## 2. Flutter
> Folder `flutter_app` sudah punya `pubspec.yaml`. Cukup ikuti `flutter_app/SETUP.md` (3 perintah), tidak perlu `flutter create` project baru + salin lib.

```bash
flutter create barberhouse
cd barberhouse
flutter pub add http provider shared_preferences image_picker intl
# hapus isi lib/ lalu salin folder flutter_app/lib/ dari project ini ke lib/
```
Ubah `lib/config.dart` → `baseUrl`:
- Android emulator: `http://10.0.2.2:3000/api`
- HP fisik: `http://IP_LAPTOP:3000/api` (satu WiFi)
- Setelah deploy: URL server kamu (https)

**android/app/src/main/AndroidManifest.xml** (di dalam `<manifest>`, sebelum `<application>`):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
```
dan tambahkan `android:usesCleartextTraffic="true"` pada tag `<application>` (hanya untuk http lokal).

**iOS** (`ios/Runner/Info.plist`): tambahkan `NSPhotoLibraryUsageDescription` dan `NSCameraUsageDescription`.

## 3. Endpoint API
| Method | Endpoint | Akses | Keterangan |
|---|---|---|---|
| POST | /api/auth/register | publik | daftar (role customer) |
| POST | /api/auth/login | publik | login → token JWT |
| GET | /api/auth/me | login | data user |
| GET | /api/services | publik | daftar layanan & harga |
| GET | /api/services/:id | publik | detail layanan |
| POST | /api/services | admin | tambah layanan |
| PUT | /api/services/:id | admin | ubah layanan |
| DELETE | /api/services/:id | admin | hapus layanan |
| GET | /api/bookings | login | customer: milik sendiri · admin: semua |
| GET | /api/bookings/:id | login | detail booking |
| POST | /api/bookings | customer | buat booking (multipart, field `image` opsional) |
| PUT | /api/bookings/:id | customer | ubah booking (hanya status pending) |
| PATCH | /api/bookings/:id/status | admin | ubah status |
| DELETE | /api/bookings/:id | pemilik/admin | hapus booking + gambar di Cloudinary |

Header privat: `Authorization: Bearer <token>`.
Format respon: `{ "success": true|false, "message": "...", "data": ... }`.
Status code: 200, 201, 400, 401, 403, 404, 409 (jadwal bentrok), 413 (file >3MB), 422 (validasi).

## 4. Struktur Database
`users` (role admin/customer) 1—N `bookings` N—1 `services`.
`bookings` menyimpan `image_url` & `image_public_id` dari Cloudinary.
