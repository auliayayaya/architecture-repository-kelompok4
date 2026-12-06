# TCO 12 Bulan 


Dokumen ini menghitung total biaya kepemilikan (TCO) selama 12 bulan untuk menjalankan Pustaka Nusa di cloud. Dasarnya adalah Railway, sesuai `hosting-options.md` v0.3. Versi sebelumnya (v0.2) menghitung satu VPS Biznet Gio sebesar Rp2.108.000 per tahun; angka itu tetap disimpan sebagai pembanding di bagian 6.

Yang dihitung hanya biaya infrastruktur. Biaya tenaga tim, listrik di sekolah, dan perangkat milik sekolah tidak termasuk, karena sekolah hanya memakai browser.

Staging tugas berjalan di Railway selama masa trial (kredit US$5, gratis). Angka dalam dokumen ini adalah estimasi biaya produksi satu sekolah, bukan biaya yang benar-benar dikeluarkan selama tugas.

## Cara Railway menagih

| Hal | Isi | Sumber |
|---|---|---|
| Langganan Hobby | US$5 per bulan, sudah memuat pemakaian US$5 | Dokumentasi Railway, Pricing Plans |
| Kelebihan pemakaian | Bila pemakaian lebih dari US$5, selisihnya ditagih. Contoh di dokumentasi: pemakaian US$7 berarti tagihan US$7 | Sama |
| CPU | US$20 per vCPU per bulan | Sama |
| RAM | US$10 per GB per bulan | Sama |
| Penyimpanan volume | US$0,15 per GB per bulan | Sama |
| Lalu lintas keluar | US$0,05 per GB | Sama |
| Proses build | Gratis | Sama |

Tagihan bulanan jadi sama dengan pemakaian bila pemakaian di atas US$5, dan US$5 bila di bawahnya. Pemakaian dihitung dari sumber daya yang benar-benar dipakai, sehingga RAM yang ditempati aplikasi dan database paling menentukan.

Kurs: Rp18.186,45 per US$ (BI, 23 November 2026).

## Skenario pemakaian untuk satu sekolah

Pemakaian rata-rata sebulan tiap skenario adalah asumsi. Nilainya baru diketahui setelah aplikasi berjalan beberapa hari dan dibaca dari tab Usage atau Metrics di Railway.

| Skenario | Layanan aplikasi (RAM, CPU) | Layanan MySQL (RAM, CPU, volume) | Lalu lintas keluar |
|---|---|---|---|
| Ringan | 0,25 GB, 0,02 vCPU | 0,4 GB, 0,02 vCPU, 1 GB | 2 GB |
| Sedang | 0,5 GB, 0,05 vCPU | 0,75 GB, 0,03 vCPU, 2 GB | 5 GB |
| Berat | 1 GB, 0,15 vCPU | 1,5 GB, 0,08 vCPU, 5 GB | 20 GB |

| Skenario | Aplikasi | MySQL | Lalu lintas | Pemakaian per bulan | Tagihan per bulan |
|---|---|---|---|---|---|
| Ringan | US$2,90 | US$4,55 | US$0,10 | US$7,55 | US$7,55 ≈ Rp137.308 |
| Sedang | US$6,00 | US$8,40 | US$0,25 | US$14,65 | US$14,65 ≈ Rp266.431 |
| Berat | US$13,00 | US$17,35 | US$1,00 | US$31,35 | US$31,35 ≈ Rp570.145 |

Perhitungan contoh (skenario sedang): aplikasi 0,5 × 10 + 0,05 × 20 = 6,00; MySQL 0,75 × 10 + 0,03 × 20 + 2 × 0,15 = 8,40; lalu lintas 5 × 0,05 = 0,25.

## Kredit trial dan jadwal demo

Trial memberi kredit US$5 sekali pakai untuk 30 hari, setelah 30 hari berlalu atau US$5 habis, akun kembali ke paket Free dengan kredit US$1 per bulan, dan layanan berhenti bila kredit itu habis. Bila layanan menyala terus, kredit US$5 habis dalam:

| Skenario | Perkiraan kredit habis |
|---|---|
| Ringan | ± 20 hari |
| Sedang | ± 10 hari |
| Berat | ± 5 hari |

