# **Checklist Keamanan** 

Checklist ini memuat kontrol keamanan minimum untuk server dan aplikasi Pustaka Nusa, diturunkan dari NFR-07, NFR-09, NFR-10, NFR-12, dan NFR-15 (nfr.md). Setiap butir diperiksa dengan cara yang tertulis, dan buktinya disimpan di 07_Evidence. Kolom PIC menunjukkan penanggung jawab utama. Butir yang menyentuh kode atau database dikerjakan bersama Programmer (Hasyadilla) dan Database (Friska). Kolom Status: Belum = belum dikerjakan, Selesai = sudah dikerjakan dan buktinya tersimpan. Butir yang belum diuji tetap Belum, Sebagian berarti sebagian cara uji sudah lulus dan sisanya masih menunggu. 

# **Akses server** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-0<br>1|Login root lewat SSH<br>dimatikan; admin<br>memakai akun biasa<br>dengan sudo|sudo sshd -T \| grep -i<br>permitrootlogin<br>menampilkan<br>permitrootlogin no|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-0<br>2|Login SSH hanya dengan<br>kunci; kata sandi<br>dimatikan|sudo sshd -T \| grep -i<br>passwordauthentication<br>menampilkan<br>passwordauthentication no|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-0<br>3|Percobaan login SSH<br>berulang dibatasi|sudo ufw status verbose<br>memuat aturan LIMIT untuk<br>22/tcp|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-0<br>4|Akun portal penyedia<br>hosting memakai kata<br>sandi kuat dan autentikasi<br>dua langkah bila tersedia|Periksa pengaturan akun;<br>simpan tangkapan layar<br>tanpa menampilkan rahasia|NFR-1<br>0|Networ<br>k|Belum|
|SEC-0<br>5|Kunci SSH, kata sandi,<br>dan berkas .env tidak<br>masuk repository|Telusuri repo dengan<br>pencarian kata password,<br>APP_KEY; periksa<br>.gitignore memuat .env|NFR-1<br>0|Networ<br>k +<br>Progra<br>mmer|Belum|



**Hasil uji pertama di server staging (1 Desember 2026)** 

Lingkungan: VM Ubuntu 24.04 LTS (arsitektur ARM) di laptop tim, alamat lokal 192.168.252.2, dibuat dengan setup-staging.sh. Server ini hanya untuk uji tugas; produksi tetap direncanakan di Biznet Gio. Bukti tangkapan layar ada di 07_Evidence (evidence.docx). 

|**ID**|**Hasil yang teramati**|**Bukti**|
|---|---|---|
|SEC-01|permitrootlogin no|SSH-Check|
|SEC-02|passwordauthentication no|SSH-Check|
|SEC-03|Aturan 22/tcp LIMIT IN pada UFW|Security-Audit|
|SEC-06|UFW aktif, default tolak masuk; hanya 22 (LIMIT), 80, 443|Security-Audit|
|SEC-07,<br>25|MySQL mendengarkan hanya 127.0.0.1 (3306 dan 33060). Dari<br>luar, koneksi ke 192.168.252.2:3306 habis waktu (tidak<br>terjangkau)|Security-Audit,<br>MySQL-Port-<br>Check|
|SEC-08|HTTP dialihkan ke HTTPS (301 Moved Permanently); HTTPS<br>menjawab 200 OK dengan sertifikat self-signed. Persiapan: situs<br>default-ssl aktif dan apache2ctl configtest menampilkan Syntax<br>OK Dua tangkapan layar (perlu disimpan di 07_Evidence)||
|SEC-11|unattended-upgrades aktif|Security-Audit|
|SEC-12|Yang mendengarkan hanya SSH, Apache (80, 443), MySQL<br>lokal, dan layanan sistem|Security-Audit|
|SEC-13<br>(sebagian<br>)|Header Server: Apache tanpa nomor versi. Daftar isi folder belum<br>diuji|Apache-Header,<br>Apache-External|
|SEC-15|display_errors Off, expose_php Off|Security-Audit|
|SEC-16|PHP 8.3.6, memenuhi syarat Laravel 12 (8.2 atau lebih baru)|Security-Audit|
|SEC-24<br>(sebagian<br>)|Akun pustaka_app (bukan root) hanya melihat sekolah_a dan<br>sekolah_b. Pemeriksaan .env aplikasi menunggu kode dari<br>Programmer|Database-Check|



