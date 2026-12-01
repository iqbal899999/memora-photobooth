# Memora Photo Booth

Aplikasi mobile berbasis **Flutter** yang menghadirkan pengalaman photo booth ala studio Korea langsung dari HP — tanpa harus datang, antre, dan bayar di tempat. Pengguna bisa mengambil foto dengan timer, memilih template dan filter, menambahkan stiker dan teks, lalu menyimpan, membagikan, atau mencetak hasilnya sebagai strip foto 3:4.

Proyek mata kuliah **Mobile Programming** — PTIK semester 5, Universitas Muhammadiyah Kuningan.
Dosen: Sena Aditia Apriadi.

> 🌐 Website presentasi proyek: https://memora-photobooth-iqbal.web.app

## ✨ Fitur

- **Autentikasi** — daftar/masuk dengan NIM + kata sandi, atau masuk dengan Google (Firebase Auth); verifikasi OTP 6 digit via email.
- **Kamera Live Cam** — foto langsung dengan timer/countdown per pose, panduan grid pose, efek suara shutter dan flash; atau impor foto dari galeri HP.
- **Preview & Edit** — ganti template (Pink Glow, Pink Neon, Retro Tape, Soft Glow, Y2K, Strip, Minimalist), filter pastel, stiker, bingkai, dan teks kustom.
- **Simpan, Bagikan, Cetak** — hasil tersimpan sebagai PNG Ultra HD 1080p di galeri HP dan galeri aplikasi, bisa dibagikan ke media sosial atau dicetak sebagai strip fisik.
- **Galeri, Profil & Pengaturan** — kelola hasil foto, ubah profil, dan atur aplikasi (termasuk simpan otomatis) dari dalam aplikasi.

## 🛠️ Teknologi

- **Flutter + Dart** — satu basis kode (saat ini Android)
- **Firebase Authentication** — login, Google Sign-In, dan OTP email
- **CameraX** — kamera dan timer
- Android 7.0+ · Versi 1.0.0 · APK ±57,6 MB

## 🚀 Cara Menjalankan

```bash
flutter pub get
flutter run
```

Pastikan Flutter SDK sudah terpasang. Jalankan di emulator atau perangkat Android (Android 7.0+).

## 🔄 Alur Aplikasi

Buka aplikasi → onboarding → daftar/masuk → verifikasi OTP → beranda → kamera (timer) → preview & edit → simpan / bagikan / cetak.

## 📝 Catatan

- Folder `build/` dan `.dart_tool/` tidak ikut di-commit (sudah tercakup `.gitignore` bawaan Flutter).
- **Jangan commit** file keystore (`.jks`) dan `key.properties` — itu kredensial rilis.
- File APK tidak perlu di-commit; GitHub bukan tempat file biner besar.
- Kekurangan yang diketahui (disampaikan apa adanya saat presentasi): baru tersedia di Android, ukuran APK besar (memuat 3 arsitektur prosesor), OTP bergantung pada email, galeri belum tersimpan di cloud, dan nama paket masih bawaan (`com.example`).

## 👨‍💻 Pengembang

**Iqbal Tio Rivana** — NIM 241223015
**Indri Dwi Lestari** — NIM 241223017
**Maya Rosmayanti** — NIM 241223019
**Vanessa Reiva** — NIM 241223036
**Damsyr** — NIM 241223001
**Deva Raihan Gibran** — NIM 241223012,
PTIK 5A, Universitas Muhammadiyah Kuningan.
