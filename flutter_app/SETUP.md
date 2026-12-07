# Setup Flutter (sekali saja)

Folder ini sudah berisi `lib/` dan `pubspec.yaml`. Folder platform (`android/`, `ios/`) dibuat oleh Flutter SDK:

```bash
cd flutter_app
flutter create . --project-name barberhouse --platforms=android,ios
flutter pub get
```

`flutter create .` tidak menimpa `lib/` dan `pubspec.yaml` yang sudah ada.

Lalu tambahkan di `android/app/src/main/AndroidManifest.xml`:
- sebelum `<application>`:
  `<uses-permission android:name="android.permission.INTERNET"/>`
  `<uses-permission android:name="android.permission.CAMERA"/>`
- pada tag `<application>`: `android:usesCleartextTraffic="true"` (khusus http lokal)

Ubah `lib/config.dart` → `baseUrl` sesuai alamat backend, lalu `flutter run`.
