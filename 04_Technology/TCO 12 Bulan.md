**TCO 12 Bulan** 

Dokumen ini menghitung total biaya kepemilikan (TCO) selama 12 bulan untuk menjalankan Pustaka Nusa di cloud. Dasarnya adalah Opsi A dari hosting-options.md (Biznet Gio NEO Lite MS 4.2), ditambah komponen yang waktu itu belum dihitung: domain dan penyimpanan backup. Susunan yang dihitung adalah satu VPS, sesuai keputusan tim di ip-plan.md. Staging untuk tugas dijalankan pada VM Ubuntu di laptop tim dan tidak menimbulkan biaya (Rp0), sehingga tidak masuk perhitungan. Angka dalam dokumen ini adalah estimasi biaya produksi, bukan biaya yang benar-benar dikeluarkan tim selama tugas. Yang dihitung hanya biaya infrastruktur. Biaya tenaga tim, listrik di sekolah, dan perangkat milik sekolah tidak termasuk, karena sekolah hanya memakai browser. 

# **Harga satuan yang dipakai** 

Harga Biznet Gio diperiksa ulang pada 1 Desember 2026 di halaman daftar harga resmi, dan paket MS 4.2 masih Rp139.000 per bulan, sama seperti catatan 23 November. 

|**Komponen**|**Harga satuan**|**Status**|
|---|---|---|
|VPS NEO Lite MS|Rp139.000 / bulan|Terverifikasi 1 Des 2026. Sudah termasuk PPN|
|4.2 (2 vCPU, 4 GB,<br>60 GB)||menurut halaman checkout (catat 23 Nov)|
|NEO Object|Rp1.000 / GB /|Terverifikasi 1 Des 2026. Halaman produk tidak|
|Storage, Single|bulan|menyebut PPN, kuota gratis, atau biaya transfer|
|Region|||
|GIO Backup|Mulai<br>Rp2.699.000 /<br>bulan (500 GB)|Terverifikasi,**tidak dipakai**: paket terkecil terlalu<br>besar untuk MVP|
|Domain|[diisi] per tahun|Belum ada keputusan nama dan registrar. Lihat<br>asumsi di bawah|



# **Asumsi** 

1. Domain Rp200.000 per tahun. Angka ini titik tengah kasar dari kisaran Rp140.000– Rp280.000 per tahun yang disebut artikel harga domain Hostinger (2026). Harga domain .id sebenarnya bergantung pada registrar dan ekstensi, dan sebagian registrar memberi harga tahun pertama yang lebih murah daripada perpanjangan. Ganti dengan harga dari halaman checkout registrar yang dipilih. 

2. Penyimpanan backup 20 GB. Pada MVP datanya dummy dan kecil. 20 GB mencukupi sekitar 30 hari salinan dump terkompresi untuk dua perpustakaan simulasi. Ukuran sebenarnya diketahui setelah uji backup di P15. 

3. PPN Object Storage belum diketahui. Perhitungan utama memakai harga apa adanya; baris sensitivitas di bawah menambah PPN 11% sebagai kemungkinan terburuk. 

4. Satu VPS (2 vCPU / 4 GB) cukup untuk MVP. Spesifikasi ini masih perlu divalidasi dengan Programmer dan DBA (lihat hosting-options.md, bagian 5) 

# **Rincian biaya Satu VPS** 

|**Komponen**|**Perhitungan**|**12 bulan**|
|---|---|---|
|VPS MS 4.2|Rp139.000 × 12|Rp1.668.000|
|Penyimpanan backup (asumsi 20|20 × Rp1.000 × 12|Rp240.000|
|GB)|||
|Domain (asumsi)|Rp200.000 × 1 tahun|Rp200.000|
|**Total**||**Rp2.108.000**|
|Rata-rata per bulan|Rp2.108.000 ÷ 12|± Rp175.667|



# **Sensitivitas** 

|**Perubahan asumsi**|**Pengaruh pada**<br>**total**|**Total baru**|
|---|---|---|
|Domain Rp140.000 (batas bawah kisaran)|−Rp60.000|Rp2.048.000|
|Domain Rp280.000 (batas atas kisaran)|+Rp80.000|Rp2.188.000|
|Backup 100 GB, bukan 20 GB|+Rp960.000|Rp3.068.000|
|Object Storage ternyata belum termasuk PPN 11%|+Rp26.400|Rp2.134.400|



Komponen yang paling menentukan adalah jumlah VPS. Domain dan backup menggeser total hanya dalam hitungan ratusan ribu rupiah pada skala MVP. 

# **Pembanding: Opsi B (DigitalOcean)** 

Dari hosting-options.md, VPS setara dengan backup harian bawaan berbiaya US 31 _,_ 20 _perbulan,atau± Rp_ 6.809.007 _pertahun pada kursRp_ 18.186 _,_ 45/ _US_ (BI, 23 Nov 2026). Angka ini belum ditambah domain, belum memuat PPN, dan kurs belum diperbarui sejak 23 November. Dibanding VPS Opsi A (Rp1.668.000 per tahun), biayanya sekitar 4 kali lipat, sehingga rekomendasi tetap Opsi A. 

