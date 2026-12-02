# **Topologi Final** 

Dokumen ini menetapkan rancangan teknologi target Pustaka Nusa: satu platform di cloud yang dipakai banyak perpustakaan sekolah lewat browser. Server akan dikelola tim Pustaka Nusa dan sekolah tidak perlu membeli atau merawat server. Dokumen ini adalah versi final dari topologi-tobe.md (v0.2, 23 November 2026), diperbarui dengan hasil konfirmasi tim dan pengujian server staging. 

# **Diagram topologi** 



<!-- Start of picture text -->
Sekolah A Sekolah B Sekolah C dan seterusnya<br>Pustakawan dan Kepala Siswa Pustakawan dan Kepala Siswa Pustakawan dan Kepala<br>(browser) (browser) (browser) (browser) (browser)<br>Internet Tim Pustaka Nusa<br>HTTPS 443 admin sistem<br>SSH terbatas<br>Cloud Pustaka Nusa - 1 VPS Ubuntu-Server LTS<br>Firewall UFW<br>Apache + HTTPS<br>Laravel 12<br>login, peran, terhubung ke<br>database sekolah<br>Database Sekolah A Database Sekolah B Database Sekolah C ..<br>dump harian dump harian dump harian<br>Backup harian per<br>database<br>penyimpanan terpisah<br><!-- End of picture text -->

Rancangan ini adalah topologi produksi. Untuk keperluan tugas, staging dijalankan pada VM Ubuntu di laptop tim. 

# **Komponen dan fungsinya** 

|**Komponen**|**Fungsi**|**Status**|
|---|---|---|
|Browser di|Satu-satunya yang dibutuhkan|Tetap|
|perangkat sekolah|sekolah||
|Firewall UFW|Hanya port 80 dan 443 terbuka untuk|Terpasang dan teruji di staging|
||publik; SSH dibatasi untuk admin|(SEC-03, SEC-06)|
|Apache + HTTPS|Melayani halaman web dan|Apache; HTTPS teruji di staging|



||mengenkripsi lalu lintas|dengan sertifikat self-signed<br>(SEC-08)|
|---|---|---|
|Laravel|Login, peran, logika aplikasi,<br>terhubung ke database sekolah|Laravel 12, PHP 8.2 atau lebih<br>baru|
|MySQL|Basis datanya satu database terpisah<br>untuk tiap sekolah|MySQL (|
|Backup harian|Salinan tiap database di penyimpanan<br>terpisah; uji restore di P15|Usulan Network (F10)|
|Tim Pustaka Nusa|Pemeliharaan server lewat SSH|Akses kunci SSH, login root|
|(admin)|terbatas|dimatikan (SEC-01, SEC-02)|



# **Akses menurut peran** 

|**Peran**|**Perangkat**|**Akses**|
|---|---|---|
|Siswa/anggota|Ponsel atau<br>komputer sekolah|Cari katalog, lihat status buku|
|Pustakawan (admin|PC/laptop|Kelola anggota, buku, peminjaman,|
|perpustakaan)|perpustakaan|pengembalian, denda|
|Kepala perpustakaan|PC/laptop|Laporan dan pengelolaan akun|
|Admin sistem (tim|Laptop tim|Pemeliharaan server, tapi tidak mengakses data|
|kami)||sekolah secara rutin|



# **Pemisahan data antar sekolah** 

Sudah dikonfirmasi bahwa satu database terpisah untuk tiap sekolah pada server yang sama. Friska Marchella (Database) mengonfirmasi pada 1 Desember 2026 bahwa desain data memang begitu. Sekarang masih menunggu keputusan Programmer (dicatat di ADR) cara aplikasi menghubungkan pengguna ke database sekolahnya. Hasil pemeriksaan repository pustaka-nusa (branch main, commit 56b0998, 24 November 2026) menunjukkan aplikasi saat ini memakai satu database sesuai berkas 

.env, belum ada kode yang berpindah database per sekolah. Dua pilihan: 

|**Aspek**|**Pilihan A ( satu salinan aplikasi per**<br>**sekolah)**|**Pilihan B (satu aplikasi**<br>**berpindah database)**|
|---|---|---|
|Cara kerja|Kode yang sama dipasang berulang, tiap|Satu aplikasi memilih database|
||sekolah dengan .env dan database sendiri|sesuai sekolah yang login|
|Kesesuaian|Sesuai dan tidak perlu kode baru|Perlu kode baru|
|dengan kode|||
|sekarang|||



|Isolasi data|Paling kuat (proses dan konfigurasi terpisah)|Bergantung pada logika<br>aplikasi (SEC-26 wajib diuji)|
|---|---|---|
|Alamat akses|Satu alamat atau subdomain per sekolah|Satu alamat bersama|
|Beban server|Naik per sekolah (satu salinan aplikasi tiap<br>sekolah)|Lebih ringan|
|Penambahan|Salin aplikasi, buat database, atur alamat|Buat database dan daftarkan|
|sekolah baru||sekolah|
|Dampak pada|Diagram: blok aplikasi per sekolah,|Tidak ada perubahan|
|dokumen ini|IP plan: subdomain per sekolah||



Pilihan A cocok dengan kode yang ada dan dapat dikerjakan sebelum demo. Pilihan B lebih hemat sumber daya tetapi membutuhkan pengembangan. Usulan dari saya: A untuk MVP. Keputusan 

akhirnya bergantung pada Programmer dan tim. 

Dampak umum pada infrastruktur, berlaku untuk kedua pilihan: 

# **Keterkaitan dengan backlog dan KPI** 

|**Elemen topologi**|**Terkait**|
|---|---|
|Database terpisah per sekolah|F01 (Must), KPI K3, DoD 3.1 no. 6|
|Login dan peran|F01, DoD 3.1 no. 5|
|Akses dari laptop dan ponsel|DoD 3.1 no. 4|
|Backup dan restore|F10, uji restore P15|
|Keycloak/SSO tidak dipakai|F17 (Won't); dikonfirmasi tim|



# **Perubahan dari rancangan lama dan dari kondisi as-is** 

1. Server tidak lagi di sekolah, perangkat TH-01, TH-05 (switch), TH-08 (UPS), dan TH-09 (media backup lokal) tidak diperlukan di sisi sekolah. 

2. Dari buku kertas (as-is) menjadi basis data terpusat di cloud. 

3. Dibanding v0.2: pemisahan database per sekolah sudah dikonfirmasi, versi Laravel dan database sudah diketahui, cara aplikasi memilih database dinyatakan sebagai keputusan terbuka (bagian 5) karena kode belum menyediakannya. 

# **Lingkungan: staging tugas dan produksi** 

|**Lingkungan**|**Tempat**|**Status**|
|---|---|---|
|Staging (tugas)|VM Ubuntu 24.04 LTS di laptop tim,|Server dasar sudah jadi dan teruji (lihat|
||alamat lokal 192.168.252.2|keamanan-checklist.md, bagian 2a)|
|Produksi|1 VPS Biznet Gio NEO Lite MS 4.2|Belum dibuat; biaya di tco-12-bulan.md|



(rencana) 

Kedua lingkungan memakai sistem operasi dan komponen yang sama (Ubuntu LTS, Apache, PHP, MySQL, UFW). Perbedaan yang diketahui: VM staging berarsitektur ARM, sedangkan VPS produksi berarsitektur x86; versi staging adalah PHP 8.3.6, Apache 2.4.58, dan MySQL 8.0.46, sedangkan komputer Programmer memakai PHP 8.2.12 dan MySQL 8.4.3. 

