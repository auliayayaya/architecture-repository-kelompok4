# SIMPUS SMANES

Sistem Informasi Perpustakaan SMA Negeri 9 Kota Jambi, dibangun dengan **Laravel 12** di atas
basis data **3NF** (19 tabel aplikasi).

## Persyaratan

- PHP 8.2 atau lebih baru (ekstensi: mbstring, xml, ctype, json, pdo_mysql atau pdo_sqlite, fileinfo)
- Composer 2
- MySQL/MariaDB (atau SQLite untuk uji coba cepat)

## Menjalankan

```bash
composer install
cp .env.example .env              # Windows: copy .env.example .env
php artisan key:generate
# buat database kosong "simpus_smanes", sesuaikan DB_* di .env
php artisan migrate:fresh --seed
php artisan storage:link          # agar sampul/foto unggahan tampil
php artisan serve
```

Buka http://localhost:8000. Pintasan: `composer setup` menjalankan langkah di atas.

> Tanpa server database: di `.env` isi `DB_CONNECTION=sqlite`, hapus baris `DB_HOST` sampai
> `DB_PASSWORD`, lalu `touch database/database.sqlite` sebelum `migrate:fresh --seed`.

## Akun demo (kata sandi `Simpus123!`)

| Peran | Email | Akses |
|---|---|---|
| Admin | admin@perpus.test | Semua menu |
| Admin | nadia.puspitasari@perpus.test, rizal.firmansyah@perpus.test | Semua menu |
| Kepala | kepala@perpus.test | Dashboard, Informasi Buku, Laporan |
| Siswa | siswa1@perpus.test (sampai siswa3) | Dashboard, Informasi Buku, Riwayat Saya |

Siswa lain mendaftar sendiri di `/daftar` memakai NIS yang sudah terdata (mis. `26000004`).
NIS yang tidak ada, atau sudah punya akun, ditolak.

## Struktur basis data

| Kelompok | Tabel |
|---|---|
| Akun | `peran`, `users` |
| Anggota | `anggota` (+`id_user`), `tahun_ajaran`, `kelas`, `keanggotaan` |
| Katalog | `kategori`, `penerbit`, `pengarang`, `jenis_koleksi`, `buku`, `buku_pengarang`, `eksemplar` |
| Sirkulasi | `aturan_sirkulasi`, `peminjaman`, `detail_peminjaman`, `pengembalian`, `denda` |
| Pendukung | `audit_log` |

Tabel bawaan Laravel: `migrations`, `sessions`, `cache`, `cache_locks`, `password_reset_tokens`.

Ketentuan penting:

- Stok dan status buku **dihitung dari `eksemplar`**, tidak disimpan di `buku`.
- Pengarang banyak-ke-banyak lewat `buku_pengarang` (kolom `urutan`).
- `detail_peminjaman` menyimpan `id_aturan_sirkulasi` yang berlaku saat transaksi, jadi mengubah tarif
  tidak mengubah transaksi lama.
- Pinjam (`peminjaman` + `detail_peminjaman` + status eksemplar) dan kembali (`pengembalian` + status
  eksemplar + `denda`) masing-masing dibungkus `DB::transaction()` di `App\Services\SirkulasiService`.

Rumus denda (`App\Services\DendaCalculator`):

```
hari_terlambat = max(0, tgl_kembali - jatuh_tempo - hari_toleransi)
denda          = min(hari_terlambat x tarif_per_hari, denda_maksimal)
```

Buku rusak berat dan hilang memakai nominal tetap `denda_rusak` / `denda_hilang` dari aturan sirkulasi.

## Struktur kode

```
app/Models                  BaseModel + 18 model (kolom dibuat_pada / diubah_pada)
app/Services                SirkulasiService, DendaCalculator
app/Http/Middleware         EnsureUserRole  (alias: peran:ADMIN,KEPALA)
app/Http/Controllers        satu controller per fitur; MasterController untuk master sederhana
database/migrations         19 migrasi, urut sesuai FK
database/seeders            Peran, User, TahunAjaran, Kelas, JenisKoleksi, AturanSirkulasi,
                            Kategori, Penerbit, BukuCsv (impor CSV), DemoData
database/seeders/data       buku_pelajaran_sma.csv
resources/views             layouts, components, satu folder per fitur
public/css/app.css          seluruh gaya (tanpa build step)
tests                       DendaCalculatorTest, SirkulasiTest, AksesPeranTest
```

## Hak akses

- **ADMIN**: seluruh CRUD, transaksi, laporan, audit log. Admin tidak bisa menghapus, menonaktifkan, atau
  menurunkan peran akunnya sendiri.
- **KEPALA**: dashboard, katalog, laporan (lihat, cetak, unduh CSV).
- **SISWA**: katalog dan riwayat pinjaman sendiri.
- Akun dengan `aktif = 0` tidak bisa masuk dan langsung dikeluarkan jika sedang login.

## Pengujian

```bash
php artisan test
```

## Catatan

- Logo di `public/images/logo.svg` adalah placeholder. Ganti dengan logo sekolah (pertahankan nama berkas
  atau ubah rujukannya di `resources/views`).
- Sampul buku dari CSV berupa tautan gambar eksternal; yang gagal dimuat otomatis diganti huruf awal judul.
- Huruf (Poppins, Raleway) dimuat dari Google Fonts; tanpa internet tampilan memakai huruf sistem.
