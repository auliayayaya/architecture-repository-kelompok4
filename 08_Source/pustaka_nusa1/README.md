# PUSTAKA NUSA

**Sistem Informasi Perpustakaan - Mitra awal: SMA Negeri 9 Kota Jambi**

PUSTAKA NUSA merupakan aplikasi berbasis web yang dikembangkan untuk membantu pengelolaan administrasi dan layanan perpustakaan SMA Negeri 9 Kota Jambi. Aplikasi dibangun menggunakan Laravel 12 dengan basis data relasional yang menerapkan prinsip normalisasi 3NF.

## Teknologi

- **Backend:** Laravel 12, PHP 8.2+
- **Frontend:** Blade, HTML, CSS, JavaScript
- **Database:** MySQL/MariaDB
- **Dependency Manager:** Composer 2
- **Web Server:** Apache (untuk konfigurasi Docker)

## Persyaratan Sistem

- PHP 8.2 atau lebih baru.
- Composer 2.
- MySQL/MariaDB atau SQLite.
- Ekstensi PHP: `mbstring`, `xml`, `ctype`, `json`, `fileinfo`, dan `pdo_mysql` atau `pdo_sqlite`.

## Instalasi dan Menjalankan Aplikasi

1. Instal dependensi:

```bash
composer install
```

2. Salin `.env.example` menjadi `.env`:

```bash
# Windows
Copy-Item .env.example .env

# Linux/macOS
cp .env.example .env
```

3. Buat application key:

```bash
php artisan key:generate
```

4. Buat database `simpus_smanes`, kemudian sesuaikan konfigurasi `DB_*` pada `.env`.

5. Jalankan migrasi dan seeder untuk database pengembangan yang masih boleh direset:

```bash
php artisan migrate:fresh --seed
```

6. Buat symbolic link penyimpanan file:

```bash
php artisan storage:link
```

7. Jalankan aplikasi:

```bash
php artisan serve
```

Buka aplikasi melalui `http://localhost:8000`.

**Perhatian:** `migrate:fresh` menghapus seluruh tabel beserta datanya. Jangan menjalankan perintah tersebut pada staging atau produksi.

## Akun Demo

Akun demo menggunakan password yang dikonfigurasi melalui environment variable `PASSWORD_DEMO`.

| Peran | Email | Hak Akses |
|---|---|---|
| Admin | admin@perpus.test | Seluruh menu administrasi |
| Admin | nadia.puspitasari@perpus.test | Seluruh menu administrasi |
| Admin | rizal.firmansyah@perpus.test | Seluruh menu administrasi |
| Kepala | kepala@perpus.test | Dashboard, katalog, Aturan Sirkulasi, dan laporan |
| Siswa | siswa1@perpus.test sampai siswa3@perpus.test | Dashboard, katalog, dan riwayat pribadi |

Siswa yang belum memiliki akun dapat melakukan registrasi melalui `/daftar` menggunakan NIS yang telah terdaftar pada sistem.

## Fitur Utama

- Autentikasi dan pengelolaan hak akses berdasarkan peran.
- Pengelolaan data anggota dan keanggotaan.
- Pengelolaan buku, eksemplar, kategori, penerbit, dan pengarang.
- Katalog dan informasi ketersediaan buku.
- Transaksi peminjaman dan pengembalian.
- Perhitungan denda otomatis.
- Kartu anggota dan identifikasi barcode eksemplar.
- Audit log aktivitas sistem.
- Dashboard dan laporan perpustakaan.

## Struktur Basis Data

Basis data terdiri atas **19 tabel aplikasi** yang dikelompokkan menjadi:

| Kelompok | Tabel |
|---|---|
| Akun | `peran`, `users` |
| Anggota | `anggota`, `tahun_ajaran`, `kelas`, `keanggotaan` |
| Katalog | `kategori`, `penerbit`, `pengarang`, `jenis_koleksi`, `buku`, `buku_pengarang`, `eksemplar` |
| Sirkulasi | `aturan_sirkulasi`, `peminjaman`, `detail_peminjaman`, `pengembalian`, `denda` |
| Pendukung | `audit_log` |

Stok dan status ketersediaan buku dihitung berdasarkan data eksemplar. Proses peminjaman dan pengembalian menggunakan transaksi database melalui `SirkulasiService` untuk menjaga konsistensi data.

## Pengujian

Pengujian otomatis dapat dijalankan menggunakan:

```bash
php artisan test
```

Pengujian mencakup:

- `DendaCalculatorTest`: pengujian perhitungan denda.
- `SirkulasiTest`: pengujian proses peminjaman dan pengembalian.
- `AksesPeranTest`: pengujian hak akses pengguna.

## Catatan

- File `.env` berisi konfigurasi rahasia dan tidak boleh diunggah ke repository.
- Data demo digunakan untuk kebutuhan pengembangan dan demonstrasi.
- Foto anggota disimpan pada private disk, sedangkan sampul buku menggunakan public disk.
- Logo pada `public/images/logo.svg` masih berupa placeholder dan perlu diganti dengan logo resmi sekolah.
- Dockerfile disiapkan untuk deployment menggunakan PHP 8.3 dan Apache. Pengujian deployment perlu dilakukan sebelum digunakan pada lingkungan produksi.

---

**PUSTAKA NUSA – Sistem Informasi Perpustakaan**