HTTPS di staging memakai sertifikat self-signed, sehingga SEC-08 dinyatakan selesai untuk staging lokal, sedangkan SEC-09 (Let's Encrypt dan perpanjangan otomatis) tetap Belum sampai ada server publik dengan nama domain. Peringatan AH00558 (Apache belum memiliki ServerName) hanya peringatan dan tidak memengaruhi fungsi. Akun pustaka_app memiliki hak atas semua database sekolah_%; lihat catatan desain di bagian 6. 

# **Jaringan dan HTTPS** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-|Firewall UFW|sudo ufw status verbose|NFR-|Network|Selesai|
|06|aktif dengan||10||(1 Des|
||default tolak||||2026)|
||masuk; hanya 80,|||||



||443, dan 22<br>(terbatas)|||||
|---|---|---|---|---|---|
|SEC-<br>07|Port database<br>3306 tidak<br>terbuka ke luar;<br>hanya 127.0.0.1|Di server: sudo ss -ltnp \| grep 3306<br>menunjukkan 127.0.0.1:3306. Dari<br>komputer lain: nmap -Pn -p<br>22,80,443,3306 <IP-VPS><br>menunjukkan 3306 tidak terbuka|NFR-<br>10|Network|Selesai<br>(1 Des<br>2026)|
|SEC-<br>08|Seluruh akses<br>lewat HTTPS;<br>HTTP dialihkan<br>ke HTTPS|curl -I http://<domain> menunjukkan<br>pengalihan (301/302) ke https://|NFR-<br>10|Network|Selesai<br>(1 Des<br>2026,<br>staging)|
|SEC-<br>09|Sertifikat Let's<br>Encrypt<br>terpasang dan<br>perpanjangan<br>otomatis berjalan|sudo certbot renew --dry-run berhasil;<br>systemctl list-timers \| grep -i certbot<br>menunjukkan jadwal|NFR-<br>10|Network|Belum|
|SEC-<br>10|phpMyAdmin<br>tidak dipasang<br>atau tidak dapat<br>diakses dari<br>internet di server|Buka https://<domain>/phpmyadmin:<br>harus tidak ditemukan atau ditolak|NFR-<br>10|Network|Belum|



# **Sistem dan web server** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-11|Pembaruan keamanan<br>otomatis aktif (unattended-<br>upgrades)|systemctl status<br>unattended-upgrades<br>aktif|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-12|Layanan yang tidak dipakai<br>tidak berjalan|sudo ss -tulpn hanya<br>memuat layanan yang<br>dibutuhkan|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-13|Versi Apache<br>menyembunyikan informasi:|Periksa curl -I<br>https://<domain> tidak|NFR-1<br>0|Networ<br>k|Sebagia<br>n (1 Des|
||ServerTokens Prod,<br>ServerSignature Off; daftar<br>isi folder dimatikan|menampilkan nomor<br>versi rinci|||2026)|



|SEC-14|DocumentRoot menunjuk ke<br>folder public milik Laravel,<br>bukan folder proyek|Buka<br>https://<domain>/.env<br>dan<br>https://<domain>/.git/c<br>onfig: harus ditolak<br>atau tidak ditemukan|NFR-1<br>0|Networ<br>k +<br>Progra<br>mmer|Belum|
|---|---|---|---|---|---|
|SEC-15|PHP: display_errors = Off<br>dan expose_php = Off di<br>lingkungan server|php -i \| grep -E<br>"display_errors\|<br>expose_php"|NFR-1<br>0|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-16|Versi PHP masih didukung<br>dan memenuhi syarat Laravel<br>12 (PHP 8.2 atau lebih baru)|php -v|NFR-1<br>0|Networ<br>k +<br>Progra<br>mmer|Selesai<br>(1 Des<br>2026)|



# **Aplikasi Laravel** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-1|APP_ENV=production dan|Periksa .env di server;|NFR-1|Progra|Belum|
|7|APP_DEBUG=false di server|picu galat dan pastikan<br>halaman tidak<br>menampilkan detail<br>kode|0|mmer +<br>Networ<br>k||
|SEC-1<br>8|APP_KEY terisi dan unik<br>untuk server; .env tidak bisa<br>dibaca pengguna lain (mis.<br>izin 640)|ls -l .env|NFR-1<br>0|Networ<br>k|Belum|
|SEC-1<br>9|Cookie sesi hanya lewat<br>HTTPS<br>(SESSION_SECURE_COOK<br>IE=true)|Periksa .env dan atribut<br>cookie di browser|NFR-1<br>0|Progra<br>mmer|Belum|
|SEC-2<br>0|Kata sandi pengguna disimpan<br>dalam bentuk hash (bukan<br>teks biasa)|Periksa kolom kata<br>sandi di tabel pengguna<br>berisi hash|NFR-0<br>9|Progra<br>mmer +<br>Databa<br>se|Belum|
|SEC-2<br>1|Percobaan login berulang<br>dibatasi (rate limiting)|Coba login salah<br>berkali-kali; akses harus|NFR-0<br>9|Progra<br>mmer|Perlu<br>dikonfi|



