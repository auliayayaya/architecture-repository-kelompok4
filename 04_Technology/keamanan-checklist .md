# Checklist Keamanan Pustaka Nusa

Semua pengujian ini dilakukan pada staging di Railway. Untuk penjelasan statusnya sebagi berikut:
1. Lulus: sudah diuji dan buktinya tersimpan.
2. Lulus setelah perbaikan: awalnya gagal, diperbaiki, lalu diuji ulang dan lulus.
3. Tidak berlaku: kontrol itu bagian platform Railway, bukan yang dikelola tim.

| Status | Jumlah |
|---|---|
| Lulus | 31 |
| Lulus setelah perbaikan | 2 (SEC-13, SEC-37) |
| Tidak berlaku (platform) | 7 (SEC-01, 02, 03, 06, 09, 11, 12) |

## Akses dan akun

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-01 | Login `root` lewat SSH dimatikan | Tidak ada SSH ke container yang dikelola tim | Network | Tidak berlaku |
| SEC-02 | Login SSH hanya dengan kunci | Sama dengan SEC-01 | Network | Tidak berlaku |
| SEC-03 | Percobaan login SSH berulang dibatasi | Sama dengan SEC-01 | Network | Tidak berlaku |
| SEC-04 | Akun Railway dan GitHub tim memakai kata sandi kuat dan autentikasi dua langkah | Periksa pengaturan akun, tanpa menampilkan rahasia | Network | Lulus |
| SEC-05 | Kunci, kata sandi, dan berkas `.env` tidak masuk repository | Telusuri repo dan `.gitignore`; nilai rahasia hanya di tab Variables | Network + Programmer | Lulus. Berkas .env tidak ada di repository. Kata sandi demo kini dibaca dari variabel PASSWORD_DEMO di Railway (PR #30). Kata sandi lama masih ada di riwayat commit, jadi tidak boleh dipakai lagi |

## Jaringan dan HTTPS

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-06 | Firewall server aktif | Firewall dikelola platform | Network | Tidak berlaku |
| SEC-07 | Database tidak dapat diakses dari internet | Layanan MySQL tidak punya TCP Proxy atau alamat publik | Network | Lulus |
| SEC-08 | Seluruh akses lewat HTTPS; HTTP dialihkan ke HTTPS | Akses `http://` beralih ke `https://`; gembok tampil di browser | Network | Lulus |
| SEC-09 | Sertifikat dan perpanjangannya | Dikelola Railway | Network | Tidak berlaku |
| SEC-10 | phpMyAdmin tidak dapat diakses dari internet | `/phpmyadmin` tidak ditemukan | Network | Lulus |

## Sistem dan web server

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-11 | Pembaruan keamanan sistem operasi | Image dibangun ulang tiap deploy | Network | Tidak berlaku |
| SEC-12 | Layanan yang tidak dipakai tidak berjalan | Container hanya menjalankan Apache dan PHP | Network | Tidak berlaku |
| SEC-13 | Header web tidak menampilkan versi rinci; daftar isi folder dimatikan | Periksa header respons dan `/storage/` | Network | Lulus setelah perbaikan |
| SEC-14 | Folder yang dilayani web adalah `public` | `/.env` dan `/.git/config` ditolak | Network + Programmer | Lulus |
| SEC-15 | PHP: `display_errors` dan `expose_php` mati | Picu galat; halaman tidak menampilkan detail kode | Network | Lulus |
| SEC-16 | Versi PHP didukung dan memenuhi syarat Laravel 12 | `Dockerfile` memakai PHP 8.3 | Network + Programmer | Lulus |

## Aplikasi Laravel

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-17 | `APP_ENV=production` dan `APP_DEBUG=false` | Periksa Variables; picu galat | Programmer + Network | Lulus |
| SEC-18 | `APP_KEY` terisi; tidak ada berkas `.env` di image | Periksa Variables dan isi container | Network | Lulus |
| SEC-19 | Cookie sesi hanya lewat HTTPS | Periksa Variables dan atribut `Secure` cookie | Programmer | Lulus |
| SEC-20 | Kata sandi pengguna disimpan sebagai hash | Periksa kolom kata sandi di tabel pengguna | Programmer + Database | Lulus |
| SEC-21 | Percobaan login berulang dibatasi | Login salah berulang; setelah 5 kali, akses diblokir 300 detik | Programmer | Lulus |
| SEC-22 | Hak akses sesuai peran | Uji tiap peran terhadap alamat yang tidak boleh diakses | Programmer + QA | Lulus. Peran lain dan akun siswa sama-sama diuji; siswa membuka /audit-log dan mendapat 403 |
| SEC-23 | Formulir memakai perlindungan CSRF bawaan Laravel | Periksa token CSRF pada formulir | Programmer | Lulus |
| SEC-36 | Aplikasi mengenali HTTPS di balik proxy, sehingga tautan dan pengalihan memakai `https://` | Setelah login, tautan tidak berubah ke `http://`; Console browser bersih | Programmer + Network | Lulus |
| SEC-37 | Foto kartu anggota tidak dapat dibuka tanpa login | Buka `/anggota/{id}/foto` di jendela tanpa sesi; diarahkan ke login | Programmer + Network | Lulus setelah perbaikan |
| SEC-38 | Kata sandi bawaan seeder diganti sebelum demo | Akun bawaan tidak bisa login dengan kata sandi lama | Programmer + Network | Lulus |

## Database dan isolasi data

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-24 | Aplikasi tidak memakai akun `root` database | `DB_USERNAME` adalah `pustaka_app` dengan hak terbatas (`SHOW GRANTS`) | Database + Network | Lulus |
| SEC-25 | Tidak ada akses database dari jaringan luar | Lihat SEC-07 | Network | Lulus |
| SEC-26 | Tiap sekolah memakai layanan dan database sendiri; akun aplikasi hanya punya hak pada database sekolah itu | Periksa variabel database dan `SHOW GRANTS`; uji lintas sekolah dikerjakan sebelum sekolah kedua didaftarkan | QA + Programmer | Lulus |
| SEC-27 | Perubahan transaksi tercatat di audit log | Bandingkan log dengan transaksi uji | QA + Database | Lulus |
| SEC-39 | Berkas unggahan bertahan setelah deploy ulang | Unggah foto, deploy ulang, foto masih ada (volume di `/var/www/html/storage/app`) | Network | Lulus |

## Backup dan pemulihan

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-28 | Backup berkala database sekolah (`mysqldump`) | Berkas backup baru muncul sesuai jadwal | Network + Database | Lulus. Backup dibuat manual lewat Railway CLI dengan jadwal 7 harian dan 4 mingguan |
| SEC-29 | Salinan backup disimpan di luar Railway | Berkas ada di penyimpanan tujuan (Drive tim) | Network | Lulus |
| SEC-30 | Berkas backup tidak berada di folder yang bisa diakses web, dengan izin terbatas | Periksa lokasi dan izin | Network | Lulus |
| SEC-31 | Restore terbukti berhasil ke database baru | Pulihkan ke database uji, jumlah baris tabel sama | Network + Database | Lulus |
| SEC-32 | Masa simpan backup ditetapkan | Usulan Network: 7 backup harian dan 4 mingguan | Network | Lulus. Ditetapkan 7 backup harian dan 4 mingguan |
| SEC-33 | Berkas backup dienkripsi sebelum dikirim ke penyimpanan luar | Usulan Network: `zip -e` sebelum diunggah, diuji dengan `unzip -t` | Network | Lulus. Berkas dienkripsi dengan zip berkata sandi dan diuji dengan unzip -t sebelum diunggah |

## Pencatatan dan pemantauan

| ID | Kontrol | Cara uji | PIC | Status |
|---|---|---|---|---|
| SEC-34 | Log aplikasi dapat dibaca dan tidak memenuhi penyimpanan | Log tampil di tab Logs; penyimpanan log paket trial 7 hari | Network | Lulus |
| SEC-35 | Layanan dapat dicek ketersediaannya | Healthcheck `/up` aktif; pemantau luar (misalnya UptimeRobot) menunggu keputusan tim | Network | Lulus. Healthcheck /up aktif dan dipantau UptimeRobot setiap 5 menit |
| SEC-40 | Pemakaian dan kredit Railway dipantau agar layanan tidak berhenti saat demo | Periksa tab Usage; catat sisa kredit sebelum uji dan demo | Network | Lulus |

## Data pribadi siswa (UU PDP)

Bagian ini bukan kesimpulan hukum. Ini daftar hal yang perlu dikaji tim sebelum layanan dipakai sekolah sungguhan (NFR-15).

- Data siswa apa yang disimpan (nama, kelas, nomor induk, foto kartu)? Kumpulkan hanya yang diperlukan. Bersama Database dan Analyst.
- Siapa pengendali data (sekolah atau Pustaka Nusa), dan bagaimana pembagiannya diatur dalam perjanjian layanan? Bersama CEO.
- Kebijakan penghapusan data anggota yang sudah punya riwayat transaksi. Bersama Analyst.
- Lokasi data: layanan memakai region US East; ketersediaan region di Indonesia perlu dikaji sebelum data siswa sungguhan dimasukkan.
- Siapa yang dapat mengakses data sekolah dari sisi Pustaka Nusa dan dicatat di mana. Prinsip saat ini: admin sistem tidak mengakses data sekolah secara rutin.
