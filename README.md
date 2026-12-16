# MeeFlight

MeeFlight adalah aplikasi mobile untuk penumpang pesawat dengan slogan *Simplify Your Airport Experience*. Penumpang bisa mengelola akun, menambahkan penerbangan, melakukan check-in online (pilih kursi dan bagasi), membayar bagasi tambahan, meminta bantuan bandara, mengirim keluhan, dan menerima notifikasi. Petugas memakai panel web untuk menangani permintaan dan keluhan serta mengumumkan gate.

Proyek ini terdiri dari dua bagian dalam satu repositori:

| Bagian | Folder | Teknologi |
|---|---|---|
| Aplikasi penumpang | `lib/` (root proyek) | Flutter |
| Server dan panel petugas | `backend/` | Laravel, Laravel Sanctum, MySQL, Blade |

## Fitur

**Akun**
- Daftar dua langkah. Email dan nomor telepon yang sudah dipakai langsung ditolak di layar pertama.
- Masuk, keluar, dan masuk otomatis (token disimpan di perangkat dan dicek ke server saat aplikasi dibuka).
- Edit profil yang tersimpan di server.
- Lupa kata sandi dengan kode 6 digit yang berlaku 15 menit. Setelah kata sandi diganti, semua sesi lama dikeluarkan.

**Penerbangan dan check-in**
- Penerbangan dan penumpang tersimpan per akun. Akun baru mendapat tiga penerbangan contoh.
- Status penerbangan (Check-in dibuka, Belum dibuka, Selesai) dihitung dari jam berangkat. Check-in dibuka 24 jam sebelum berangkat.
- Pilih kursi. Kursi yang sudah diambil pemesanan lain pada penerbangan yang sama ditolak oleh server.
- Bagasi tambahan 0, 5, 10, atau 15 kg per penumpang. Harga Rp50.000 per kg ditambah biaya layanan Rp5.000 per transaksi.
- Status check-in tersimpan di server, lalu boarding pass bisa dibuka dan diunduh sebagai PDF.
- Terminal, gate, dan grup boarding terisi otomatis (simulasi) dan bisa ditimpa petugas.

**Pembayaran**
- Pembayaran QRIS (simulasi). Server membuat ID transaksi dan menyimpan pembayarannya.
- Bukti pembayaran bisa diunduh sebagai PDF.

**Bantuan**
- Permintaan bantuan bandara (kursi roda, lansia, ibu hamil, pendamping anak, disabilitas, lainnya).
- Tiket keluhan dengan nomor tiket dan lampiran (maksimal 3 file JPG, PNG, atau PDF, masing-masing 5 MB).

**Notifikasi**
- Notifikasi dari server per akun, misalnya "Permintaan bantuan selesai", "Keluhan selesai", dan "Gate diumumkan".

**Panel petugas (web)**
- Login petugas dengan sesi, terpisah dari login aplikasi.
- Ringkasan, daftar permintaan bantuan, daftar keluhan dengan lampiran, dan daftar penerbangan.
- Tombol Tandai Selesai dan formulir gate, terminal, serta pesawat. Setiap aksi membuat notifikasi untuk pemilik akun.
- Lampiran disimpan di folder privat dan hanya bisa dibuka lewat rute yang memeriksa login petugas.

## Struktur folder

```
meeflight/
├── lib/                    Aplikasi Flutter
│   ├── core/               Konfigurasi API, warna, harga, PDF, format tanggal
│   ├── models/             Model dan penyimpanan data (akun, penerbangan, notifikasi)
│   ├── screens/
│   │   ├── auth/           Splash, Welcome, Masuk, Daftar, Data Diri, Lupa Kata Sandi
│   │   ├── home/           Home dan Notifikasi
│   │   ├── flights/        Pilih maskapai, Tambah Penerbangan, detail, riwayat
│   │   ├── checkin/        Penumpang, kursi, bagasi, check-in berhasil
│   │   ├── payment/        Metode, QRIS, pembayaran berhasil, bukti pembayaran
│   │   ├── boarding_pass/  E-Boarding Pass
│   │   ├── baggage/        Informasi bagasi
│   │   ├── support/        Request Assistance, Help Center, keluhan, syarat
│   │   └── profile/        Profil dan Edit Profil
│   └── widgets/            Komponen bersama
├── assets/                 Gambar dan logo
└── backend/                Server Laravel
    ├── app/Http/Controllers/   Auth, PasswordReset, Booking, Payment, Help, Notification, Admin
    ├── app/Models/             User, Booking, Passenger, Payment, dan model bantuan
    ├── database/migrations/    Skema database
    ├── resources/views/admin/  Tampilan panel petugas
    └── routes/                 api.php (aplikasi) dan web.php (panel petugas)
```

## Cara menjalankan

