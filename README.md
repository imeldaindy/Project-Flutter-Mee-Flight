# MeeFlight Flutter scaffold

Paket ini adalah kerangka folder Flutter berdasarkan 30 file desain PNG yang dikirim.
Ini bukan implementasi UI final: setiap file screen masih berupa placeholder agar
halaman-halaman punya tempat yang jelas sebelum layout dikodekan.

## Cara memasukkan ke project yang sudah ada

1. Ekstrak ZIP ini.
2. Salin isi folder `meeflight_flutter_scaffold` (folder `lib` dan `assets`) ke
   folder project Flutter kamu: `C:\Users\LENOVO\Downloads\meeflight`.
3. Izinkan Windows/VS Code menggabungkan folder. Jika ditanya replace `lib/main.dart`,
   pilih **Replace** karena file tersebut hanya starter sementara.
4. Buka terminal di root project dan jalankan:
   `flutter pub get`
5. Jalankan:
   `flutter analyze`

## Struktur

- `lib/core/` : konfigurasi umum aplikasi dan nama route.
- `lib/screens/auth/` : Splash, Welcome, Login, Register, Data Diri.
- `lib/screens/home/` : Home.
- `lib/screens/flights/` : pilihan maskapai, penerbangan, detail, riwayat.
- `lib/screens/checkin/` : alur check-in, penumpang, kursi, bagasi.
- `lib/screens/payment/` : pembayaran dan bukti pembayaran.
- `lib/screens/boarding_pass/` : E-Boarding Pass.
- `lib/screens/baggage/` : informasi bagasi.
- `lib/screens/support/` : Request Assistance, Help Center, keluhan, syarat.
- `lib/screens/profile/` : Profil.
- `assets/images/screens/` : seluruh 30 ekspor desain PNG, dengan nama file unik.

## Catatan

- Struktur ini dibuat dari nama file dan urutan desain di ZIP.
- Beberapa ekspor bernama `Pembayaran Bagasi.png` namun isi/urutan menunjukkan
  layar pembayaran berbeda; file aset diberi nama unik agar tidak saling menimpa.
- Belum ada backend, database, login sungguhan, navigasi final, atau integrasi API.
  Bagian-bagian tersebut akan ditambahkan setelah tampilan tiap halaman dibuat.
