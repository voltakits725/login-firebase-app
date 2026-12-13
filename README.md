# Login Firebase — Aplikasi Mobile Terhubung REST API

Aplikasi Flutter untuk mata kuliah Aplikasi Mobile (Materi 9: Flutter Memakai
REST API). Aplikasi ini memakai Firebase Authentication untuk login dan
Firebase Cloud Messaging (FCM) untuk push notification, lalu terhubung ke
backend `notification_api` (Flask + MySQL) melalui REST API. Setelah login,
pengguna tercatat otomatis di database backend, FCM token perangkat
didaftarkan sebagai device, profil dapat diubah dari aplikasi, dan
notifikasi yang dikirim dari Web Admin masuk sebagai push notification
sekaligus tersimpan di Kotak Masuk aplikasi.

Backend pendamping aplikasi ini ada di repository
[notification_api](https://github.com/voltakits725/notification_api).

## Download APK

APK release aplikasi ini dapat diunduh dari halaman GitHub Release berikut:

**[Download APK Login Firebase v1.0.0.0](https://github.com/voltakits725/login-firebase-app/releases/tag/v1.0.0.0)**

Pada halaman tersebut, unduh file `app-release.apk` pada bagian **Assets**,
lalu install di HP Android. Bila muncul peringatan install dari sumber tidak
dikenal, izinkan install dari browser atau file manager yang dipakai.

Perlu diingat, alamat backend tertanam di dalam APK saat build. Aplikasi
hanya dapat terhubung bila backend `notification_api` sedang berjalan pada
alamat tersebut, misalnya laptop dan HP berada pada WiFi yang sama atau
backend sedang dibuka melalui tunnel ngrok.

## Akun Uji Coba

| Peran | Email | Kata Sandi |
| --- | --- | --- |
| Mahasiswa | `usertest@test.com` | user123 |

Akun di atas adalah akun khusus uji coba, bukan akun pribadi. Akun baru
juga dapat dibuat melalui Firebase Authentication pada project yang sama,
lalu profilnya dilengkapi dari menu Ubah Profil di aplikasi.

## Fitur Utama

- **Login email & kata sandi** dengan Firebase Authentication.
- **Sinkronisasi user ke backend** — setelah login, aplikasi memanggil
  `POST /api/me/login` sehingga user tercatat di MySQL beserta waktu login
  terakhirnya.
- **Registrasi device FCM** — FCM token perangkat dikirim ke backend
  (`POST /api/me/devices`) dan diperbarui otomatis bila token berganti.
- **Dashboard profil** — menampilkan nama, email, NIM, program studi,
  angkatan, nomor HP, dan role dari database backend, lengkap dengan
  badge jumlah notifikasi belum dibaca.
- **Ubah profil** — nama, NIM, program studi, angkatan, dan nomor HP
  disimpan melalui `PUT /api/me`, dengan validasi lokal di aplikasi dan
  pesan error per kolom dari server (misalnya NIM duplikat).
- **Push notification** — notifikasi dari Web Admin diterima saat aplikasi
  terbuka (foreground), di latar belakang (background), maupun tertutup
  (terminated). Mengetuk notifikasi membuka halaman Detail.
- **Notifikasi bergambar** — gambar ditampilkan pada popup notifikasi,
  thumbnail Kotak Masuk, dan halaman Detail.
- **Kotak Masuk** — daftar notifikasi dari `GET /api/me/notifications`,
  filter "Belum dibaca saja", tarik untuk memuat ulang, dan tandai semua
  dibaca.
- **Tandai sudah dibaca** — membuka Detail otomatis melapor ke backend
  (`PATCH /api/me/notifications/<id>/read`) sehingga status di Web Admin
  ikut berubah.
- **Topic "kelas"** — tombol subscribe/unsubscribe topic FCM `kelas`.
- **Logout bersih** — device dihapus dari backend sebelum keluar dari
  Firebase, sehingga perangkat tidak lagi menerima notifikasi user tersebut.

## Teknologi yang Digunakan

| Bagian | Teknologi |
| --- | --- |
| Aplikasi mobile | Flutter (Dart), Material Design |
| Autentikasi | Firebase Authentication (email & kata sandi) |
| Push notification | Firebase Cloud Messaging, flutter_local_notifications |
| Komunikasi API | package `http`, Bearer Firebase ID token |
| Backend | Python, Flask, REST API |
| Database | MySQL (Laragon) |
| Web Admin | Flask + template HTML |
| Version control | Git & GitHub, distribusi APK melalui GitHub Release |

Package utama pada `pubspec.yaml`: `firebase_core`, `firebase_auth`,
`firebase_messaging`, `flutter_local_notifications`, dan `http`.

## Struktur Folder

```text
login_firebase/
├── android/                  Konfigurasi Android (izin internet & notifikasi)
├── docs/
│   └── screenshots/          Tangkapan layar untuk README ini
├── lib/
│   ├── api/
│   │   ├── api_config.dart   Alamat backend (default emulator / --dart-define)
│   │   └── api_service.dart  Semua panggilan REST API + penanganan error
│   ├── models/
│   │   ├── app_notification.dart  Model notifikasi Kotak Masuk
│   │   └── user_profile.dart      Model profil user dari backend
│   ├── screens/
│   │   ├── auth_wrapper.dart              Penentu layar login / Dashboard
│   │   ├── dashboard_screen.dart          Dashboard setelah login
│   │   ├── inbox_screen.dart              Kotak Masuk notifikasi
│   │   ├── login_screen.dart              Halaman login
│   │   ├── notification_detail_screen.dart Detail + tandai sudah dibaca
│   │   └── profile_screen.dart            Halaman ubah profil
│   ├── widgets/
│   │   └── custom_app_bar.dart  AppBar yang dipakai bersama
│   ├── fcm_token_card.dart      Kartu info teknis FCM token
│   ├── firebase_options.dart    Konfigurasi Firebase hasil FlutterFire
│   ├── main.dart                Titik masuk aplikasi
│   └── notification_service.dart Inisialisasi FCM & notifikasi lokal
├── test/
│   └── widget_test.dart      Unit test parsing model
└── pubspec.yaml
```

## Cara Menjalankan

### Prasyarat

- Flutter SDK dan Android SDK terpasang.
- Backend `notification_api` beserta MySQL (Laragon) berjalan di laptop.
- File `service-account.json` dari Firebase Console (Project settings →
  Service accounts → Generate new private key) diletakkan di folder backend.
  File ini rahasia, jangan pernah di-commit ke GitHub.
- Project Firebase aplikasi dan backend harus sama, agar Firebase ID token
  dari aplikasi dapat diverifikasi backend.

### 1. Jalankan backend

```powershell
cd D:\development\notification_api
python app.py
```

Backend berjalan di `http://localhost:5000` untuk Web Admin. Terminal ini
dibiarkan terbuka selama pengujian, log request dari aplikasi akan muncul
di sana.

### 2. Jalankan aplikasi di emulator Android

Alamat default di `lib/api/api_config.dart` adalah
`http://10.0.2.2:5000/api` (`10.0.2.2` adalah alamat laptop dari dalam
emulator), jadi cukup:

```powershell
cd D:\development\login_firebase
flutter pub get
flutter run
```

### 3. Jalankan aplikasi di HP fisik

HP dan laptop harus terhubung ke WiFi yang sama. Alamat IP laptop dicetak
saat backend dijalankan, lalu diberikan ke aplikasi melalui `--dart-define`:

```powershell
flutter run --dart-define=API_BASE_URL=http://IP-LAPTOP:5000/api
```

Contoh: `flutter run --dart-define=API_BASE_URL=http://192.168.0.4:5000/api`

### 4. Build APK release

```powershell
flutter build apk --release --dart-define=API_BASE_URL=http://IP-LAPTOP:5000/api
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk` dan juga
disediakan pada halaman
[GitHub Release v1.0.0.0](https://github.com/voltakits725/login-firebase-app/releases/tag/v1.0.0.0)
repository ini. Perlu diingat, alamat IP laptop tertanam di dalam APK,
sehingga bila IP berubah APK perlu di-build ulang. Konfigurasi
`usesCleartextTraffic` pada AndroidManifest hanya untuk pengembangan lokal
HTTP; untuk produksi gunakan HTTPS.

### 5. Menjalankan unit test

```powershell
flutter test
```

## Tangkapan Layar Uji Coba

Pengujian dilakukan di HP penulis dan lima HP teman. Total ada empat belas
tangkapan layar uji coba: halaman Login, Dashboard, Edit Profil, dan Detail
Notifikasi di HP penulis, Dashboard di HP lima teman, serta popup push
notification di HP lima teman. Bagian Web Admin menampilkan empat halaman:
Kirim Notifikasi, Data User, Device, dan Riwayat.

### Uji Coba di HP Penulis Code

| Halaman Login | Dashboard | Edit Profil | Detail Notifikasi |
| --- | --- | --- | --- |
| <img src="docs/screenshots/uji-coba/01-login-rafly.jpg" alt="Halaman login di HP penulis" width="220"> | <img src="docs/screenshots/uji-coba/02-dashboard-rafly.jpg" alt="Dashboard di HP penulis" width="220"> | <img src="docs/screenshots/uji-coba/03-edit-profil-rafly.jpg" alt="Edit profil di HP penulis" width="220"> | <img src="docs/screenshots/uji-coba/04-detail-notif-rafly.jpg" alt="Detail notifikasi di HP penulis" width="220"> |

### Dashboard di HP Lima Teman

Aplikasi dibagikan ke lima teman untuk diuji coba di perangkat masing-masing.
Dashboard setiap teman menampilkan profilnya sendiri dari database backend.

| Teman 1 | Teman 2 | Teman 3 | Teman 4 | Teman 5 |
| --- | --- | --- | --- | --- |
| <img src="docs/screenshots/uji-coba/dashboard-ilham.jpeg" alt="Dashboard teman 1" width="180"> | <img src="docs/screenshots/uji-coba/dashboard-deny.jpeg" alt="Dashboard teman 2" width="180"> | <img src="docs/screenshots/uji-coba/dashboard-anggara.jpeg" alt="Dashboard teman 3" width="180"> | <img src="docs/screenshots/uji-coba/dashboard-ilyas.jpeg" alt="Dashboard teman 4" width="180"> | <img src="docs/screenshots/uji-coba/dashboard-rani.jpeg" alt="Dashboard teman 5" width="180"> |

### Popup Push Notification di HP Lima Teman

Notifikasi dikirim dari Web Admin dan diterima sebagai popup push
notification di HP kelima teman.

| Ilham Curug | Deny Cadas | Anggara Walet | Ilyas Forger | Maharani |
| --- | --- | --- | --- | --- |
| <img src="docs/screenshots/uji-coba/popup-ilham.jpeg" alt="Popup notifikasi teman 1" width="180"> | <img src="docs/screenshots/uji-coba/popup-deny.jpeg" alt="Popup notifikasi teman 2" width="180"> | <img src="docs/screenshots/uji-coba/popup-anggara.jpeg" alt="Popup notifikasi teman 3" width="180"> | <img src="docs/screenshots/uji-coba/popup-ilyas.jpeg" alt="Popup notifikasi teman 4" width="180"> | <img src="docs/screenshots/uji-coba/popup-maharani.jpeg" alt="Popup notifikasi teman 5" width="180"> |

Catatan: URL gambar pada Web Admin harus berupa URL file gambar langsung
(misalnya berakhiran `.jpg` atau `.png`), bukan alamat halaman web seperti
halaman pin Pinterest.

### Web Admin

Web Admin backend dipakai untuk mengirim notifikasi ke satu user, semua
user, atau topic, serta melihat data user, device terdaftar, dan riwayat
notifikasi yang sudah dikirim.

| Kirim Notifikasi | Data User |
| --- | --- |
| <img src="docs/screenshots/web-admin/kirim-notifikasi.png" alt="Halaman Kirim Notifikasi Web Admin" width="480"> | <img src="docs/screenshots/web-admin/data-user.png" alt="Halaman Data User Web Admin" width="480"> |

| Device | Riwayat |
| --- | --- |
| <img src="docs/screenshots/web-admin/device.png" alt="Halaman Device Web Admin" width="480"> | <img src="docs/screenshots/web-admin/riwayat.png" alt="Halaman Riwayat Web Admin" width="480"> |

## Catatan Keamanan

- Jangan commit `.env`, `service-account.json`, kata sandi, atau API key.
- Firebase ID token dipakai sebagai bukti identitas pada header
  `Authorization: Bearer <token>` dan diperbarui otomatis oleh Firebase.
- FCM token adalah alamat perangkat untuk menerima push notification dan
  didaftarkan ke backend setelah login.
