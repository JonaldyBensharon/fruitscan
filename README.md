# FruitScan (Frontend Flutter)
Klasifikasi kematangan buah (belum matang / setengah matang / matang). Gambar dari perangkat atau Google Drive dikirim ke model di cloud.

## Menjalankan
1. `flutter create .` (sekali saja, untuk membuat folder android/ios)
2. `flutter pub get`
3. Ubah `lib/core/config.dart` ke URL endpoint cloud kamu.
4. `flutter run`

## Kontrak API cloud
`POST {baseUrl}/predict` multipart field `image` -> `{"label":"matang","confidence":0.93}`
label: `belum_matang` | `setengah_matang` | `matang`

## Setup tambahan
- Android: `android/app/src/main/AndroidManifest.xml` tambah `<uses-permission android:name="android.permission.INTERNET"/>` dan `CAMERA`.
- iOS: `Info.plist` tambah `NSCameraUsageDescription` & `NSPhotoLibraryUsageDescription`.
- Google Drive: buat OAuth Client ID (Android/iOS) di Google Cloud Console, aktifkan Drive API, tambahkan SHA-1 debug key.
