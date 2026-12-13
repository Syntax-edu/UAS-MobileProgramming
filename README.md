# Game Explorer

Aplikasi Flutter untuk menjelajahi katalog game free-to-play PC dan browser dari FreeToGame. Proyek Pemrograman Mobile ini dikembangkan dari versi UTS menjadi UAS di workspace yang sama, dengan nama package `uts_mobile_api`. [FreeToGame.com](https://www.freetogame.com)

## Fitur

- Katalog dinamis dengan thumbnail, judul, deskripsi singkat, genre, dan platform.
- Pencarian judul tanpa membedakan huruf besar/kecil dan filter genre dari data API. Keduanya diproses lokal dan dapat digabung.
- Detail melalui route `Navigator`: deskripsi lengkap, pengembang, penerbit, tanggal rilis, status, spesifikasi minimum, dan screenshot jika tersedia.
- `FutureBuilder` pada katalog dan detail untuk loading, success, dan error.
- Pesan data kosong dan pencarian tanpa hasil; tombol reset filter.
- Retry, tombol muat ulang, dan pull-to-refresh katalog.
- Fallback gambar dan field opsional null. Thumbnail dan screenshot pada web menggunakan elemen HTML agar gambar lintas domain tetap dapat ditampilkan tanpa memerlukan header CORS gambar.
- Tautan situs game, profil game, serta atribusi aktif kepada FreeToGame.

## Pengembangan UTS menjadi UAS

| Aspek | UTS | UAS |
|---|---|---|
| Halaman utama | Katalog dan Detail | Katalog, Favorit, dan Detail |
| Navigasi | Tap kartu Katalog untuk membuka Detail | Material 3 `NavigationBar` dengan tab Katalog dan Favorit. Kedua tab dapat membuka Detail dan menerima kembali dari Detail. |
| State Katalog | Query dan genre bertahan ketika kembali dari Detail | Query, pilihan genre, dan posisi gulir juga bertahan saat berpindah tab. |
| Favorit | Belum tersedia | Ikon hati di Katalog, Detail, dan daftar Favorit. Perubahan langsung tampil di semua halaman. |
| Penyimpanan | Data katalog dan detail diambil dari API | Snapshot favorit tersimpan secara lokal. Favorit dapat ditampilkan saat permintaan katalog gagal. |
| Muat ulang | Tombol AppBar, pull-to-refresh, dan retry | Jalur lama tetap tersedia. Request katalog dijaga agar tidak tumpang tindih. Filter genre kembali ke semua genre jika pilihan hilang dari data terbaru. |

`ExplorerShell` memakai `IndexedStack` untuk menjaga state tab. Katalog dan Favorit membuka route `DetailPage` yang sama melalui `Navigator`. Tautan atribusi FreeToGame tetap tersedia di Katalog dan Detail.

`FavoritesStore` memakai `ChangeNotifier` dan `SharedPreferencesAsync` dari `shared_preferences`. Setelah penyimpanan selesai dimuat, ikon hati aktif dan mengikuti status `Game.id`. Setiap favorit menyimpan ID, judul, thumbnail, deskripsi singkat, genre, dan platform. Store menahan aksi favorit baru selama penyimpanan berlangsung agar perubahan tidak saling menimpa. Jika penulisan gagal, UI memulihkan status sebelumnya dan menampilkan pesan. Saat membaca data, store mengabaikan entri tidak valid, menyatukan ID duplikat, dan memakai daftar kosong jika format snapshot rusak. Detail dan gambar jaringan tetap bergantung pada ketersediaan API dan URL gambar.

### Skenario demo UAS

1. Buka Katalog, cari judul, lalu pilih genre. Ketuk hati pada sebuah kartu dan perhatikan ikon berubah tanpa membuka Detail.
2. Buka tab **Favorit** dan ketuk kartu game. Pastikan hati di Detail terisi, lalu kembali ke daftar Favorit.
3. Tutup dan buka lagi aplikasi pada perangkat atau profil browser yang sama. Buka tab Favorit dan periksa game yang tersimpan.
4. Hapus game lewat ikon hati di Favorit. Kembali ke Katalog dan periksa bahwa ikon kembali kosong.

## API

- Katalog: `GET https://www.freetogame.com/api/games` → array object game.
- Detail: `GET https://www.freetogame.com/api/game?id={id}` → satu object game.
- Tidak memerlukan API key. Data dan gambar berasal dari FreeToGame, dengan konten deskripsi mengikuti bahasa sumber.
- [Dokumentasi resmi](https://www.freetogame.com/api-doc) dan [analisis field](docs/ANALISIS_API.md).
- Service memeriksa HTTP 200, mem-parsing JSON menjadi model, dan memberi pesan untuk kegagalan koneksi, timeout 20 detik, status non-200, serta format respons yang tidak valid.
- Tidak ada data dummy atau fallback katalog offline di aplikasi. Fixture hanya terdapat di folder `test/` untuk pengujian terkontrol.

## Teknologi

- Flutter / Dart (constraint SDK Dart `^3.12.2`).
- Material Design 3.
- `http`: HTTP request asynchronous.
- `url_launcher`: membuka tautan game dan atribusi sumber di browser.
- `shared_preferences` 2.5.6: menyimpan snapshot favorit melalui `SharedPreferencesAsync`.
- `Future`, `async/await`, `FutureBuilder`, `Navigator`.
- `flutter_test` dan `MockClient` dari `http/testing.dart` untuk tes otomatis.

## Struktur Project

```text
lib/
  main.dart                    # Entry point dan tema MaterialApp
  models/
    game.dart                  # Model katalog, fromJson, format tanggal
    game_detail.dart           # Model detail dan spesifikasi minimum
  services/
    api_service.dart           # Request, status, JSON parsing, exception
    favorites_store.dart       # State bersama dan penyimpanan lokal
  pages/
    explorer_shell.dart        # NavigationBar dan state kedua tab
    home_page.dart             # Katalog, FutureBuilder, pencarian/filter
    favorites_page.dart        # Daftar dan empty state favorit
    detail_page.dart           # Route detail dengan request berdasarkan ID
  widgets/
    game_card.dart             # Card setiap game
    favorite_button.dart       # Ikon hati dan feedback kegagalan
    game_image.dart            # Image.network + loading/errorBuilder
    request_state.dart         # Pesan error/kosong + retry
    external_link.dart         # Tautan eksternal dan penanganan kegagalan
test/
  api_service_test.dart        # Model dan HTTP dengan MockClient
  favorites_store_test.dart    # Penyimpanan, ID unik, dan pemulihan state
  favorites_widget_test.dart   # Interaksi tab, Detail, dan Favorit
  widget_test.dart             # Regresi katalog dan Detail
  live_api_test.dart           # Tes FreeToGame yang diaktifkan dengan flag
  fake_preferences.dart        # Pengganti penyimpanan perangkat saat tes
  fixtures.dart                # Contoh respons API untuk tes
docs/                          # Analisis API, bahan laporan, hasil pengujian
```

## Cara Menjalankan

Siapkan Flutter stable dengan Dart yang memenuhi constraint, internet, serta emulator Android atau HP dengan USB debugging. Pastikan `flutter doctor` menunjukkan Android toolchain siap dan `flutter devices` menampilkan perangkat.

```bash
flutter pub get
flutter devices
flutter run
```

Jika ada beberapa device, gunakan `flutter run -d <device-id>`. Android memiliki izin `INTERNET` pada manifest utama sehingga build release dapat mengakses API. iOS menggunakan HTTPS; macOS memiliki entitlement koneksi keluar.

Build APK ketika Android SDK tersedia:

```bash
flutter build apk --release
```

Alternatif desktop Windows memerlukan Visual Studio dengan workload **Desktop development with C++**:

```bash
flutter run -d windows
```

**Target utama adalah aplikasi native.** FreeToGame mendokumentasikan akses CORS melalui RapidAPI. Request langsung dari Flutter Web dapat diblokir browser; jangan menganggap keberhasilan build web sebagai keberhasilan akses data web. Versi ini tidak menambahkan proxy maupun kunci RapidAPI.

## Pemeriksaan

```bash
dart format lib test
flutter analyze
flutter test
# Tes jaringan sungguhan, terpisah dari tes yang deterministik:
flutter test test/live_api_test.dart --dart-define=RUN_LIVE_API=true
```

Tes API asli memanggil dua endpoint melalui service produksi dan memerlukan koneksi internet. Tanpa flag, tes tersebut dilewati. Catatan pengujian versi UTS tersedia di [PENGUJIAN.md](docs/PENGUJIAN.md).

### Hasil pengujian UAS — 10 Desember 2026

| Pemeriksaan | Hasil |
|---|---|
| `flutter test --no-pub` sebelum perubahan UAS | 24 lulus, 1 tes API asli dilewati. |
| `flutter pub get` | Berhasil. `shared_preferences` terpasang pada versi 2.5.6. |
| `dart format lib test` | 21 file lulus pemeriksaan format akhir. |
| `flutter analyze` | `No issues found!` |
| `flutter test` | 38 lulus, 1 tes API asli dilewati sesuai konfigurasi default. |
| Tes FreeToGame dengan `RUN_LIVE_API=true` | Lulus. Service membaca 417 game, 21 genre, serta Detail Overwatch dengan 3 screenshot pada saat pengujian. |

Tes regresi mencakup pencegahan refresh tumpang tindih, sinkronisasi genre setelah refresh, dan pemeliharaan query, genre, serta posisi gulir ketika pindah tab. Tes favorit memeriksa penyimpanan dan pemulihan state dengan HTTP dan penyimpanan pengganti yang terkontrol. Jika plugin penyimpanan gagal diinisialisasi, Katalog tetap tersedia dan tab Favorit menampilkan opsi untuk mencoba lagi.

Verifikasi pra-publikasi pada 13 Desember 2026 menghasilkan `No issues found!` dari `flutter analyze`. `flutter test` meluluskan 38 tes dan melewati satu tes API asli sesuai konfigurasi default.

## Screenshot

Folder `docs/screenshots/` disiapkan untuk screenshot yang diambil dari aplikasi berjalan.

| Tampilan | File yang disarankan |
|---|---|
| Katalog berhasil dimuat | `01-katalog.png` |
| Pencarian dan filter genre | `02-pencarian-filter.png` |
| Detail dan deskripsi | `03-detail.png` |
| Spesifikasi dan screenshot game | `04-spesifikasi.png` |
| Loading request | `05-loading.png` |
| Error dan tombol Coba Lagi | `06-error-retry.png` |
| Pencarian tanpa hasil | `07-tanpa-hasil.png` |
| Tab Favorit dengan game tersimpan | `08-favorit.png` |
| Detail game dari Favorit dengan hati terisi | `09-detail-favorit.png` |
| Empty state setelah favorit terakhir dihapus | `10-favorit-kosong.png` |

## Bahan Laporan UTS

Lihat [LAPORAN_UTS.md](docs/LAPORAN_UTS.md) untuk BAB I–III, alur asynchronous, file/potongan kode yang cocok dilampirkan, dan daftar screenshot. Sesuaikan identitas mahasiswa dan lampirkan bukti pengujian perangkat yang sebenarnya sebelum dikumpulkan.
