-- ============================================================
-- PENGUJIAN TRANSAKSI PEMINJAMAN
-- Database : pustaka_nusa
-- Tanggal  : 9 Desember 2026
--
-- Tujuan:
--   1. Menguji COMMIT pada transaksi peminjaman multi-tabel.
--   2. Menguji ROLLBACK pada transaksi peminjaman multi-tabel.
--
-- Tabel yang terlibat:
--   peminjaman
--   detail_peminjaman
--   eksemplar
--
-- Data uji yang digunakan:
--   id_keanggotaan       : 1 (Alya Putri Maharani)
--   id_user              : 5
--   id_aturan_sirkulasi  : 1 (Aturan Standar Siswa)
--   masa_pinjam_hari     : 7
--   maks_buku_pinjam     : 3
--
-- PENTING:
--   Script ini mendokumentasikan pengujian yang telah dilakukan.
--   Pengujian COMMIT menyimpan data secara permanen.
--   Jangan jalankan ulang tanpa memeriksa data dan memilih eksemplar
--   tersedia yang baru. Pengujian COMMIT akan membuat transaksi baru.
-- ============================================================


-- ============================================================
-- BAGIAN 1. PEMERIKSAAN DATA ANGGOTA AKTIF
-- ============================================================

SELECT
    k.id_keanggotaan,
    k.nomor_kartu,
    a.id_user,
    u.name AS nama_user,
    k.status AS status_keanggotaan
FROM keanggotaan k
JOIN anggota a ON a.id_anggota = k.id_anggota
JOIN users u ON u.id = a.id_user
WHERE k.status = 'Aktif'
  AND u.aktif = 1
LIMIT 10;


-- ============================================================
-- BAGIAN 2. PEMERIKSAAN ATURAN SIRKULASI AKTIF
-- ============================================================

SELECT
    id_aturan_sirkulasi,
    nama_aturan,
    masa_pinjam_hari,
    maks_buku_pinjam,
    aktif
FROM aturan_sirkulasi
WHERE aktif = 1;


-- ============================================================
-- BAGIAN 3. PERSIAPAN VARIABEL PENGUJIAN
-- Pilih dua eksemplar yang masih tersedia:
-- satu untuk COMMIT dan satu untuk ROLLBACK.
-- ============================================================

SET @id_eksemplar_commit = (
    SELECT id_eksemplar
    FROM eksemplar
    WHERE status = 'Tersedia'
    ORDER BY id_eksemplar
    LIMIT 1 OFFSET 0
);

SET @id_eksemplar_rollback = (
    SELECT id_eksemplar
    FROM eksemplar
    WHERE status = 'Tersedia'
    ORDER BY id_eksemplar
    LIMIT 1 OFFSET 1
);

SET @tanggal_pinjam = CURDATE();

SET @masa_pinjam = (
    SELECT masa_pinjam_hari
    FROM aturan_sirkulasi
    WHERE id_aturan_sirkulasi = 1
      AND aktif = 1
);

SET @tanggal_jatuh_tempo =
    DATE_ADD(@tanggal_pinjam, INTERVAL @masa_pinjam DAY);

-- Periksa nilai variabel sebelum melanjutkan.
SELECT
    @id_eksemplar_commit AS eksemplar_untuk_commit,
    @id_eksemplar_rollback AS eksemplar_untuk_rollback,
    @tanggal_pinjam AS tanggal_pinjam,
    @masa_pinjam AS masa_pinjam_hari,
    @tanggal_jatuh_tempo AS tanggal_jatuh_tempo;

SELECT id_eksemplar, kode_barcode, status
FROM eksemplar
WHERE id_eksemplar IN (
    @id_eksemplar_commit,
    @id_eksemplar_rollback
);


-- ============================================================
-- BAGIAN 4. PENGUJIAN TRANSAKSI COMMIT
-- Hasil pengujian aktual:
--   id_peminjaman  : 61
--   id_eksemplar   : 2
--   status akhir   : Dipinjam
--   jatuh tempo    : 7 hari setelah tanggal pinjam
-- ============================================================

START TRANSACTION;

INSERT INTO peminjaman
    (kode_peminjaman, id_keanggotaan, id_user, tanggal_pinjam, catatan)
VALUES
    (
        CONCAT('UJI-COMMIT-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s')),
        1,
        5,
        @tanggal_pinjam,
        'Data pengujian transaksi COMMIT'
    );

SET @id_peminjaman_commit = LAST_INSERT_ID();

INSERT INTO detail_peminjaman
    (id_peminjaman, id_eksemplar, id_aturan_sirkulasi, tanggal_jatuh_tempo)
VALUES
    (
        @id_peminjaman_commit,
        @id_eksemplar_commit,
        1,
        @tanggal_jatuh_tempo
    );

