# Checklist Keamanan 

Checklist ini berisi kontrol keamanan minimum Pustaka Nusa berdasarkan NFR-07, NFR-09, NFR-10, NFR-12, dan NFR-15 (nfr.md). Setiap kontrol diuji sesuai petunjuk. Kolom PIC menunjukkan penanggung jawab utama. Pengujian terkait kode dan database dilakukan bersama Programmer (Hasyadilla) dan Database (Friska). Status terdiri dari Belum, Selesai, Sebagian, dan Tidak berlaku, sesuai hasil pengujian dan ketersediaan kontrol.

Perubahan v0.4: Hasil 11 pengujian pada VM Ubuntu di v0.3 (1 Desember 2026) tidak lagi dihitung karena aplikasi telah berpindah ke Railway. Kontrol khusus server seperti UFW, SSH, Apache, dan pembaruan sistem ditandai Tidak berlaku, sedangkan kontrol yang masih relevan dikembalikan ke Belum hingga diuji ulang. Selain itu, ditambahkan lima butir baru (SEC-36–SEC-40) berdasarkan hasil pemeriksaan repository.

## Akses dan akun

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-01 | Login `root` lewat SSH dimatikan | Tidak ada SSH ke container yang dikelola tim | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-02 | Login SSH hanya dengan kunci | Sama dengan SEC-01 | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-03 | Percobaan login SSH berulang dibatasi | Sama dengan SEC-01 | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-04 | Akun Railway dan GitHub anggota tim memakai kata sandi kuat dan autentikasi dua langkah bila tersedia | Periksa pengaturan akun; simpan tangkapan layar tanpa menampilkan rahasia | NFR-10 | Network | Belum |
| SEC-05 | Kunci, kata sandi, dan berkas `.env` tidak masuk repository | Telusuri repo dengan pencarian kata `password`, `APP_KEY`; periksa `.gitignore` memuat `.env`. Nilai rahasia hanya di tab Variables Railway | NFR-10 | Network + Programmer | Belum |

## Jaringan dan HTTPS

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-06 | Firewall UFW aktif | Firewall server tidak dikelola tim; jaringan dilindungi platform | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-07 | Database tidak dapat diakses dari internet | Di Settings, Networking layanan MySQL tidak ada TCP Proxy aktif (atau hanya dibuka sementara saat backup). Dari komputer lain, koneksi ke alamat database ditolak | NFR-10 | Network | Belum |
| SEC-08 | Seluruh akses lewat HTTPS; HTTP dialihkan ke HTTPS | `curl -I http://[alamat]` menunjukkan pengalihan ke `https://`; buka aplikasi dan periksa gembok di browser | NFR-10 | Network | Belum |
| SEC-09 | Sertifikat dan perpanjangannya | Dikelola Railway; tidak ada `certbot` yang diatur tim | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-10 | phpMyAdmin tidak dapat diakses dari internet | Buka `https://[alamat]/phpmyadmin`: harus tidak ditemukan | NFR-10 | Network | Belum |

## Sistem dan web server

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-11 | Pembaruan keamanan sistem operasi | Image dibangun ulang saat deploy; tidak ada `unattended-upgrades` yang diatur tim | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-12 | Layanan yang tidak dipakai tidak berjalan | Container hanya menjalankan web server dan PHP-FPM dari `Dockerfile` | NFR-10 | Network | Tidak berlaku (platform) |
| SEC-13 | Header web tidak menampilkan versi rinci; daftar isi folder dimatikan | `curl -I https://[alamat]` tidak menampilkan nomor versi Nginx atau PHP; buka `https://[alamat]/uploads/` dan pastikan tidak menampilkan daftar berkas | NFR-10 | Network | Belum |
| SEC-14 | Folder yang dilayani web adalah `public` milik Laravel | `Dockerfile` menetapkan `WEB_DOCUMENT_ROOT=/app/public`. Buka `https://[alamat]/.env` dan `https://[alamat]/.git/config`: harus ditolak atau tidak ditemukan | NFR-10 | Network + Programmer | Belum |
| SEC-15 | PHP: `display_errors = Off` dan `expose_php = Off` | Picu galat dan pastikan halaman tidak menampilkan detail kode; periksa konfigurasi PHP di container | NFR-10 | Network | Belum |
| SEC-16 | Versi PHP masih didukung dan memenuhi syarat Laravel 12 (8.2 atau lebih baru) | `Dockerfile` memakai PHP 8.3; konfirmasi dengan `php -v` di shell layanan | NFR-10 | Network + Programmer | Belum |

