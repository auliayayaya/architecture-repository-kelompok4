# Prosedur restore bertimer

Restore backup ke database uji harus selesai dalam 15 menit, dan hasilnya sama dengan database sumber. Tujuannya membuktikan bahwa backup bisa dipulihkan ke salinan, bukan ke database asli. Zahro (Network) memimpin, Friska (Database) memeriksa hasil.

Syarat awal:
1. Railway CLI terpasang dan sudah login, klien mysql ada di komputer.
2. Berkas backup_railway_TANGGAL.zip dari Drive tim dan kata sandi zip-nya.
3. Kata sandi akun admin MySQL dari Variables service MySQL. Kata sandi tidak ditulis di dokumen ini.

Total 15 menit. Kolom Realisasi diisi saat latihan dengan stopwatch.

| Menit | Langkah | Tindakan | Realisasi |
| --- | --- | --- | --- |
| 0 sampai 2 | Buka terowongan | `railway connect MySQL --tunnel-only`, 59128 | 32 detik |
| 2 sampai 4 | Siapkan backup | Unduh zip dari Drive tim, buka dengan kata sandi zip | 58 detik |
| 4 sampai 5 | Buat database uji | `CREATE DATABASE uji_restore;` | 54 detik |
| 5 sampai 9 | Restore | `time mysql -h 127.0.0.1 -P PORT -u root -p uji_restore < backup_railway_TANGGAL.sql` | 48 detik |
| 9 sampai 12 | Verifikasi | `SHOW TABLES FROM uji_restore;` lalu hitung baris tabel anggota di railway dan di uji_restore | 35 detik |
| 12 sampai 15 | Bersihkan | `DROP DATABASE uji_restore;`, hapus berkas .sql hasil ekstrak, tutup terowongan dengan Ctrl + C | 60 detik |

Restore dinyatakan berhasil ketika jumlah tabel dan jumlah baris tabel anggota sama dengan database sumber, dan waktu total di bawah 15 menit. Per 14 Desember 2026 nilainya 23 tabel dan 37 baris, tetapi yang dipakai tetap hasil perbandingan dengan sumber pada hari uji. Total latihan: 4 menit 47 detik, di tanggal 15 Desember 2026.