|||diperlambat atau<br>diblokir sementara|||rmasi|
|---|---|---|---|---|---|
|SEC-2|Hak akses sesuai peran:|Uji tiap peran terhadap|NFR-0|Progra|Belum|
|2|anggota, pustakawan, kepala|menu dan alamat yang|9|mmer +||
||perpustakaan|tidak boleh diakses||QA||
|SEC-2|Permintaan formulir memakai|Periksa token CSRF|NFR-0|Progra|Perlu|
|3|perlindungan CSRF bawaan|pada formulir|9|mmer|dikonfi|
||Laravel||||rmasi|



# **Database dan isolasi data antar sekolah** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-24|Aplikasi tidak memakai akun<br>root database; hak akses<br>dibatasi sesuai kebutuhan|Periksa nama akun di<br>.env dan hak aksesnya|NFR-07|Databas<br>e +<br>Networ<br>k|Sebagia<br>n (1<br>Des<br>2026)|
|SEC-25|Tidak ada akses database dari<br>jaringan luar|Lihat SEC-07|NFR-07|Networ<br>k|Selesai<br>(1 Des<br>2026)|
|SEC-26|Data satu sekolah tidak dapat<br>dilihat atau diubah dari<br>sekolah lain|Uji akses lintas sekolah<br>dengan dua<br>perpustakaan simulasi<br>(target KPI K3: 0<br>kebocoran)|NFR-07|QA +<br>Progra<br>mmer|Belum|
|SEC-27|Perubahan transaksi tercatat<br>di audit log|Bandingkan log dengan<br>transaksi uji (KPI K2:<br>100%)|NFR-06|QA +<br>Databas<br>e|Belum|



Bila satu akun database aplikasi memiliki hak atas semua database sekolah, isolasi data bergantung 

pada logika aplikasi. Karena itu SEC-26 wajib diuji sebelum UAT. Pilihan akun database per sekolah diputuskan Database dan Programmer. 

# **Backup dan pemulihan** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-2|Backup harian setiap|Periksa berkas backup|NFR-1|Networ|Belum|
|8|database sekolah|baru muncul setiap hari|2|k +||
||(mysqldump, dijadwalkan|||Databa||



||dengan cron)|||se||
|---|---|---|---|---|---|
|SEC-2<br>9|Salinan backup disimpan di<br>penyimpanan terpisah dari<br>server|Periksa berkas ada di<br>penyimpanan tujuan|NFR-1<br>2|Networ<br>k|Belum|
|SEC-3<br>0|Berkas backup tidak berada<br>di folder yang bisa diakses<br>web, dan izinnya terbatas|Periksa lokasi dan izin<br>berkas|NFR-1<br>2|Networ<br>k|Belum|
|SEC-3<br>1|Restore terbukti berhasil ke<br>database baru (simulasi<br>pemulihan P15)|Pulihkan salinan ke<br>database uji, periksa<br>jumlah baris tabel sama|NFR-1<br>2|Networ<br>k +<br>Databa<br>se|Belum|
|SEC-3<br>2|Masa simpan backup<br>ditetapkan|belum ditentukan, usulan<br>dibahas bersama Database<br>dan masuk TCO|NFR-1<br>2|Networ<br>k|Perlu<br>keputu<br>san|
|SEC-3<br>3|Berkas backup dienkripsi<br>sebelum dikirim ke<br>penyimpanan luar|usulan, perlu keputusan<br>tim karena menambah<br>pekerjaan pengelolaan<br>kunci|NFR-1<br>2|Networ<br>k|Perlu<br>keputu<br>san|



# **Pencatatan dan pemantauan** 

|**ID**|**Kontrol**|**Cara uji**|**NFR**|**PIC**|**Status**|
|---|---|---|---|---|---|
|SEC-34|Log Apache, Laravel, dan<br>autentikasi tersimpan dan diputar<br>(rotasi) agar tidak memenuhi<br>disk|Periksa konfigurasi<br>rotasi log dan sisa<br>disk|NFR-1<br>3|Networ<br>k|Belum|
|SEC-35|Pemantauan sederhana: layanan<br>dapat dicek ketersediaannya|alat pemantau belum<br>dipilih|NFR-1<br>3|Networ<br>k|Perlu<br>keputus<br>an|