## Aplikasi Laravel (bersama Programmer)

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-17 | `APP_ENV=production` dan `APP_DEBUG=false` di Railway | Periksa tab Variables; picu galat dan pastikan halaman tidak menampilkan detail kode | NFR-10 | Programmer + Network | Belum |
| SEC-18 | `APP_KEY` terisi dan unik untuk Railway; tidak ada berkas `.env` di image | Periksa tab Variables; di shell layanan `ls -la /app/.env` tidak menemukan berkas | NFR-10 | Network | Belum |
| SEC-19 | Cookie sesi hanya lewat HTTPS (`SESSION_SECURE_COOKIE=true`) | Periksa tab Variables dan atribut `Secure` pada cookie di browser | NFR-10 | Programmer | Belum |
| SEC-20 | Kata sandi pengguna disimpan dalam bentuk hash | Periksa kolom kata sandi di tabel pengguna berisi hash | NFR-09 | Programmer + Database | Belum |
| SEC-21 | Percobaan login berulang dibatasi (rate limiting) | Coba login salah berkali-kali; akses harus diperlambat atau diblokir sementara | NFR-09 | Programmer | **Perlu dikonfirmasi** |
| SEC-22 | Hak akses sesuai peran: anggota, pustakawan, kepala perpustakaan | Uji tiap peran terhadap menu dan alamat yang tidak boleh diakses (selaras TC-03) | NFR-09 | Programmer + QA | Belum |
| SEC-23 | Permintaan formulir memakai perlindungan CSRF bawaan Laravel | Periksa token CSRF pada formulir | NFR-09 | Programmer | **Perlu dikonfirmasi** |
| SEC-36 | Aplikasi mengenali HTTPS di balik proxy Railway (`trustProxies`), sehingga tautan dan pengalihan memakai `https://` | Setelah login, tautan dan pengalihan tidak berubah ke `http://`; tidak ada peringatan mixed content di browser | NFR-10 | Programmer + Network | Belum |
| SEC-37 | Foto kartu anggota dan berkas pribadi lain tidak dapat dibuka tanpa login | Salin URL berkas di `uploads/anggota-cards/`, buka di jendela tanpa sesi: harus ditolak. Saat ini berkas dilayani langsung dari `public/uploads`, jadi kemungkinan **gagal** | NFR-09, NFR-15 | Programmer + Network | Belum |
| SEC-38 | Kata sandi bawaan seeder diganti sebelum demo | Tiga akun bawaan tidak bisa login dengan kata sandi lama yang tertulis di `DatabaseSeeder.php` | NFR-09 | Programmer + Network | Belum |

## Database dan isolasi data antar sekolah

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-24 | Aplikasi tidak memakai akun `root` database; hak akses dibatasi sesuai kebutuhan | Periksa `DB_USERNAME` di tab Variables dan hak akunnya (`SHOW GRANTS`). Langkah pembuatan akun terbatas ada di `variabel-railway.md`, bagian 6 | NFR-07 | Database + Network | Belum |
| SEC-25 | Tidak ada akses database dari jaringan luar | Lihat SEC-07 | NFR-07 | Network | Belum |
| SEC-26 | Data satu sekolah tidak dapat dilihat atau diubah dari sekolah lain | Uji akses lintas sekolah dengan dua perpustakaan simulasi (target KPI K3: 0 kebocoran). **MVP satu sekolah: ditunda**, dicatat sebagai batasan | NFR-07 | QA + Programmer | Ditunda |
| SEC-27 | Perubahan transaksi tercatat di audit log | Bandingkan log dengan transaksi uji (KPI K2: 100%) | NFR-06 | QA + Database | Belum |
| SEC-39 | Berkas unggahan bertahan setelah deploy ulang | Unggah satu foto, deploy ulang, pastikan foto masih ada (volume terpasang di `/app/public/uploads`) | NFR-12 | Network | Belum |


