**IP Plan dan Rencana Port** 

Dokumen ini menetapkan alamat, nama domain, dan port untuk server cloud Pustaka Nusa. Model layanan adalah SaaS: satu server di cloud dipakai banyak sekolah lewat browser, sehingga IP plan hanya mengatur sisi server. Sekolah tidak memerlukan IP tetap, tidak membuka port, dan tidak memasang apa pun. 

# **Alur lalu lintas dan zona** 



<!-- Start of picture text -->
Browser sekolah Admin Pustaka Nusa<br>(IP dinamis, dari Wi-Fi<br>(SSH)<br>sekolah)<br>HTTPS 443 SSH 22, kunci<br>VPS Pustaka Nusa<br>Firewall UFW<br>buka 80, 443<br>22 dibatasi<br>Apache<br>port 80 dan 443<br>Laravel / PHP<br>Database<br>127.0.0.1:3306<br>tidak terbuka ke luar<br>dump harian, keluar lewat<br>443<br>Penyimpanan backup<br>terpisah<br><!-- End of picture text -->

Prinsipnya hanya Apache yang dapat dicapai dari internet. Database tidak pernah memiliki alamat yang bisa diakses dari luar server. 

# **Alamat dan nama** 

|**Komponen**|**Nilai**|**Catatan**|
|---|---|---|
|IP VPS|[diisi setelah VPS dibuat]|Diberikan penyedia hosting; catat dari portal, jangan|
|produksi||diubah-ubah|
|(IPv4)|||
|IP staging|192.168.252.2|Alamat lokal (privat), hanya terlihat dari laptop|
|(VM laptop)||yang menjalankan VM; dicatat 1 Desember 2026|
|IP internal|127.0.0.1 (port 3306)|Database hanya mendengarkan alamat lokal|



|database|||
|---|---|---|
|Nama domain|[belum ditentukan]|Diputuskan tim; HTTPS dari Let's Encrypt<br>membutuhkan nama domain|
|Alamat|https://192.168.252.2|Staging tugas memakai alamat IP lokal dan|
|staging||sertifikat self-signed; tanpa domain|
|Alamat|[subdomain, diisi setelah|Dipakai saat ada sekolah pengguna|
|produksi|domain ada]||
|Catatan DNS|Rekam tipe A dari nama<br>domain ke IP publik VPS|Setelah diubah, tunggu propagasi sebelum meminta<br>sertifikat|
|IPv6|Tidak dipakai pada MVP|Usulan; bisa diaktifkan kemudian|



Cara sekolah dibedakan bergantung pada keputusan Programmer di ADR (lihat topologi-final.md, bagian 5). Pilihan B (satu aplikasi berpindah database) memakai satu alamat untuk semua sekolah. Pilihan A (satu salinan aplikasi per sekolah) memerlukan satu alamat per sekolah, misalnya subdomain, dan sertifikat wildcard atau satu sertifikat per subdomain, tabel ini diperbarui bila A dipilih. Pada staging dengan dua sekolah simulasi, pilihan A dapat dijalankan lewat dua nama host atau dua port pada VM yang sama. 

# **Lingkungan: staging dan produksi** 

Keputusan untuk tugas (1 Desember 2026): staging dijalankan pada VM Ubuntu 24.04 LTS di laptop tim (Rp0), bukan VPS berbayar. Skenario ASP menyebut "deploy ke staging" untuk P14 dan "URL/LAN" untuk demo P15. Produksi tetap direncanakan di Biznet Gio (hosting-options.md) dan belum dibuat. Konfirmasi ke dosen soal akses demo masih ditunggu. Pilihan S1 dan S2 di bawah berlaku untuk produksi nanti: 

|**Pilihan**|**Penjelasan**|**Kelebihan**|**Kekurangan**|
|---|---|---|---|
|S1 (Satu|VPS pertama dipakai|Biaya terendah; cukup|Tidak ada pemisahan staging|
|VPS|sebagai staging dan|untuk Gate 2 dan demo|dan produksi, harus|
|dulu)|demo; produksi dibuat<br>nanti saat ada sekolah<br>pengguna|P15|dipindahkan atau diulang saat<br>produksi dibuat|
|S2 (Dua|Satu staging, satu|Pemisahan jelas, uji|Tambah sekitar Rp1.668.000|
|VPS)|produksi sejak awal|tidak mengganggu data<br>sekolah|per tahun pada Opsi A<br>(Rp139.000 × 12 bulan)|



Usulan Network untuk produksi adalah S1. Pada rentang P14 sampai P16 kebutuhan hanya demo, dan data yang dipakai adalah data dummy. Pemisahan staging dan produksi dibuat ketika ada sekolah yang benar-benar memakai layanan. Keputusan akhir ada pada tim dan dicatat di ADR. 

# **Rencana port (server)** 

|**Port**|**Protoko**<br>**l**|**Arah**|**Sumber**|**Fungsi**|**Status**|
|---|---|---|---|---|---|
|80|TCP|Masuk|Publik|Mengalihkan ke HTTPS dan<br>validasi sertifikat Let's Encrypt|Dibuka|
|443|TCP|Masuk|Publik|HTTPS, akses aplikasi oleh<br>sekolah|Dibuka|
|22|TCP|Masuk|Hanya<br>admin<br>Pustaka<br>Nusa|SSH untuk pemeliharaan, login<br>dengan kunci|Dibuka terbatas|
|3306|TCP|—|—|Database|Tidak dibuka,<br>hanya 127.0.0.1|
|Lainnya|—|Masuk|—|—|Ditutup (default<br>tolak)|



Lalu lintas keluar dibiarkan terbuka agar server dapat memperbarui paket, mengunduh dependensi, dan mengirim salinan backup lewat HTTPS ke penyimpanan terpisah. Usulan aturan UFW yaitu aturan SSH harus ditambahkan sebelum UFW diaktifkan, agar koneksi tidak terputus. 

```
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw limit 22/tcp
```

```
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

```
sudo ufw enable
```

```
sudo ufw status verbose
```

Status staging aturan di atas sudah dipasang dan teruji pada VM staging (keamanan-checklist.md, SEC-03 dan SEC-06). Dari luar VM, port 3306 tidak terjangkau. Jika portal penyedia hosting memiliki firewall sendiri, aturannya harus sama dengan UFW. Hal ini perlu dicek di portal Biznet Gio setelah VPS dibuat. 

# **Akses administrasi** 

|**Aspek**|**Rencana**|
|---|---|
|Akun|Akun pengguna non-root dengan hak sudo; login root melalui SSH|
||dimatikan|



|Autentikasi|Kunci SSH; login dengan kata sandi dimatikan|
|---|---|
|Daftar admin|Programmer|
|Penyimpanan kunci|Tidak boleh dimasukkan ke repository|
|dan kata sandi||



# **Sisi sekolah** 

|**Aspek**|**Keterangan**|
|---|---|
|IP|Dinamis, mengikuti jaringan sekolah; tidak perlu IP tetap|
|Port masuk|Tidak ada yang perlu dibuka|
|Koneksi|Browser harus dapat mengakses alamat Pustaka Nusa lewat HTTPS (443)|
|keluar||
|Risiko|Sekolah yang memakai filter web atau proxy dapat memblokir domain baru|
|Tindakan|Tambahkan ke daftar periksa onboarding: uji akses ke alamat Pustaka Nusa dari<br>PC perpustakaan sebelum pelatihan|



