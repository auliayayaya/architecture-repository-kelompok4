# Deployment Diagram 


Diagram ini menunjukkan penempatan komponen dan jalur komunikasinya untuk model SaaS: tidak ada server di sekolah, sekolah hanya memakai browser. Aplikasi dan database berjalan sebagai dua layanan di satu project Railway. Alamat, port, dan variabel mengikuti `ip-plan.md` dan `variabel-railway.md`; kontrol keamanan mengikuti `keamanan-checklist.md`. Dokumen ini merevisi v1.1 yang memakai satu VPS Ubuntu.

## Diagram

```mermaid
flowchart LR
  subgraph SEKOLAH["Sekolah mitra"]
    PC["PC Pustakawan dan Kepala<br/>(browser)"]
    HP["Perangkat siswa<br/>(browser, Wi-Fi sekolah)"]
  end

  ADM["Tim Pustaka Nusa<br/>(Network, Programmer)"]
  GH["GitHub<br/>repository, branch main"]
  NET(("Internet"))

  subgraph RAIL["Railway - project Pustaka Nusa"]
    EDGE["Edge Railway<br/>HTTPS 443, domain *.up.railway.app"]
    subgraph APPSVC["Layanan aplikasi (container)"]
      WEB["Nginx + PHP-FPM 8.3"]
      LAR["Laravel 12<br/>MVC, peran, audit log"]
    end
    VOL[("Volume<br/>/app/public/uploads")]
    subgraph DBSVC["Layanan MySQL"]
      MYSQL[("MySQL<br/>database per sekolah<br/>port 3306, jaringan privat")]
    end
  end

  BAK[("Penyimpanan backup<br/>terpisah")]

  PC -->|"HTTPS 443"| NET
  HP -->|"HTTPS 443"| NET
  NET --> EDGE
  EDGE -->|"port aplikasi"| WEB
  WEB --> LAR
  LAR --> VOL
  LAR -->|"jaringan privat, 3306"| MYSQL
  GH -->|"build dari Dockerfile"| APPSVC
  ADM -->|"push, pull request"| GH
  ADM -->|"dashboard dan CLI"| RAIL
  MYSQL -. "dump berkala" .-> BAK
```

## Rincian node

| Node | Isi | Spesifikasi | Status |
|---|---|---|---|
| Perangkat sekolah | Browser | Tanpa instalasi, tanpa port dibuka | Tetap |
| Edge Railway | Penerima HTTPS dan domain publik | Disediakan platform | Belum dibuat |
| Layanan aplikasi | Image dari `Dockerfile` repository: Nginx + PHP-FPM, PHP 8.3, Laravel 12 | Ukuran sumber daya ditentukan Railway menurut pemakaian; diukur setelah deploy | `Dockerfile` ada, belum dideploy |
| Volume | `public/uploads` (kartu anggota, sampul buku, foto profil) | Trial dan Free: maksimum 0,5 GB; Hobby: 5 GB | Belum dipasang |
| Layanan MySQL | Satu instance, satu database per sekolah | Versi image `[diisi]` (target 8.4) | Belum dibuat |
| Penyimpanan backup | Salinan dump per database | Tempat belum dipilih | Rancangan (P15) |
| GitHub | Sumber kode | Branch `main` memicu build | Ada |

## Jalur komunikasi

| Dari | Ke | Protokol dan port | Keterangan |
|---|---|---|---|
| Browser | Edge Railway | HTTPS 443 | Satu-satunya jalur publik |
| Edge Railway | Layanan aplikasi | HTTP ke port aplikasi (80 atau 8080, belum dibuktikan) | Diatur lewat variabel `PORT` atau target port domain |
| Layanan aplikasi | Layanan MySQL | TCP 3306, jaringan privat | Tidak lewat internet |
| Layanan MySQL | Penyimpanan backup | HTTPS keluar | Saat backup dijalankan |
| GitHub | Layanan aplikasi | Build otomatis | Image dibangun dari `Dockerfile` |
| Tim | Dashboard dan CLI Railway | HTTPS | Akun dilindungi autentikasi dua langkah bila tersedia (SEC-04) |

## Catatan dan keterbatasan

- Tidak ada firewall, SSH, atau Apache yang dikelola tim; itu bagian platform (`keamanan-checklist.md`).
- Layanan MySQL tidak diberi alamat publik. Bila TCP Proxy ada, dimatikan kecuali dipakai sementara untuk backup.
- Dengan Pilihan A (ADR-001, satu salinan aplikasi per sekolah), tiap sekolah tambahan menambah satu blok layanan aplikasi dan satu domain pada diagram; layanan MySQL tetap satu dengan database per sekolah. Pada MVP satu sekolah, diagram di atas berlaku apa adanya.
- Isolasi data antar sekolah belum dapat digambarkan sebagai teruji; lihat `topologi-final.md`, bagian 5.

