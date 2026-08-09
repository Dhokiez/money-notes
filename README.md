# 💰 Money Notes

**Money Notes** adalah aplikasi pencatatan keuangan berbasis **Flutter** yang digunakan untuk membantu pengguna mencatat, mengelola, dan memfilter transaksi keuangan secara sederhana.

Project ini dibuat sebagai **Project UAS** dan merupakan hasil pengembangan dari rangkaian praktikum Modul 1–7.

## 📱 Fitur Aplikasi

* 🔐 **Login**

  * Login menggunakan username dan password.
  * Validasi login gagal menggunakan SnackBar.
  * Persistensi sesi pengguna.

* 📝 **Register**

  * Registrasi pengguna baru.
  * Terhubung dengan REST API.
  * Data registrasi dikirim ke server/database.
  * Menampilkan SnackBar ketika registrasi berhasil.

* 🏠 **Home Page**

  * Menampilkan informasi utama aplikasi.
  * Menampilkan **5 transaksi terakhir**.
  * Data transaksi diambil dari SQLite.

* 💸 **Manajemen Transaksi**

  * Menambahkan transaksi baru.
  * Menampilkan daftar transaksi.
  * Menyimpan data transaksi secara lokal menggunakan SQLite.

* 🔎 **Filtering Transaksi**

  * Filter berdasarkan rentang tanggal.
  * Filter berdasarkan kategori transaksi.
  * Menampilkan hasil transaksi sesuai filter.

* 🎨 **Splash Screen & Rebranding**

  * Splash Screen sebagai tampilan awal aplikasi.
  * Nama dan icon aplikasi telah disesuaikan dengan project.

## 🛠️ Teknologi yang Digunakan

* **Flutter**
* **Dart**
* **REST API**
* **SQLite**
* **Git & GitHub**

## 📂 Struktur Project

```text
money_notes_uas/
├── android/
├── ios/
├── lib/
│   ├── ...
├── test/
├── web/
├── pubspec.yaml
├── README.md
└── .gitignore
```

## 🚀 Cara Menjalankan Project

Pastikan Flutter dan Dart sudah ter-install pada komputer.

Clone repository:

```bash
git clone https://github.com/USERNAME/money_notes_uas.git
```

Masuk ke folder project:

```bash
cd money_notes_uas
```

Install dependencies:

```bash
flutter pub get
```

Jalankan aplikasi:

```bash
flutter run
```

## 🔑 Akun Login Uji Coba

Gunakan akun berikut untuk melakukan pengujian login:

```text
Username : budi
Password : 12345678
```

## 📸 Dokumentasi

Dokumentasi aplikasi meliputi:

1. Splash Screen
2. Halaman Register
3. Halaman Login
4. Home Page
5. 5 transaksi terakhir
6. Form Transaksi
7. Daftar Transaksi
8. Dialog Filter
9. Hasil filtering transaksi

## 📦 Build APK

Untuk membuat APK release, jalankan:

```bash
flutter build apk --release
```

File APK hasil build dapat ditemukan pada:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 👨‍🎓 Informasi Project

| Informasi       | Detail      |
| --------------- | ----------- |
| Project         | Money Notes |
| Jenis           | Project UAS |
| Framework       | Flutter     |
| Bahasa          | Dart        |
| Database Lokal  | SQLite      |
| API             | REST API    |
| Version Control | GitHub      |

## 📄 Lisensi

Project ini dibuat untuk keperluan **pembelajaran dan tugas akademik**.
