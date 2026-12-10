# Bahan Laporan UTS — Game Explorer

Nama/NIM/Kelas: isi sesuai identitas mahasiswa. Dokumen ini menjelaskan implementasi dalam repository, bukan klaim bahwa seluruh platform telah diuji. Bukti dan batas pengujian ada pada [PENGUJIAN.md](PENGUJIAN.md).

## BAB I — PENDAHULUAN

### 1.1 Latar Belakang dan Gambaran Aplikasi

Pengguna yang mencari game free-to-play membutuhkan informasi ringkas mengenai genre, platform, dan spesifikasi game. Membuka setiap halaman game secara terpisah memerlukan waktu. Game Explorer menyediakan katalog dalam antarmuka mobile agar pengguna dapat mencari judul, menyaring genre, dan membaca informasi detail melalui satu aplikasi.

Aplikasi ditujukan kepada pengguna yang ingin menjelajahi game gratis untuk PC atau browser. Tujuan teknisnya adalah menerapkan HTTP request, pemetaan JSON ke object Dart, asynchronous programming, dan penanganan kondisi pemuatan data. Informasi diambil secara dinamis dari FreeToGame; aplikasi memerlukan internet dan tidak menyediakan permainan langsung di dalam aplikasi.

### 1.2 Fitur Aplikasi

Fitur yang diimplementasikan adalah katalog bergambar, pencarian judul lokal, filter genre dinamis, detail game melalui Navigator, deskripsi lengkap, informasi pengembang/penerbit/tanggal rilis, spesifikasi minimum dan screenshot jika tersedia, refresh katalog, retry request, serta tautan sumber/game. Kondisi loading, error, data kosong, dan hasil pencarian kosong ditampilkan secara eksplisit. Gambar gagal dimuat diganti placeholder.

## BAB II — PEMBAHASAN

### 2.1 Persiapan Project dan Package

Project awal merupakan template Flutter counter. Kode demo dan tes counter diganti dengan Game Explorer. `main.dart` sekarang hanya menjalankan aplikasi dan mengatur MaterialApp, tema, judul, serta halaman awal.

Folder `models/` memuat `Game`, `GameDetail`, dan `SystemRequirements`. Folder `services/` memuat komunikasi HTTP dan parsing. Folder `pages/` memuat HomePage dan DetailPage. Folder `widgets/` memuat kartu, gambar, pesan status, dan tautan yang dipakai ulang. Struktur ini memisahkan tanggung jawab tanpa menambahkan state management kompleks.

Package `http` digunakan untuk GET asynchronous dan `url_launcher` untuk membuka tautan eksternal. `flutter_test` digunakan untuk unit/widget test; `MockClient` tersedia dari package http sehingga tidak perlu package mocking tambahan. Izin INTERNET ditambahkan pada manifest utama Android. macOS mendapat entitlement koneksi keluar. Semua endpoint menggunakan HTTPS.

### 2.2 Desain Antarmuka Pengguna

Home Page menampilkan AppBar Game Explorer dan tombol muat ulang. Form pencarian dan dropdown genre berada di atas daftar kartu. Setiap kartu berisi thumbnail, genre, judul, ringkasan, dan platform. Jumlah hasil membantu pengguna memahami gabungan pencarian dan filter. Data ditampilkan menggunakan `ListView.builder` agar kartu dibuat sesuai kebutuhan layar.

Detail Page dibuka melalui `Navigator.push` dan `MaterialPageRoute`, lalu mengirim GET berdasarkan ID game. Halaman menampilkan gambar utama, judul, chip genre/platform/status, deskripsi lengkap, metadata, spesifikasi minimum, dan daftar screenshot horizontal jika tersedia. Tombol kembali menggunakan navigasi standar Flutter.

Saat request berlangsung, CircularProgressIndicator ditampilkan. Jika request gagal, halaman menampilkan pesan dan tombol Coba Lagi. Respons katalog kosong menghasilkan teks Data tidak tersedia. Pencarian tanpa hasil menyediakan Reset filter. `Image.network` memakai loadingBuilder dan errorBuilder agar kegagalan gambar tidak merusak halaman.

Daftar screenshot untuk laporan:

1. Katalog setelah data API berhasil dimuat.
2. Indikator loading saat request masih berlangsung.
3. Hasil pencarian judul dengan filter genre aktif.
4. Pencarian tanpa hasil beserta tombol reset.
5. Detail game dan deskripsi lengkap.
6. Spesifikasi minimum dan galeri screenshot.
7. Error koneksi beserta tombol Coba Lagi, lalu hasil setelah koneksi kembali.
8. Placeholder gambar ketika URL gambar gagal dimuat, jika dapat direproduksi pada perangkat.

### 2.3 Implementasi Pengambilan dan Pengolahan Data API

Katalog menggunakan `https://www.freetogame.com/api/games` dengan root array. Detail menggunakan `https://www.freetogame.com/api/game?id={id}` dengan root object. [ANALISIS_API.md](ANALISIS_API.md) memuat field dan tipe data yang diperiksa langsung dari respons API.

