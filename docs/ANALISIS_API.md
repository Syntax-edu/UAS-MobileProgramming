# Analisis FreeToGame API

Endpoint diperiksa pada 22 Oktober 2026 (Asia/Jakarta):

- [Katalog asli](https://www.freetogame.com/api/games).
- [Contoh detail asli, ID 540](https://www.freetogame.com/api/game?id=540).
- [Dokumentasi resmi](https://www.freetogame.com/api-doc).

## Respons katalog

Root berupa JSON array/List, bukan object dengan wrapper `data`. Setiap elemen merupakan object. Pada uji jaringan saat implementasi, service produksi berhasil membaca **419 game dan 20 genre**. Jumlah ini dapat berubah mengikuti API.

| Field | Tipe pada respons | Penggunaan |
|---|---|---|
| `id` | integer | Identifier, parameter request detail |
| `title` | string | Judul kartu dan pencarian lokal |
| `thumbnail` | string URL HTTPS | `Image.network` dengan fallback |
| `short_description` | string | Ringkasan kartu |
| `genre` | string | Label dan filter kategori lokal |
| `platform` | string | PC (Windows), Web Browser, atau nilai sumber lain |
| `publisher` | string | Informasi penerbit di detail |
| `developer` | string | Informasi pengembang di detail |
| `release_date` | string `yyyy-MM-dd` | Diubah menjadi `DateTime?`, ditampilkan `dd/MM/yyyy` |
| `game_url` | string URL | Tautan situs game |
| `freetogame_profile_url` | string URL | Tautan profil dan atribusi |

Contoh nilai yang diverifikasi: ID `540`, judul `Overwatch`, genre `Shooter`, pengembang `Blizzard Entertainment`, tanggal rilis `2022-10-04`. Model hanya memakai field yang tersedia. Game Explorer tidak mengarang rating, harga, ukuran unduhan, ataupun jumlah pemain.

## Respons detail

Root `/game?id=540` berupa JSON object. Field katalog muncul kembali; nilai platform detail dapat berbeda redaksinya (misalnya `Windows`). UI detail memakai nilai dari respons detail.

| Field tambahan | Tipe | Penggunaan |
|---|---|---|
| `description` | string | Deskripsi lengkap |
| `status` | string | Label status dari API, misalnya Live |
| `minimum_system_requirements` | object bila tersedia | Model `SystemRequirements?` |
| `minimum_system_requirements.os` | string | Sistem operasi |
| `minimum_system_requirements.processor` | string | Prosesor |
| `minimum_system_requirements.memory` | string | RAM |
| `minimum_system_requirements.graphics` | string | Grafis |
| `minimum_system_requirements.storage` | string | Penyimpanan |
| `screenshots` | array object | Galeri horizontal |
| `screenshots[].id` | integer | Tersedia di API, tidak diperlukan UI |
| `screenshots[].image` | string URL | Gambar screenshot |

Pada sampel Overwatch terdapat tiga screenshot dan spesifikasi minimum. Ketersediaannya tidak diasumsikan sama untuk semua game. Field null, object spesifikasi yang tidak tersedia, dan screenshot kosong mendapat pesan yang sesuai.

## Keputusan implementasi

- Konsep **Game Explorer** cocok untuk data katalog free-to-play PC/browser. Ini tidak berarti seluruh game dapat dimainkan di Android.
- Satu GET katalog saat halaman pertama dibuka, lalu GET detail saat sebuah item ditekan.
- Pencarian judul dan filter genre lokal berasal dari katalog yang sama, tanpa request per ketikan dan tanpa hardcode daftar genre.
- Future disimpan di State agar rebuild karena pencarian/filter tidak memicu request ulang.
- HTTP non-200 menghasilkan `ApiException`; bentuk root dan ID diverifikasi. ID wajib integer positif, sedangkan teks opsional diberi fallback dan tanggal memakai `DateTime.tryParse`.
- Timeout 20 detik; UI memiliki retry. Tidak ada mock data yang menggantikan API pada runtime.
- [Ketentuan sumber](https://www.freetogame.com/api-doc) meminta atribusi dengan tautan aktif, disediakan pada katalog, detail, dan README.
- Dokumen API menyebut akses CORS melalui RapidAPI. Aplikasi ini memprioritaskan native dan tidak memasang proxy publik ataupun menonaktifkan keamanan browser.
