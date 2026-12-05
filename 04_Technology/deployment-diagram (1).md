# **Deployment Diagram (Final)** 

Diagram ini menunjukkan penempatan komponen pada perangkat dan jalur komunikasinya untuk model SaaS di mana tidak ada server di sekolah, jadi sekolah hanya memakai browser. Seluruh komponen aplikasi berjalan pada satu VPS di cloud, dan salinan backup disimpan di penyimpanan terpisah. Alamat, port, dan kontrol keamanan mengikuti ip-plan.md dan keamanan-checklist.md. 

# **Diagram** 



<!-- Start of picture text -->
Sekolah mitra (setiap sekolah)<br>PC Pustakawan PC/Laptop Kepala Perangkat siswa<br>Perpustakaan<br>(browser) (browser, Wi-Fi sekolah)<br>(browser)<br>Router / Wi-Fi sekolah<br>IP dinamis, tanpa port<br>dibuka<br>HTTPS 443<br>Admin Pustaka Nusa<br>(Network, Programmer) Internet<br>HTTPS 443 SSH 22, kunci resolusi nama<br>Servecloud Pustaka Nusa - 1 VPS Ubuntu-Server LTS, 2 vCPU, 4 GB, 60 GB<br>Firewall UFW DNS<br>80 dan 443 terbuka rekam A domain ke IP<br>22 dibatasi, lainnya ditolak publik VPS<br>Web server Apache<br>HTTPS Let's Encrypt<br>Aplikasi Laravel 12 - PHP Skrip backup harian<br>login, peran, terhubung ke mysqldump per database +<br>database sekolah cron<br>dump harian<br>unggah salinan, HTTPS<br>MySQL 127.0.0.1:3306 Penyimpanan backup<br>satu database per sekolah terpisah<br>tidak terbuka ke luar object storage<br><!-- End of picture text -->

# **<u>Keterangan komponen</u>** 

|**Komponen**|**Fungsi**|**Port /**<br>**alamat**|**Status keputusan**|
|---|---|---|---|
|Browser<br>(PC<br>pustakawan,<br>kepala<br>perpustakaa<br>n, perangkat<br>siswa)|Satu-satunya yang dibutuhkan<br>sekolah; tanpa instalasi|Keluar ke<br>443|Tetap|
|Router /<br>Wi-Fi<br>sekolah|Jalur internet milik sekolah|IP<br>dinamis|Tetap; filter web sekolah dapat<br>memblokir domain baru (lihat<br>ip-plan.md, bagian 7)|
|DNS|Menerjemahkan nama domain ke<br>IP publik VPS|Rekam<br>tipe A|Domain [belum ditentukan]|



|Firewall<br>UFW|Hanya 80 dan 443 terbuka; SSH<br>dibatasi; sisanya ditolak|80, 443,<br>22<br>(terbatas)|Usulan Network (SEC-06)|
|---|---|---|---|
|Apache +<br>HTTPS|Melayani halaman web,<br>mengalihkan HTTP ke HTTPS,<br>mengenkripsi lalu lintas|80, 443|Apache, mengikuti Phase D dan<br>lingkungan pengembangan tim<br>(SEC-08, SEC-09)|
|Laravel<br>(PHP)|Logika aplikasi, login, peran,<br>terhubung ke database sekolah|Internal|Laravel 12, PHP 8.2 atau lebih<br>baru (SEC-16). Cara memilih<br>database per sekolah menunggu<br>keputusan di ADR (topologi-<br>final.md, bagian 5); bila satu<br>salinan aplikasi per sekolah,<br>blok ini diduplikasi per sekolah|
|MySQL|Satu database terpisah untuk tiap<br>sekolah|127.0.0.1<br>:3306|MySQL, pemisahan database<br>per sekolah dikonfirmasi<br>Database (1 Desember 2026).<br>Staging 8.0.46, komputer<br>Programmer 8.4.3|
|Skrip<br>backup|Dump harian per database, unggah<br>ke penyimpanan terpisah, uji<br>restore di P15|Keluar<br>lewat 443|Usulan Network (F10; SEC-28<br>sampai SEC-31)|
|Penyimpana<br>n backup|Menyimpan salinan di luar server|Layanan<br>penyedia|Calon: Biznet NEO Object<br>Storage (lihat tco-12-bulan.md)|
|Admin<br>Pustaka<br>Nusa|Pemeliharaan lewat SSH dengan<br>kunci, akun non-root|22 dari<br>admin|Daftar admin [diisi] (SEC-01,<br>SEC-02)|



# **<u>Nilai yang masih menunggu</u>** 

|**Item**|**Nilai**|**Dilengkapi saat**|
|---|---|---|
|IP publik VPS|diisi setelah VPS dibuat|VPS dipesan|
|Nama domain|belum ditentukan|Keputusan tim|
|Alamat staging dan<br>produksi|subdomain, diisi setelah domain<br>ada|Domain tersedia|
|Versi akhir PHP dan<br>MySQL di produksi|belum ada|ADR tech stack; staging<br>memakai PHP 8.3.6 dan<br>MySQL 8.0.46|
|Staging dan produksi|Staging tugas: VM Ubuntu di<br>laptop (192.168.252.2). Produksi:<br>S1 (satu VPS) diusulkan, S2 bila<br>tim memutuskan|Keputusan tim, dicatat di ADR|



Jika tim memilih S2, diagram yang sama diduplikasi untuk staging dengan data dummy, dan biaya mengikuti skenario S2 di tco-12-bulan.md. 

