CREATE OR REPLACE SQL SECURITY INVOKER VIEW pustaka_nusa.v_eksemplar AS
SELECT
    e.id_eksemplar,
    e.kode_barcode,
    e.kondisi,
    e.status,
    b.id_buku,
    b.judul,
    b.nomor_panggil,
    k.nama_kategori,
    k.rak AS kode_rak
FROM pustaka_nusa.eksemplar e
JOIN pustaka_nusa.buku b     ON b.id_buku = e.id_buku
JOIN pustaka_nusa.kategori k ON k.id_kategori = b.id_kategori;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW pustaka_nusa.v_keanggotaan AS
SELECT
    ka.id_keanggotaan,
    ka.nomor_kartu,
    ka.status,
    a.id_anggota,
    a.kode_anggota,
    a.nis,
    a.nama,
    k.id_kelas,
    CONCAT(k.tingkat, ' ', k.jurusan, ' ', k.nomor_rombel) AS nama_kelas,
    ta.id_tahun_ajaran,
    ta.kode_tahun_ajaran
FROM pustaka_nusa.keanggotaan ka
JOIN pustaka_nusa.anggota a       ON a.id_anggota = ka.id_anggota
JOIN pustaka_nusa.kelas k         ON k.id_kelas = ka.id_kelas
JOIN pustaka_nusa.tahun_ajaran ta ON ta.id_tahun_ajaran = ka.id_tahun_ajaran;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW pustaka_nusa.v_kelas AS
SELECT
    k.id_kelas,
    k.id_tahun_ajaran,
    ta.kode_tahun_ajaran,
    k.tingkat,
    k.jurusan AS kode_jurusan,
    k.nomor_rombel,
    CONCAT(k.tingkat, ' ', k.jurusan, ' ', k.nomor_rombel) AS nama_kelas
FROM pustaka_nusa.kelas k
JOIN pustaka_nusa.tahun_ajaran ta ON ta.id_tahun_ajaran = k.id_tahun_ajaran;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW pustaka_nusa.v_peminjaman_aktif AS
SELECT
    p.id_peminjaman,
    p.kode_peminjaman,
    p.tanggal_pinjam,
    dp.id_detail_peminjaman,
    dp.tanggal_jatuh_tempo,
    e.kode_barcode,
    b.judul,
    va.nama,
    va.nama_kelas
FROM pustaka_nusa.detail_peminjaman dp
JOIN pustaka_nusa.peminjaman p       ON p.id_peminjaman = dp.id_peminjaman
JOIN pustaka_nusa.eksemplar e        ON e.id_eksemplar = dp.id_eksemplar
JOIN pustaka_nusa.buku b             ON b.id_buku = e.id_buku
JOIN pustaka_nusa.v_keanggotaan va   ON va.id_keanggotaan = p.id_keanggotaan
LEFT JOIN pustaka_nusa.pengembalian pg ON pg.id_detail_peminjaman = dp.id_detail_peminjaman
WHERE pg.id_pengembalian IS NULL;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW pustaka_nusa.v_pengembalian AS
SELECT
    pg.id_pengembalian,
    pg.id_detail_peminjaman,
    pg.tanggal_kembali,
    pg.kondisi_kembali,
    dp.tanggal_jatuh_tempo,
    GREATEST(
        DATEDIFF(pg.tanggal_kembali, dp.tanggal_jatuh_tempo) - ats.hari_toleransi,
        0
    ) AS hari_terlambat,
    LEAST(
        GREATEST(
            DATEDIFF(pg.tanggal_kembali, dp.tanggal_jatuh_tempo) - ats.hari_toleransi,
            0
        ) * ats.tarif_denda_per_hari,
        ats.denda_maksimal
    ) AS estimasi_denda_terlambat
FROM pustaka_nusa.pengembalian pg
JOIN pustaka_nusa.detail_peminjaman dp
    ON dp.id_detail_peminjaman = pg.id_detail_peminjaman
JOIN pustaka_nusa.aturan_sirkulasi ats
    ON ats.id_aturan_sirkulasi = dp.id_aturan_sirkulasi;

SELECT TABLE_NAME AS view_terpasang
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = 'pustaka_nusa'
ORDER BY TABLE_NAME;

-- Uji cepat: tidak boleh error
SELECT COUNT(*) AS jumlah_eksemplar          FROM pustaka_nusa.v_eksemplar;
SELECT COUNT(*) AS jumlah_keanggotaan        FROM pustaka_nusa.v_keanggotaan;
SELECT COUNT(*) AS jumlah_kelas              FROM pustaka_nusa.v_kelas;
SELECT COUNT(*) AS jumlah_pinjaman_aktif     FROM pustaka_nusa.v_peminjaman_aktif;
SELECT COUNT(*) AS jumlah_pengembalian FROM pustaka_nusa.v_pengembalian;