### Kebutuhan
- Flutter SDK
- PHP dan Composer (versi sesuai Laravel yang dipakai)
- MySQL (misalnya lewat Laragon)

### 1. Server (folder `backend`)

```
cd backend
composer install
copy .env.example .env
php artisan key:generate
```

Buat database kosong bernama `meeflight` di MySQL, lalu atur `backend/.env`:

```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=meeflight
DB_USERNAME=root
DB_PASSWORD=
MAIL_MAILER=log
```

Jalankan migrasi dan server:

```
php artisan migrate
php artisan serve
```

Server berjalan di `http://127.0.0.1:8000`. Biarkan terminal ini tetap terbuka. Cek dengan membuka `http://127.0.0.1:8000/api/ping`.

> File `backend/.env` berisi pengaturan pribadi dan tidak boleh di-commit.

### 2. Aplikasi (folder utama)

```
flutter pub get
flutter run -d chrome --web-port=5000
```

Port dikunci supaya token login tidak hilang antar sesi di Chrome (token disimpan per alamat).

Alamat server diatur di `lib/core/api_config.dart`:
- Chrome dan desktop memakai `127.0.0.1:8000`.
- Emulator Android memakai `10.0.2.2:8000`.
- HP asli: isi `_physicalDeviceUrl` dengan alamat IP laptop, misalnya `http://192.168.1.10:8000/api`, dan pastikan satu jaringan Wi-Fi.

### 3. Panel petugas

Buat akun lewat aplikasi (layar Daftar), lalu jadikan akun itu admin:

```
cd backend
php artisan meeflight:make-admin emailmu@contoh.com
```

Buka `http://127.0.0.1:8000/admin` di browser dan masuk dengan email dan kata sandi akun itu. Status admin hanya bisa diberikan lewat perintah ini, bukan lewat aplikasi.

### Kode reset kata sandi

Email belum terhubung ke layanan SMTP. Kode reset kata sandi ditulis ke `backend/storage/logs/laravel.log`. Cari tulisan `Kode reset kata sandi MeeFlight`.

## Ringkasan API

Semua rute berawalan `/api`. Selain kelompok Akun, semua rute memerlukan token (`Authorization: Bearer ...`), dan setiap data hanya bisa diakses pemiliknya.

| Kelompok | Rute |
|---|---|
| Akun (publik) | `POST register`, `POST register/check`, `POST login`, `POST password/forgot`, `POST password/reset` |
| Profil | `GET me`, `POST profile`, `POST logout` |
| Penerbangan | `GET bookings`, `POST bookings`, `POST bookings/sample`, `POST bookings/{id}/passengers`, `POST passengers/{id}` |
| Check-in | `GET bookings/{id}/seats`, `POST bookings/{id}/seats/check`, `POST bookings/{id}/checkin` |
| Pembayaran | `GET payments`, `POST payments` |
| Bantuan | `GET/POST assistance-requests`, `GET/POST complaints` |
| Notifikasi | `GET notifications`, `POST notifications/read-all`, `POST notifications/{id}/read` |

## Keamanan

- Kata sandi disimpan sebagai hash.
- Login dan lupa kata sandi dibatasi jumlah percobaannya per menit.
- Data penerbangan, pembayaran, bantuan, dan notifikasi hanya bisa diakses pemiliknya.
- Kode reset kata sandi disimpan sebagai hash dan kedaluwarsa dalam 15 menit.
- Panel petugas memakai sesi dan pemeriksaan `is_admin`. Lampiran keluhan tidak disimpan di folder publik.

## Catatan dan batasan

- Pembayaran adalah simulasi dan belum terhubung ke penyedia pembayaran sungguhan.
- Data penerbangan dimasukkan manual oleh pengguna dan belum diambil dari maskapai. Terminal, gate, dan grup boarding terisi otomatis sebagai simulasi sampai petugas mengisinya.
- Notifikasi dimuat saat masuk, saat layar Notifikasi dibuka, dan saat ditarik ke bawah. Belum ada push notification.
- Server masih berjalan di lingkungan lokal tanpa HTTPS.

## Tahapan pengembangan

1. Fondasi server: proyek Laravel, database, Sanctum, endpoint `ping`.
2. Akun: daftar, masuk, keluar, masuk otomatis, edit profil, lupa kata sandi.
3. Penerbangan dan penumpang per akun.
4. Check-in: kursi, bagasi, dan status check-in tersimpan di server.
5. Pembayaran dan bukti pembayaran.
6. Permintaan bantuan dan keluhan dengan lampiran.
7. Panel petugas dan notifikasi dari server.

## Desain

Tampilan aplikasi mengikuti desain UI/UX Mee-Flight. Beberapa layar tidak ada di desain awal (misalnya Tambah Penerbangan, Notifikasi, dan panel petugas) dan dibuat dengan gaya visual yang sama: navy, biru, dan oranye.