## Backup dan pemulihan

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-28 | Backup berkala setiap database sekolah (`mysqldump`) | Periksa berkas backup baru muncul sesuai jadwal. Cara menjalankan dan menjadwalkan dipilih di P15 (koneksi sementara dari komputer tim, CLI Railway, atau fitur backup volume Railway) | NFR-12 | Network + Database | Belum |
| SEC-29 | Salinan backup disimpan di penyimpanan terpisah dari Railway | Periksa berkas ada di penyimpanan tujuan | NFR-12 | Network | Belum |
| SEC-30 | Berkas backup tidak berada di folder yang bisa diakses web, dan izinnya terbatas | Periksa lokasi dan izin berkas | NFR-12 | Network | Belum |
| SEC-31 | Restore terbukti berhasil ke database baru (simulasi pemulihan P15) | Pulihkan salinan ke database uji, periksa jumlah baris tabel sama | NFR-12 | Network + Database | Belum |
| SEC-32 | Masa simpan backup ditetapkan | `[belum ditentukan; usulan dibahas bersama Database dan masuk TCO]` | NFR-12 | Network | **Perlu keputusan** |
| SEC-33 | Berkas backup dienkripsi sebelum dikirim ke penyimpanan luar | `[usulan, perlu keputusan tim karena menambah pekerjaan pengelolaan kunci]` | NFR-12 | Network | **Perlu keputusan** |

## Pencatatan dan pemantauan

| ID | Kontrol | Cara uji | NFR | PIC | Status |
|---|---|---|---|---|---|
| SEC-34 | Log aplikasi dapat dibaca dan tidak memenuhi penyimpanan | Log tampil di tab Logs Railway (`LOG_CHANNEL=stderr`); lama penyimpanan log menurut paket belum dicek | NFR-13 | Network | Belum |
| SEC-35 | Pemantauan sederhana: layanan dapat dicek ketersediaannya | Healthcheck `/up` di pengaturan layanan; alat pemantau luar belum dipilih | NFR-13 | Network | **Perlu keputusan** |
| SEC-40 | Pemakaian dan kredit Railway dipantau supaya layanan tidak berhenti saat demo | Periksa tab Usage secara berkala; catat sisa kredit sebelum uji dan demo (`tco-12-bulan.md`, bagian 4) | NFR-13 | Network | Belum |

## Data pribadi siswa (UU PDP)

Bagian ini **bukan kesimpulan hukum**. Ini daftar hal yang perlu dikaji lebih lanjut oleh tim sebelum layanan dipakai sekolah sungguhan (NFR-15).

- [ ] Data apa saja tentang siswa yang disimpan (misalnya nama, kelas, nomor induk, foto kartu)? Kumpulkan hanya yang diperlukan. *Bersama Database dan Analyst.*
- [ ] Siapa pengendali data (sekolah atau Pustaka Nusa), dan bagaimana pembagiannya diatur dalam perjanjian layanan dengan sekolah? *Bersama CEO.*
- [ ] Kebijakan penghapusan data anggota yang sudah memiliki riwayat transaksi (masih terbuka di Bagian A/Analyst).
- [ ] Lokasi data: region Railway yang dipakai dan ketersediaan region di Indonesia belum dicek. Dampaknya perlu dikaji sebelum data siswa sungguhan dimasukkan.
- [ ] Siapa yang dapat mengakses data sekolah dari sisi Pustaka Nusa, dan dicatat di mana. Prinsip saat ini: admin sistem tidak mengakses data sekolah secara rutin.

## Urutan pengerjaan

1. SEC-04, SEC-05 — akun tim dan rahasia (sebelum deploy)
2. SEC-17, 18, 19, 36 — variabel dan HTTPS di balik proxy (`variabel-railway.md`)
3. SEC-07, 25 — pastikan database tidak terbuka
4. SEC-08, 13, 14, 15, 16, 10 — uji dari luar setelah alamat tersedia
5. SEC-37, 38, 39 — berkas unggahan dan kata sandi bawaan
6. SEC-24 — akun database terbatas
7. SEC-28 sampai 31 — backup; SEC-31 diuji di P15