UPDATE eksemplar
SET status = 'Dipinjam'
WHERE id_eksemplar = @id_eksemplar_commit
  AND status = 'Tersedia';

-- Pemeriksaan sebelum COMMIT.
SELECT
    p.id_peminjaman,
    p.kode_peminjaman,
    p.id_keanggotaan,
    p.id_user,
    p.tanggal_pinjam,
    dp.id_eksemplar,
    dp.id_aturan_sirkulasi,
    dp.tanggal_jatuh_tempo,
    e.status AS status_eksemplar
FROM peminjaman p
JOIN detail_peminjaman dp
    ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e
    ON e.id_eksemplar = dp.id_eksemplar
WHERE p.id_peminjaman = @id_peminjaman_commit;

COMMIT;

-- Verifikasi bahwa data tetap tersimpan setelah COMMIT.
SELECT
    p.id_peminjaman,
    p.kode_peminjaman,
    dp.id_eksemplar,
    dp.tanggal_jatuh_tempo,
    e.status AS status_eksemplar
FROM peminjaman p
JOIN detail_peminjaman dp
    ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e
    ON e.id_eksemplar = dp.id_eksemplar
WHERE p.id_peminjaman = @id_peminjaman_commit;


-- ============================================================
-- BAGIAN 5. PENGUJIAN TRANSAKSI ROLLBACK
-- Hasil pengujian aktual:
--   id_peminjaman sementara : 62
--   id_eksemplar            : 5
--   jumlah peminjaman akhir : 0
--   status akhir eksemplar : Tersedia
-- ============================================================

-- Siapkan nilai untuk transaksi ROLLBACK.
SET @id_eksemplar_rollback = (
    SELECT id_eksemplar
    FROM eksemplar
    WHERE status = 'Tersedia'
    ORDER BY id_eksemplar
    LIMIT 1
);

SET @tanggal_pinjam = CURDATE();

SET @masa_pinjam = (
    SELECT masa_pinjam_hari
    FROM aturan_sirkulasi
    WHERE id_aturan_sirkulasi = 1
      AND aktif = 1
);

SET @tanggal_jatuh_tempo =
    DATE_ADD(@tanggal_pinjam, INTERVAL @masa_pinjam DAY);

SET @kode_rollback = CONCAT(
    'UJI-ROLLBACK-',
    DATE_FORMAT(NOW(), '%Y%m%d%H%i%s')
);

START TRANSACTION;

INSERT INTO peminjaman
    (kode_peminjaman, id_keanggotaan, id_user, tanggal_pinjam, catatan)
VALUES
    (
        @kode_rollback,
        1,
        5,
        @tanggal_pinjam,
        'Data pengujian transaksi ROLLBACK'
    );

SET @id_peminjaman_rollback = LAST_INSERT_ID();

INSERT INTO detail_peminjaman
    (id_peminjaman, id_eksemplar, id_aturan_sirkulasi, tanggal_jatuh_tempo)
VALUES
    (
        @id_peminjaman_rollback,
        @id_eksemplar_rollback,
        1,
        @tanggal_jatuh_tempo
    );

UPDATE eksemplar
SET status = 'Dipinjam'
WHERE id_eksemplar = @id_eksemplar_rollback
  AND status = 'Tersedia';

-- Pemeriksaan data sementara sebelum ROLLBACK.
SELECT
    p.id_peminjaman,
    p.kode_peminjaman,
    dp.id_eksemplar,
    e.status AS status_eksemplar
FROM peminjaman p
JOIN detail_peminjaman dp
    ON dp.id_peminjaman = p.id_peminjaman
JOIN eksemplar e
    ON e.id_eksemplar = dp.id_eksemplar
WHERE p.id_peminjaman = @id_peminjaman_rollback;

ROLLBACK;

-- Verifikasi bahwa data peminjaman telah dibatalkan.
SELECT COUNT(*) AS jumlah_data_peminjaman
FROM peminjaman
WHERE kode_peminjaman = @kode_rollback;

-- Verifikasi bahwa status eksemplar kembali Tersedia.
SELECT id_eksemplar, status
FROM eksemplar
WHERE id_eksemplar = @id_eksemplar_rollback;


-- ============================================================
-- BAGIAN 6. KESIMPULAN HASIL PENGUJIAN
--
-- COMMIT:
--   BERHASIL. Data peminjaman dan detail tersimpan,
--   serta status eksemplar berubah menjadi 'Dipinjam'.
--
-- ROLLBACK:
--   BERHASIL. Data peminjaman dan detail dibatalkan,
--   serta status eksemplar kembali menjadi 'Tersedia'.
--
-- Kesimpulan:
--   Pengujian transaksi COMMIT dan ROLLBACK multi-tabel
--   pada database pustaka_nusa berhasil dilakukan.
-- ============================================================
