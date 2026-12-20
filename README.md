# 🍊 FruitScan

Aplikasi mobile berbasis Flutter untuk mengklasifikasikan **kondisi buah jeruk** dari sebuah foto. Klasifikasi dilakukan oleh model **MobileNetV2** yang dapat berjalan di **Cloud** (saat online) maupun langsung di **perangkat** (saat offline).

---

## Daftar Isi

1. [Tujuan](#tujuan)
2. [Fitur Utama](#fitur-utama)
3. [Model Klasifikasi](#model-klasifikasi)
4. [Cara Kerja Aplikasi](#cara-kerja-aplikasi)
5. [Teknologi](#teknologi)
6. [Struktur Proyek](#struktur-proyek)
7. [Setup Aplikasi](#setup-aplikasi)
8. [Perintah Menjalankan Aplikasi](#perintah-menjalankan-aplikasi)
9. [Alur Penggunaan](#alur-penggunaan)
10. [Keterbatasan](#keterbatasan)

---

## Tujuan

- Membantu pengguna mengetahui kondisi buah jeruk (segar, berbercak, terinfeksi, hijau, atau busuk) hanya dengan foto.
- Tetap dapat digunakan tanpa internet melalui model yang tertanam di aplikasi.
- Menyimpan riwayat analisis sehingga pengguna dapat meninjau hasil sebelumnya dan menguji akurasi model.

---

## Fitur Utama

- **Tiga sumber gambar**: galeri, kamera, dan Google Drive.
- **Klasifikasi hibrida**: memakai model di Cloud bila terhubung, beralih ke model lokal bila tidak.
- **Hasil informatif**: kategori, penjelasan singkat, saran, tingkat keyakinan (*confidence*), serta informasi apakah hasil diproses di Cloud atau di perangkat.
- **Riwayat analisis**: tersimpan di Cloud Firestore beserta jumlah hasil per kategori.
- **Uji akurasi**: pengguna dapat mengisi label asli pada riwayat untuk menghitung akurasi, dan mengekspor riwayat sebagai CSV (disalin ke clipboard).

---

## Model Klasifikasi

Model dilatih dengan *transfer learning* menggunakan **MobileNetV2** (bobot awal ImageNet) pada dataset [Orange Fruit Image Dataset for Classification (Mendeley Data)](https://data.mendeley.com/datasets/zk4hzhtcdd/2).

### Kelas

Model mengenali lima kelas. Urutan indeks output model adalah:

| Indeks | Label model | Tampilan di aplikasi |
|---:|---|---|
| 0 | `blackspotted_orange` | Berbercak Hitam |
| 1 | `cankered_orange` | Terinfeksi Penyakit |
| 2 | `fresh_orange` | Matang dengan Kualitas Baik |
| 3 | `green_orange` | Berkulit Hijau |
| 4 | `rotten_orange` | Busuk |

> Kelas menggambarkan **kondisi/kualitas** buah, bukan semata-mata tingkat kematangan. Warna hijau tidak otomatis berarti jeruk belum matang.

### Spesifikasi

| Aspek | Keterangan |
|---|---|
| Dataset | 15.000 gambar, 5 kelas (masing-masing 3.000) |
| Pembagian data | Train 70% · Validation 15% · Test 15% (stratified, seed 42) |
| Input | RGB, `224 × 224`, `float32`, tensor `[1, 224, 224, 3]` |
| Preprocessing | Resize bilinear, lalu `piksel / 127.5 − 1.0` (rentang `[-1, 1]`) |
| Classification head | GlobalAveragePooling2D → Dropout 0,2 → Dense(5, softmax) |
| Output | `float32`, tensor `[1, 5]` berisi probabilitas tiap kelas |
| Format | `.tflite` (dipakai di Cloud melalui LiteRT dan di aplikasi) |

### Hasil Evaluasi (test set internal)

| Metrik | Hasil |
|---|---:|
| Accuracy | 99,51% |
| Macro Precision | 99,51% |
| Macro Recall | 99,51% |
| Macro F1-score | 99,51% |

> Hasil di atas berasal dari test set internal dataset. Angka ini tidak menjamin performa yang sama pada seluruh foto di dunia nyata (pencahayaan, latar belakang, dan kamera yang berbeda).

---

## Cara Kerja Aplikasi

```text
Pengguna memilih / mengambil gambar
              │
              ▼
      Validasi gambar (Flutter)
  tidak kosong · ≤ 10 MB · JPG/PNG
              │
              ▼
        ClassifierService
              │
     ┌────────┴─────────┐
     ▼                  │
 Cloud API (Railway)    │ gagal: offline, timeout,
 POST /predict          │ server tidak terjangkau, atau 5xx
     │                  │
     │ berhasil         ▼
     │            Model TFLite lokal
     │            (di perangkat)
     └────────┬─────────┘
              ▼
   ClassificationResult (kategori, confidence, sumber)
              │
              ▼
   Tampil di layar hasil + disimpan ke Firestore
```

### Mode klasifikasi

Mode diatur pada `lib/core/config.dart`:

| Mode | Perilaku |
|---|---|
| `auto` (default) | Memakai Cloud lebih dahulu. Jika Cloud tidak terjangkau (offline, timeout 15 detik, atau error 5xx), otomatis beralih ke model lokal. |
| `cloud` | Hanya Cloud (untuk pengujian). |
| `local` | Hanya model di perangkat (untuk pengujian). |

Error yang bersifat kesalahan input (misalnya gambar tidak valid, status 4xx) **tidak** dialihkan ke model lokal, melainkan ditampilkan kepada pengguna.

### Preprocessing lokal

Model lokal memakai pipeline yang sama dengan Cloud agar hasil konsisten: koreksi orientasi EXIF → paksa RGB 8-bit → resize `224 × 224` (linear) → normalisasi `piksel / 127.5 − 1.0` → inferensi `[1, 224, 224, 3]`.

### Backend Cloud

Model di Cloud berjalan pada layanan **FastAPI** yang di-deploy di **Railway** dan menggunakan **LiteRT** dengan model `.tflite`.

| Endpoint | Metode | Fungsi |
|---|---|---|
| `/health` | GET | Pemeriksaan kesehatan layanan |
| `/docs` | GET | Dokumentasi interaktif (Swagger UI) |
| `/predict` | POST | Menerima gambar (`multipart/form-data`, field `file`) dan mengembalikan hasil |

Contoh respons `/predict`:

```json
{
  "kategori": "rotten_orange",
  "confidence": 0.9746,
  "modelVersion": "v1"
}
```

- Format gambar yang diterima backend: JPEG, PNG, WEBP (maksimal 10 MiB).
- Format error: `{"error": {"code": "...", "message": "..."}}`.
- Alamat layanan: <https://orange-classifier-api-production.up.railway.app>

---

## Teknologi

| Bidang | Teknologi |
|---|---|
| Aplikasi mobile | Flutter (Dart), Material 3, Google Fonts |
| State management | `provider` |
| Navigasi | `go_router` |
| Pemilihan gambar | `image_picker`, Google Drive API (`googleapis`, `google_sign_in`) |
| Inferensi lokal | `tflite_flutter`, `image` (preprocessing) |
| Komunikasi Cloud | `http`, `http_parser` |
| Autentikasi & data | Firebase Auth (login anonim), Cloud Firestore |
| Model | Python, TensorFlow/Keras, MobileNetV2 (transfer learning), Google Colab |
| Backend | FastAPI, LiteRT (`ai-edge-litert`), Pillow, NumPy, Docker |
| Deployment | Railway |

> Versi tiap paket Flutter tercantum pada `pubspec.yaml`.

---

## Struktur Proyek

```text
fruitscan/
├── assets/
│   └── models/
│       ├── mobilenetv2_orange_classifier.tflite   # model lokal
│       └── class_names.json                        # urutan label model
├── lib/
│   ├── main.dart                 # inisialisasi Firebase, login anonim, provider
│   ├── app.dart                  # MaterialApp.router
│   ├── firebase_options.dart     # konfigurasi Firebase (FlutterFire CLI)
│   ├── core/                     # config, tema, tampilan kategori, ApiException
│   ├── models/                   # ClassificationResult, ClassificationRecord
│   ├── providers/                # ScanProvider, HistoryProvider
│   ├── routes/                   # app_router.dart (go_router)
│   ├── screens/                  # home, result, history, drive picker
│   ├── services/                 # classifier, cloud API, model lokal, Drive, Firestore
│   └── widgets/                  # ripeness_badge.dart
└── pubspec.yaml
```

Cara kerja inti ada pada `lib/services/`: `classifier_service.dart` (validasi dan pemilihan jalur), `cloud_api_service.dart` (Cloud), dan `local_classifier_service.dart` (model di perangkat).

---

## Setup Aplikasi

### Prasyarat

1. [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi Dart mengikuti `pubspec.yaml`).
2. Target pengujian:
   - Emulator Android atau perangkat fisik dengan USB debugging aktif.
   - Simulator iOS (hanya macOS dengan Xcode).
3. Code editor, misalnya VS Code atau Android Studio dengan plugin Flutter dan Dart.

Periksa instalasi:

```bash
flutter --version
flutter doctor
```

### Instalasi

```bash
# 1. Clone repositori
git clone https://github.com/ysjltaa/fruitscan.git

# 2. Masuk ke direktori proyek
cd fruitscan

# 3. Unduh dependensi
flutter pub get
```

### Konfigurasi

1. **Firebase**: aplikasi memerlukan proyek Firebase dengan **Authentication → Anonymous** dan **Cloud Firestore** diaktifkan. Jika memakai proyek Firebase sendiri, jalankan ulang FlutterFire CLI untuk menghasilkan `lib/firebase_options.dart`:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

2. **Google Drive (opsional)**: fitur pilih gambar dari Drive memerlukan Google Sign-In yang terkonfigurasi (OAuth client dan SHA-1 untuk Android) pada proyek Firebase/Google Cloud yang dipakai.
3. **Model lokal**: pastikan `assets/models/mobilenetv2_orange_classifier.tflite` dan `assets/models/class_names.json` ada dan terdaftar pada bagian `assets` di `pubspec.yaml`.
4. **Alamat Cloud dan mode**: ubah `baseUrl` dan `mode` pada `lib/core/config.dart` bila diperlukan.

---

## Perintah Menjalankan Aplikasi

```bash
# Lihat perangkat/emulator yang tersedia
flutter devices

# Menjalankan di perangkat yang terhubung
flutter run

# Menjalankan di perangkat tertentu
flutter run -d <device_id>

# Analisis kode
flutter analyze

# Menjalankan unit test
flutter test

# Membangun APK rilis (Android)
flutter build apk --release
```

> Saat aplikasi berjalan, tekan `r` di terminal untuk *hot reload* dan `R` untuk *hot restart*.

### Menguji Cloud dan model lokal

- **Cloud saja**: ubah `mode` menjadi `ClassifierMode.cloud`.
- **Lokal saja**: ubah `mode` menjadi `ClassifierMode.local`.
- **Menguji perpindahan otomatis**: gunakan mode `auto`, lalu aktifkan mode pesawat pada perangkat. Layar hasil akan menampilkan "Diproses di: Perangkat (model lokal)".

---

## Alur Penggunaan

1. **Buka aplikasi.** Aplikasi masuk secara anonim sehingga riwayat tersimpan untuk setiap pengguna.
2. **Pilih gambar jeruk** melalui tombol **Galeri**, **Kamera**, atau **Drive**. Gambar muncul pada kotak pratinjau.
3. **Tekan "Periksa Kondisi".** Aplikasi memvalidasi gambar, lalu mengklasifikasikannya melalui Cloud atau model lokal.
4. **Lihat hasil.** Layar hasil menampilkan kategori, penjelasan, saran, tingkat keyakinan, dan tempat pemrosesan (Cloud atau perangkat).
5. **Tinjau riwayat.** Tekan **Lihat riwayat** untuk melihat daftar analisis dan jumlah per kategori. Ketuk satu item untuk mengisi label asli, sehingga akurasi uji dapat dihitung, dan gunakan tombol bagikan untuk menyalin data CSV.
6. **Scan buah lain** dengan menekan tombol pada layar hasil.

---

## Keterbatasan

- Model adalah *closed-set classifier*: selalu memilih salah satu dari lima kelas, bahkan untuk gambar yang bukan jeruk. Tingkat keyakinan tinggi **tidak** membuktikan bahwa objek pada gambar adalah jeruk.
- Hasil klasifikasi merupakan estimasi, bukan pengganti pemeriksaan langsung terhadap buah.
- Untuk hasil terbaik, gunakan foto jeruk yang jelas, dengan pencahayaan cukup dan satu buah sebagai objek utama.
- Aplikasi menerima gambar JPG dan PNG dengan ukuran maksimal 10 MB.
- Layanan Cloud pada paket gratis dapat mengalami *cold start* sehingga respons pertama lebih lambat. Pada kondisi ini aplikasi dapat beralih ke model lokal setelah batas waktu 15 detik.
- Endpoint Cloud belum memakai autentikasi sehingga sebaiknya tidak digunakan untuk mengirim gambar yang sensitif.
