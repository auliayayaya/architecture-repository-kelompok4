# Topologi Final 


Dokumen ini menetapkan rancangan teknologi target Pustaka Nusa: **satu platform di cloud yang dipakai banyak perpustakaan sekolah lewat browser**. Platform dijalankan tim Pustaka Nusa di layanan terkelola Railway; sekolah tidak perlu membeli atau merawat server. Dokumen ini merevisi `topologi-final.md` v1.0 (1 Desember 2026), yang masih memakai VPS Ubuntu, dan melanjutkan `topologi-to-be.md` v0.3.

## Diagram topologi

```mermaid
flowchart LR
  subgraph SA["Sekolah A"]
    A1["Pustakawan dan Kepala<br/>(browser)"]
    A2["Siswa<br/>(browser)"]
  end
  subgraph SB["Sekolah B dan seterusnya"]
    B1["Pustakawan, Kepala, Siswa<br/>(browser)"]
  end

  NET(("Internet<br/>HTTPS 443"))

  subgraph RW["Project Railway - Pustaka Nusa"]
    EDGE["Domain publik + HTTPS<br/>(disediakan platform)"]
    APP["Layanan aplikasi<br/>Laravel 12, Nginx + PHP 8.3<br/>login, peran, logika"]
    VOL[("Volume<br/>berkas unggahan")]
    DB[("Layanan MySQL<br/>database per sekolah<br/>jaringan privat saja")]
  end

  GH["Repository GitHub<br/>branch main"]
  BAK[("Backup berkala per database<br/>penyimpanan terpisah")]
  ADM["Tim Pustaka Nusa<br/>dashboard dan CLI Railway"]

  A1 --> NET
  A2 --> NET
  B1 --> NET
  NET --> EDGE
  EDGE --> APP
  APP --> VOL
  APP -->|"jaringan privat"| DB
  GH -->|"build dari Dockerfile"| APP
  DB -. dump berkala .-> BAK
  ADM -->|"akses terkelola"| APP
  ADM -->|"akses terkelola"| DB
```

Diagram ini menggambarkan lingkungan staging dan produksi; keduanya memakai susunan yang sama dan berbeda pada project atau environment Railway-nya (lihat bagian 8).

## Komponen dan fungsinya

| Komponen | Fungsi | Status |
|---|---|---|
| Browser di perangkat sekolah | Satu-satunya yang dibutuhkan sekolah | Tetap |
| Domain publik + HTTPS | Alamat akses dan enkripsi lalu lintas | Disediakan Railway; belum dibuat |
| Layanan aplikasi | Menjalankan Laravel 12 dari `Dockerfile` repository (image Nginx + PHP-FPM, PHP 8.3); login, peran, logika aplikasi | `Dockerfile` ada di repository; belum dideploy |
| Volume | Menyimpan berkas unggahan (`public/uploads`: foto kartu anggota, sampul buku, foto profil) agar tidak hilang saat deploy | Rancangan; belum dipasang |
| Layanan MySQL | Basis data; **satu database terpisah untuk tiap sekolah**; hanya dapat dicapai lewat jaringan privat | MySQL (dikonfirmasi Database, 1 Desember 2026); versi di Railway belum dicek |
| Backup berkala | Salinan tiap database di penyimpanan terpisah; uji restore di P15 | Usulan Network (F10); cara belum dipilih |
| Repository GitHub | Sumber kode; setiap perubahan di `main` memicu build | Ada |
| Tim Pustaka Nusa (admin) | Pemeliharaan lewat dashboard dan CLI Railway dengan akun yang dilindungi | Akun Railway sudah dibuat; pengaturan keamanan akun belum dicek |

## Akses menurut peran

| Peran | Perangkat | Akses |
|---|---|---|
| Siswa/anggota | Ponsel atau komputer sekolah | Cari katalog, lihat status buku |
| Pustakawan (admin perpustakaan) | PC/laptop perpustakaan | Kelola anggota, buku, peminjaman, pengembalian, denda |
| Kepala perpustakaan | PC/laptop | Laporan dan pengelolaan akun |
| Admin sistem (tim kami) | Laptop tim | Pemeliharaan platform; **tidak** mengakses data sekolah secara rutin |

Kode aplikasi saat ini sudah memiliki tiga peran akun: kepala perpustakaan, admin, dan anggota.

## Pemisahan data antar sekolah

Sudah dikonfirmasi bahwa satu database terpisah untuk tiap sekolah pada layanan MySQL yang sama. Friska Marchella (Database) mengonfirmasi pada 1 Desember 2026 bahwa desain data memang begitu.