Akibatnya, trial tidak dijamin cukup*sampai demo P15. Pilihan yang masuk akal:

1. Deploy sedekat mungkin dengan jadwal uji dan demo, dan matikan layanan bila tidak dipakai.
2. Upgrade ke Hobby (US$5, ≈ Rp90.932) sebelum demo supaya layanan tidak berhenti di tengah presentasi. Keputusan dan pembayarannya ada pada tim.

## Rincian biaya 12 bulan (satu sekolah)

| Komponen | Perhitungan | Ringan | Sedang | Berat |
|---|---|---|---|---|
| Railway (Hobby) | tagihan bulanan × 12 | Rp1.647.692 | Rp3.197.178 | Rp6.841.742 |
| Penyimpanan backup di luar Railway (asumsi 20 GB) | 20 × Rp1.000 × 12 | Rp240.000 | Rp240.000 | Rp240.000 |
| Domain (asumsi) | Rp200.000 × 1 tahun | Rp200.000 | Rp200.000 | Rp200.000 |
| **Total** | | **Rp2.087.692** | **Rp3.637.178** | **Rp7.281.742** |
| Rata-rata per bulan | total ÷ 12 | ± Rp173.974 | ± Rp303.098 | ± Rp606.812 |

**Asumsi yang dipakai (bukan fakta):**

1. **Domain Rp200.000 per tahun.** Titik tengah kisaran Rp140.000 sampai Rp280.000 dari artikel harga domain Hostinger (2026). Ganti dengan harga resmi dari registrar yang dipilih. Domain **tidak wajib** untuk demo, karena Railway menyediakan alamat `*.up.railway.app`.
2. **Backup 20 GB di penyimpanan terpisah dengan tarif Rp1.000 per GB per bulan** (tarif NEO Object Storage Biznet Gio yang diperiksa 1 Desember 2026). Tempat penyimpanan backup belum dipilih; angka ini hanya sebagai ukuran biaya. Ukuran sebenarnya diketahui setelah uji backup di P15.
3. Volume uploads dan database dihitung di komponen Railway (US$0,15 per GB). Fitur backup volume bawaan Railway belum dipelajari rinciannya dan tidak dihitung.
4. Pajak (PPN) dan biaya pembayaran kartu belum dicek, dan belum dimasukkan.
5. Perhitungan ini untuk **satu sekolah**. Dengan Pilihan A (ADR-001, satu salinan aplikasi per sekolah), tiap sekolah menambah satu layanan aplikasi, sehingga biaya aplikasi naik per sekolah.

## 6. Sensitivitas dan pembanding

| Perubahan asumsi | Pengaruh | Keterangan |
|---|---|---|
| Kurs naik ke Rp20.000 per US$ (skenario sedang) | + Rp319.000 per tahun | Biaya Railway dalam dolar |
| Domain tidak dibeli | − Rp200.000 | Memakai alamat bawaan Railway |
| Backup 100 GB, bukan 20 GB | + Rp960.000 | |
| Tambah satu sekolah (Pilihan A, skenario sedang) | + sekitar US$6 per bulan (layanan aplikasi) | Perkiraan kasar |

**Pembanding: VPS Biznet Gio (v0.2).** Satu VPS MS 4.2 Rp1.668.000 + backup Rp240.000 + domain Rp200.000 = **Rp2.108.000 per tahun**, dalam rupiah dan harganya tetap. Dibanding itu:

- Skenario **ringan** (Rp2,09 juta) hampir sama dengan VPS.
- Skenario **sedang** (Rp3,64 juta) sekitar 1,7 kali lebih mahal.
- Skenario **berat** (Rp7,28 juta) sekitar 3,5 kali lebih mahal.

Jadi Railway tidak otomatis lebih murah. Keuntungannya ada pada waktu dan tenaga (tidak merawat server) dan trial gratis, bukan pada biaya tahunan. Kesimpulan untuk MVP satu sekolah: biaya masih wajar bila pemakaian termasuk ringan sampai sedang, dan perlu ditinjau ulang setelah pemakaian nyata terukur.