`ApiService._getJson` menjalankan `_client.get(uri)` dengan header Accept application/json dan batas waktu 20 detik. Fungsi memeriksa `response.statusCode == 200` sebelum memproses body. Status selain 200 menghasilkan ApiException, termasuk pesan khusus HTTP 404. Body bytes diubah dari UTF-8 menjadi string, lalu `jsonDecode` mengubah JSON menjadi struktur Dart.

`fetchGames` memastikan root adalah List, memeriksa setiap item sebagai Map, dan memanggil `Game.fromJson`. Constructor tersebut memetakan field snake_case dari API ke properti Dart, misalnya `short_description` menjadi `shortDescription`. ID harus integer positif. Field teks opsional null mendapat fallback, dan tanggal yang tidak dapat diparsing menjadi null. `fetchGameDetail` memastikan root object serta ID sesuai permintaan, kemudian memanggil `GameDetail.fromJson`. Screenshot tanpa URL diabaikan dan spesifikasi yang tidak tersedia tetap null.

Fungsi request menghasilkan `Future<List<Game>>` dan `Future<GameDetail>`. Future menyatakan hasil yang akan tersedia setelah pekerjaan asynchronous selesai. Penggunaan `await` menunggu hasil request tanpa memblokir rendering antarmuka Flutter.

Future katalog dibuat dalam `initState` dan disimpan pada `_games`. Pemanggilan HTTP tidak dilakukan dalam `build`, sehingga pencarian, filter, dan rebuild tidak berulang kali mengakses server. FutureBuilder membaca Future tersebut: selama connectionState belum done ditampilkan loading; jika hasError ditampilkan pesan; jika daftar kosong ditampilkan empty state; jika berhasil ditampilkan katalog. Detail memakai pola yang sama dengan Future tersendiri.

Retry/refresh membuat Future baru dan memperbarui referensinya menggunakan setState dengan callback sinkron. RefreshIndicator menunggu penyelesaian request; error tetap ditangani FutureBuilder. Pencarian dilakukan dengan `toLowerCase().contains(...)`, sedangkan daftar genre berasal dari `toSet()` terhadap field genre dan diurutkan. Filter tidak mengubah data API sumber.

Alur utama:

```text
HomePage.initState → ApiService.fetchGames → HTTP GET
→ cek status → UTF-8 + jsonDecode → Game.fromJson → List<Game>
→ FutureBuilder → loading / error / empty / katalog
→ tap kartu → Navigator → DetailPage → fetchGameDetail(id)
→ GameDetail.fromJson → FutureBuilder → detail / error
```

File dan potongan kode yang cocok dimasukkan ke laporan:

| Pembahasan | File dan bagian kode |
|---|---|
| Entry point dan theme | `lib/main.dart`: main dan GameExplorerApp.build |
| Class model dan JSON | `lib/models/game.dart`: properti dan factory Game.fromJson |
| Data bertingkat | `lib/models/game_detail.dart`: GameDetail.fromJson dan SystemRequirements |
| HTTP/status/exception | `lib/services/api_service.dart`: _getJson |
| List hasil API | `lib/services/api_service.dart`: fetchGames |
| Async dan state UI | `lib/pages/home_page.dart`: initState, _reload, FutureBuilder |
| Navigasi | `lib/pages/home_page.dart`: onTap pada GameCard dan Navigator.push |
| Request detail | `lib/pages/detail_page.dart`: initState dan FutureBuilder |
| Gambar gagal | `lib/widgets/game_image.dart`: Image.network.errorBuilder |
| Pengujian | `test/api_service_test.dart`, `test/widget_test.dart`, `test/live_api_test.dart` |

Ambil potongan kode langsung dari file versi akhir agar sesuai hasil analyzer dan screenshot. Tidak perlu memasukkan seluruh file halaman yang panjang ke laporan.

## BAB III — PENUTUP

### 3.1 Kesimpulan

Game Explorer mengimplementasikan pengambilan data FreeToGame melalui HTTP, pemeriksaan status respons, parsing JSON menggunakan class model, serta Future dan FutureBuilder untuk pemrosesan asynchronous. Informasi disajikan melalui katalog dan detail, dengan pencarian serta filter genre lokal. Kondisi error, loading, data kosong, dan gambar gagal dimuat telah ditangani. Unit/widget test menyediakan verifikasi kondisi yang dapat direproduksi, sementara tes API asli memverifikasi kompatibilitas service dengan server. Hasil pengujian perangkat harus dinyatakan mengikuti bukti di dokumen pengujian.

### 3.2 Saran

Pengembangan berikutnya dapat menambahkan filter platform, pengurutan tanggal rilis, favorit lokal, serta cache katalog untuk akses terakhir saat offline. Dukungan web memerlukan solusi CORS yang resmi seperti integrasi RapidAPI atau backend milik sendiri. Pengujian lanjutan perlu dilakukan pada beberapa ukuran layar dan perangkat Android fisik. Fitur tersebut merupakan saran dan belum termasuk implementasi saat ini.