Keputusan memilih pilihan A, satu salinan aplikasi per sekolah. Pemeriksaan repository `pustaka-nusa` (branch `main`, commit `56b0998`) menunjukkan aplikasi saat ini memakai satu database sesuai variabel lingkungan, belum ada kode yang berpindah database per sekolah. Pilihan A sesuai dengan kode itu, tidak perlu kode baru, dan isolasinya paling kuat. Pilihan B (satu aplikasi berpindah database) lebih hemat tetapi perlu kode baru dan isolasinya bergantung pada logika aplikasi, sehingga tidak dipakai untuk MVP. Perbandingan yang menjadi dasar keputusan:

| Aspek | Pilihan A — satu salinan aplikasi per sekolah | Pilihan B — satu aplikasi berpindah database |
|---|---|---|
| Cara kerja | Kode yang sama dipasang berulang, tiap sekolah dengan variabel dan database sendiri | Satu aplikasi memilih database sesuai sekolah yang login |
| Kesesuaian dengan kode sekarang | Sesuai; tidak perlu kode baru | Perlu kode baru |
| Isolasi data | Paling kuat (proses dan konfigurasi terpisah) | Bergantung pada logika aplikasi (SEC-26 wajib diuji) |
| Di Railway | Satu layanan aplikasi dan satu domain per sekolah | Satu layanan aplikasi dan satu domain bersama |
| Biaya | Naik per sekolah (satu layanan aplikasi tiap sekolah) | Lebih hemat |
| Penambahan sekolah baru | Duplikasi layanan, buat database, isi variabel | Buat database dan daftarkan sekolah |

karena MVP didemokan dengan satu sekolah, pilihan A berarti satu layanan aplikasi dan satu database, sehingga keputusan ini tidak menghalangi deploy. Yang belum dapat dibuktikan adalah isolasi antar sekolah (KPI K3) dan pendaftaran sekolah baru dalam 30 menit. Keduanya dicatat sebagai batasan dan ditunda ke tahap berikutnya.

Dampak pada infrastruktur:

| Aspek | Dampak |
|---|---|
| Isolasi data | Lebih kuat daripada satu database bersama; mendukung KPI K3 bila ada dua sekolah atau lebih |
| Backup dan restore | Dilakukan **per sekolah**, sehingga satu sekolah dapat dipulihkan tanpa memengaruhi yang lain |
| Biaya dan sumber daya | Naik bersama jumlah sekolah (dihitung di `tco-12-bulan.md`) |
| Sekolah tambahan | Satu layanan aplikasi dan satu domain baru, satu database baru di layanan MySQL yang sama, variabel diisi per sekolah; sekitar US$6 per bulan tambahan (perkiraan kasar) |
| Akun database | Layanan MySQL Railway menyediakan satu akun bawaan; akun terbatas untuk aplikasi dibuat setelah migrasi pertama (`variabel-railway.md`, bagian 6); akun terpisah per sekolah diputuskan Database dan Programmer |

## Keterkaitan dengan backlog dan KPI

| Elemen topologi | Terkait |
|---|---|
| Database terpisah per sekolah | F01 (Must), KPI K3, DoD 3.1 no. 6 |
| Login dan peran | F01, DoD 3.1 no. 5 |
| Akses dari laptop dan ponsel | DoD 3.1 no. 4 |
| Backup dan restore | F10, uji restore P15 |
| Keycloak/SSO **tidak dipakai** | F17 (Won't); dikonfirmasi tim |

## Perubahan dari rancangan lama dan dari kondisi as-is

- Server tidak lagi di sekolah; perangkat TH-01, TH-05 (switch), TH-08 (UPS), dan TH-09 (media backup lokal) tidak diperlukan di sisi sekolah.
- Dari buku kertas (as-is) menjadi basis data terpusat di cloud.
- Dibanding v1.0: VPS Ubuntu, Apache, firewall UFW, dan SSH diganti Railway; web server mengikuti `Dockerfile` repository (Nginx); jumlah sekolah pada MVP menjadi satu.

## Lingkungan: staging dan produksi

| Lingkungan | Tempat | Status |
|---|---|---|
| Staging (tugas) | Project Railway pada masa trial; alamat `*.up.railway.app` | Belum dibuat; menunggu perubahan di repository (`variabel-railway.md`, bagian 2) |
| Produksi (rencana) | Project atau environment Railway terpisah, paket Hobby | Belum dibuat; biaya di `tco-12-bulan.md`. Pemisahan project atau environment diputuskan saat produksi |

Kedua lingkungan memakai susunan yang sama. Perbedaan yang diketahui: versi PHP di Railway adalah 8.3 (dari `Dockerfile`), sedangkan komputer Programmer memakai PHP 8.2.12; versi MySQL di Railway belum dicek (lokal Programmer 8.4.3). Perbedaan MySQL diuji lewat migrasi dan hasilnya dicatat di ADR.
