# Pengujian Game Explorer

## Pembaruan gambar Chrome — 29 Oktober 2026

`GameImage` kini mengatur `Image.network.webHtmlElementStrategy` menjadi
`WebHtmlElementStrategy.prefer`. Thumbnail katalog, gambar utama detail, dan
screenshot tetap memakai URL asli API, tetapi pada web dimuat melalui elemen
HTML `<img>` agar tidak memerlukan header CORS untuk membaca bytes gambar.
Fallback gambar gagal tetap tersedia. Perubahan ini khusus cara pemuatan gambar,
bukan solusi CORS untuk endpoint JSON katalog/detail.

Verifikasi: `flutter analyze` bersih, `flutter test` lulus 24 tes dengan 1 tes
jaringan dilewati, dan `flutter build web` berhasil. Pemeriksaan visual Chrome
belum dilakukan karena host akses browser tidak tersedia pada sesi ini.

Tanggal: **22 Oktober 2026 (Asia/Jakarta)**. Lingkungan: Flutter **3.44.9**, Dart **3.12.2**, host Windows. Emulator: **Pixel 5 / emulator-5554, Android 17 API 37, x86_64**.

## Hasil pemeriksaan

| Perintah | Hasil aktual |
|---|---|
| `flutter pub get` | Berhasil; dependency dan lockfile terpasang |
| `dart format lib test` | 14 file; pemeriksaan terakhir tidak mengubah file |
| `flutter analyze` | **No issues found** |
| `flutter test --dart-define=RUN_LIVE_API=true` | **25 tes lulus**, termasuk 1 tes API asli |
| `flutter build apk --debug` | Berhasil menghasilkan `build/app/outputs/flutter-apk/app-debug.apk` |
| `flutter run -d emulator-5554 --debug --use-application-binary build/app/outputs/flutter-apk/app-debug.apk` | APK terpasang; engine Flutter dimuat dan Dart VM Service tersedia |
| `flutter run -d windows --debug` | Tidak dapat dibangun karena Visual Studio C++ toolchain belum terpasang |

APK debug adalah hasil build pengembangan; build release belum dijalankan. Folder build diabaikan oleh `.gitignore` dan APK tidak perlu dimasukkan ke repository GitHub.

## Tabel skenario

Kolom hasil membedakan unit/widget test terkontrol, request API asli dari host, dan startup aplikasi native. Fixture hanya digunakan oleh test; aplikasi normal tetap mengambil data API asli.

