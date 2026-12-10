# Game Explorer

Aplikasi Flutter untuk menjelajahi katalog game free-to-play PC dan browser dari API asli [FreeToGame.com](https://www.freetogame.com). Dibuat dengan struktur sederhana untuk UTS Pemrograman Mobile. Aplikasi ini adalah katalog informasi, bukan tempat memainkan atau mengunduh game secara langsung.

## Fitur

- Katalog dinamis dengan thumbnail, judul, deskripsi singkat, genre, dan platform.
- Pencarian judul tanpa membedakan huruf besar/kecil dan filter genre dari data API. Keduanya diproses lokal dan dapat digabung.
- Detail melalui route `Navigator`: deskripsi lengkap, pengembang, penerbit, tanggal rilis, status, spesifikasi minimum, dan screenshot jika tersedia.
- `FutureBuilder` pada katalog dan detail untuk loading, success, dan error.
- Pesan data kosong dan pencarian tanpa hasil; tombol reset filter.
- Retry, tombol muat ulang, dan pull-to-refresh katalog.
- Fallback gambar dan field opsional null. Thumbnail dan screenshot pada web menggunakan elemen HTML agar gambar lintas domain tetap dapat ditampilkan tanpa memerlukan header CORS gambar.
- Tautan situs game, profil game, serta atribusi aktif kepada FreeToGame.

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
  pages/
    home_page.dart             # Katalog, FutureBuilder, pencarian/filter
    detail_page.dart           # Route detail dengan request berdasarkan ID
  widgets/
    game_card.dart             # Card setiap game
    game_image.dart            # Image.network + loading/errorBuilder
    request_state.dart         # Pesan error/kosong + retry
    external_link.dart         # Tautan eksternal dan penanganan kegagalan
test/                          # Tes model, service, widget, dan API asli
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

Tes API asli memanggil dua endpoint menggunakan service produksi dan memerlukan koneksi internet. Tanpa flag, tes tersebut dilewati. Hasil dan keterbatasan lingkungan dicatat dalam [PENGUJIAN.md](docs/PENGUJIAN.md).

## Screenshot

Placeholder berikut untuk screenshot dari aplikasi yang berjalan di perangkat. Simpan gambar di `docs/screenshots/` lalu tambahkan Markdown gambar sesuai nama file.

| Tampilan | File yang disarankan |
|---|---|
| Katalog berhasil dimuat | `01-katalog.png` |
| Pencarian dan filter genre | `02-pencarian-filter.png` |
| Detail dan deskripsi | `03-detail.png` |
| Spesifikasi dan screenshot game | `04-spesifikasi.png` |
| Loading request | `05-loading.png` |
| Error dan tombol Coba Lagi | `06-error-retry.png` |
| Pencarian tanpa hasil | `07-tanpa-hasil.png` |

## Bahan Laporan UTS

Lihat [LAPORAN_UTS.md](docs/LAPORAN_UTS.md) untuk BAB I–III, alur asynchronous, file/potongan kode yang cocok dilampirkan, dan daftar screenshot. Sesuaikan identitas mahasiswa dan lampirkan bukti pengujian perangkat yang sebenarnya sebelum dikumpulkan.
