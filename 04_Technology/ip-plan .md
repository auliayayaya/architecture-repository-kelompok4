# Daftar Layanan, Alamat, dan Port 


Sebelumnya Dokumen ini merupakan IP plan untuk satu VPS. Karena aplikasi dijalankan di Railway, tidak ada alamat IP tetap, rentang jaringan, atau firewall yang diatur tim. Yang diatur sekarang adalah layanan, alamat akses, port, dan variabel. Model layanan tetap SaaS: sekolah tidak memerlukan IP tetap, tidak membuka port, dan tidak memasang apa pun. Nilai yang baru diketahui setelah deploy (misalnya nama domain) sengaja dikosongkan dan ditandai `[diisi]`.

## Alur lalu lintas

```mermaid
flowchart LR
  SEK["Browser sekolah<br/>(IP dinamis, dari Wi-Fi sekolah)"]
  ADM["Tim Pustaka Nusa<br/>(dashboard dan CLI)"]

  subgraph RAIL["Project Railway"]
    EDGE["Edge Railway<br/>HTTPS 443"]
    APP["Layanan aplikasi<br/>Nginx + PHP-FPM, Laravel"]
    DB[("Layanan MySQL<br/>3306, jaringan privat")]
  end

  STO[("Penyimpanan backup<br/>terpisah")]

  SEK -->|"HTTPS 443"| EDGE
  EDGE --> APP
  APP -->|"jaringan privat"| DB
  ADM -->|"HTTPS"| RAIL
  DB -. "dump berkala, keluar lewat HTTPS" .-> STO
```

Prinsipnya: hanya layanan aplikasi yang dapat dicapai dari internet. Database tidak diberi alamat publik.

## Layanan, alamat, dan nama

| Komponen | Nilai | Catatan |
|---|---|---|
| Layanan aplikasi | Dibangun dari `Dockerfile` repository `pustaka-nusa`, branch `main` | Nama layanan `[diisi]` |
| Layanan database | MySQL terkelola Railway | Nama layanan harus sama dengan yang dipakai di variabel (`MySQL` pada contoh) |
| Alamat staging | `https://[diisi].up.railway.app` | Dibuat lewat Settings, Networking, Generate Domain |
| Alamat internal database | `${{MySQL.MYSQLHOST}}` port `${{MySQL.MYSQLPORT}}` | Alamat jaringan privat; diisi otomatis lewat referensi variabel |
| Nama domain sendiri | `[belum ditentukan]` | Opsional untuk tugas. Kalau dipakai, domain ditambahkan di Settings, Networking, dan DNS mengarah ke alamat CNAME yang diberikan Railway |
| IP publik | Tidak dicatat | Dikelola platform dan dapat berubah |
| Alamat produksi | `[subdomain, diisi setelah domain ada]` | Dipakai saat ada sekolah pengguna |
| IPv6 | Tidak diatur tim | |

Cara sekolah dibedakan Pilihan A itu satu salinan aplikasi per sekolah, sehingga tiap sekolah memiliki satu layanan aplikasi dan satu domain sendiri. Pada MVP satu sekolah, alamat staging di atas berlaku apa adanya.

## Lingkungan: staging dan produksi

staging dijalankan di*Railway pada masa trial (kredit US$5, gratis), menggantikan VM Ubuntu di laptop. Produksi direncanakan di Railway paket Hobby dan belum dibuat. 

## Port

| Port | Arah | Sumber | Fungsi | Status |
|---|---|---|---|---|
| 443 | Masuk | Publik | HTTPS, akses aplikasi oleh sekolah; diterima edge Railway | Disediakan platform |
| 80 atau 8080 | Masuk (internal) | Edge Railway | Port yang dilayani container aplikasi | **Belum dibuktikan.** `Dockerfile` menulis `EXPOSE 8080`, sedangkan image `webdevops/php-nginx` umumnya melayani port 80. Bila ada galat 502, atur `PORT=80` atau target port domain (`variabel-railway.md`) |
| 3306 | Internal | Layanan aplikasi | MySQL, hanya jaringan privat | Tidak dibuka ke publik |
| Lainnya | — | — | — | Tidak ada yang diatur tim |

Tidak ada firewall UFW, SSH, atau aturan port yang dikelola tim. Perlindungan jaringan di level server menjadi bagian platform. Hasil uji firewall pada VM Ubuntu (1 Desember 2026) tidak berlaku untuk Railway.

## Akses administrasi

| Aspek | Rencana |
|---|---|
| Akun | Akun Railway milik anggota tim, dilindungi kata sandi kuat dan autentikasi dua langkah bila tersedia (SEC-04) |
| Daftar admin | `[diisi: siapa yang memegang akses, minimal Network dan Programmer]` |
| Cara akses | Dashboard dan CLI Railway; tidak ada SSH ke server |
| Rahasia | `APP_KEY`, kata sandi database, dan variabel lain hanya di tab Variables, tidak di repository atau dokumen |

## Sisi sekolah

| Aspek | Keterangan |
|---|---|
| IP | Dinamis, mengikuti jaringan sekolah; tidak perlu IP tetap |
| Port masuk | Tidak ada yang perlu dibuka |
| Koneksi keluar | Browser harus dapat mengakses alamat Pustaka Nusa lewat HTTPS (443) |
| Risiko | Sekolah yang memakai filter web atau proxy dapat memblokir domain `up.railway.app` atau domain baru |
| Tindakan | Tambahkan ke daftar periksa onboarding: uji akses ke alamat Pustaka Nusa dari PC perpustakaan sebelum pelatihan |