| No | Skenario | Hasil yang Diharapkan | Hasil Aktual | Status |
|----|----------|----------------------|--------------|--------|
| 1 | Aplikasi berhasil dibuka | Flutter menjalankan halaman awal | Build APK dan startup emulator berhasil; HomePage dirender pada widget test | Lulus startup; visual manual belum diverifikasi |
| 2 | Data API berhasil dimuat | GET katalog menghasilkan model game | Service produksi membaca 419 game dan 20 genre dari API asli pada tes jaringan host | Lulus API asli |
| 3 | Loading saat request berlangsung | CircularProgressIndicator tampil | Widget test memakai request yang ditunda dengan Completer; indikator muncul sebelum respons | Lulus otomatis |
| 4 | Data tampil setelah request berhasil | Card/judul/jumlah hasil terlihat | Widget test menemukan Overwatch dan jumlah game setelah respons HTTP 200 | Lulus otomatis |
| 5 | Gambar gagal dimuat | Fallback tanpa crash | Request gambar mendapat HTTP 400 dalam widget test; teks Gambar tidak tersedia muncul tanpa exception UI | Lulus otomatis |
| 6 | Request gagal | Pesan error dan tombol Coba Lagi | HTTP 500 pada widget test menampilkan Data gagal dimuat | Lulus otomatis |
| 7 | Retry katalog | Request baru memperbarui halaman | Request pertama gagal, request kedua HTTP 200; kartu tampil dan jumlah request menjadi dua | Lulus otomatis |
| 8 | Buka detail dan kembali | Navigator membuka detail sesuai ID dan bisa kembali | Tap kartu membuka route; error detail 404, retry berhasil, deskripsi ditemukan setelah scroll; kembali ke Home | Lulus otomatis |
| 9 | Respons detail asli | ID sesuai dan deskripsi terbaca | GET detail 540 menghasilkan Overwatch dan tiga URL screenshot | Lulus API asli |
| 10 | Data katalog kosong | Pesan Data tidak tersedia | Respons `[]` menampilkan pesan dan tombol retry | Lulus otomatis |
| 11 | Pencarian lokal | Judul cocok tanpa request tambahan | Input eLvEnAr menghasilkan satu game; input tanpa kecocokan menampilkan empty state; reset memulihkan daftar | Lulus otomatis |
| 12 | Filter genre dan pencarian | Hanya game sesuai gabungan kriteria | Strategy menghasilkan Elvenar; pencarian Overwatch pada genre tersebut menghasilkan nol; reset mengembalikan daftar | Lulus otomatis |
| 13 | Pull-to-refresh | GET katalog baru dan data diperbarui | Gesture tarik memicu request kedua dan mengganti daftar | Lulus otomatis |
| 14 | Null dan respons rusak | Fallback aman atau exception terkontrol | Null teks/tanggal/spesifikasi ditangani; JSON rusak, root salah, item salah, ID salah dan detail ID berbeda ditolak | Lulus otomatis |
| 15 | Gangguan koneksi/status | Pesan jelas, tidak dianggap sukses | ClientException, TimeoutException, HTTP 404/429/500 menjadi ApiException | Lulus otomatis |
| 16 | Layar kecil | Tidak ada RenderFlex overflow | Widget test lebar 320 piksel selesai tanpa exception | Lulus otomatis |
| 17 | Tautan eksternal | Browser membuka URL game/sumber | Implementasi tersedia dengan validasi HTTPS dan SnackBar kegagalan; browser perangkat belum diuji manual | Belum diuji manual |
| 18 | Gambar dan galeri asli pada emulator | Gambar terunduh dan layout terbaca | URL gambar/screenshot diverifikasi melalui respons asli; tampilan emulator belum dapat diperiksa visual | Belum diverifikasi visual |

## Batas verifikasi dan pengujian manual lanjutan

Emulator berhasil dijalankan dan APK terpasang melalui Flutter CLI. Pengambilan tampilan melalui tool computer-use tidak selesai karena persetujuan akses aplikasi habis waktu (`Computer Use app approval timed out`). Karena itu dokumen ini tidak mengklaim screenshot emulator atau interaksi manual native telah diverifikasi. Peringatan frame terlewat muncul ketika startup debug emulator; tidak dilakukan pengukuran performa release.

Pengujian jaringan asli memakai service produksi dari test runner pada host; keberhasilan ini tidak disamakan dengan bukti bahwa semua gambar dan interaksi pada emulator sudah diperiksa. Android memiliki izin INTERNET pada manifest utama. Uji Android fisik, iOS, macOS, Linux, serta build release belum dilakukan. Windows terhambat toolchain lingkungan. Flutter Web memiliki batas CORS dari penyedia API.

Sebelum presentasi/laporan, lakukan pemeriksaan berikut pada emulator atau HP:

1. Buka aplikasi, tunggu daftar muncul, lalu ambil screenshot katalog dengan gambar.
2. Cari judul, pilih genre, hapus pencarian, dan kembali ke Semua genre.
3. Buka detail, scroll deskripsi/spesifikasi/screenshot, lalu tekan kembali.
4. Uji tautan situs game dan atribusi FreeToGame melalui browser perangkat.
5. Matikan koneksi perangkat, tekan muat ulang, tunggu maksimal 20 detik, dokumentasikan pesan error. Aktifkan koneksi lalu tekan Coba Lagi.
6. Ambil screenshot loading ketika request masih berlangsung. Jangan menggunakan data dummy sebagai bukti katalog asli.
7. Simpan screenshot pada `docs/screenshots/` dan masukkan ke bagian Screenshot di README. Isi hasil manual dengan bukti yang benar-benar diperoleh.

## Menjalankan ulang tes

```bash
flutter analyze
flutter test
flutter test test/live_api_test.dart --dart-define=RUN_LIVE_API=true
```

Tanpa flag `RUN_LIVE_API`, tes jaringan dilewati agar pemeriksaan lokal tidak bergantung ketersediaan server. Tes lainnya tidak memerlukan API hidup. Jumlah game, genre, dan screenshot pada API dapat berubah.
