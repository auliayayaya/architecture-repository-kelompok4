-- ============================================================
-- 02 · CONSTRAINT & INDEKS TAMBAHAN (REVISI 3)
-- Database : pustaka_nusa (MySQL 8 / MariaDB 10.4+)
-- Disusun oleh : Friska Marchella (Database)
-- Direview oleh: Hasyadilla (Programmer)
--
-- Isi: 1 unique, 1 check, 3 indeks.
-- Aman dijalankan berulang kali: tiap item dipasang HANYA bila belum ada.
-- Tidak ada perintah DROP. Tidak mengubah data.
-- Nama indeks mengikuti database (idx_detail_jatuh_tempo).
--
-- Urutan: bagian 0 (pra-cek) -> bagian 1 (pasang) -> bagian 2 (verifikasi)
-- Semua tabel ditulis lengkap dengan nama database (pustaka_nusa.), sehingga
-- hasilnya benar walau phpMyAdmin tidak sedang memilih database ini.
-- ============================================================


-- ------------------------------------------------------------
-- 0. PRA-CEK DATA
--    Dua query ini harus mengembalikan 0 baris sebelum
--    uq_denda_peng_jenis dan ck_denda_bayar dipasang.
-- ------------------------------------------------------------

-- 0a. Denda kembar (satu pengembalian, jenis sama): harus 0 baris
SELECT id_pengembalian, jenis_denda, COUNT(*) AS jumlah
FROM pustaka_nusa.denda
GROUP BY id_pengembalian, jenis_denda
HAVING COUNT(*) > 1;

-- 0b. Denda yang melanggar aturan bayar: harus 0 baris
--     Dibayar harus punya tanggal_bayar, Belum Dibayar harus kosong.
SELECT id_denda, status_bayar, tanggal_bayar
FROM pustaka_nusa.denda
WHERE (status_bayar = 'Dibayar') <> (tanggal_bayar IS NOT NULL);

-- ------------------------------------------------------------
-- 1. PEMASANGAN (hanya jika belum ada)
-- ------------------------------------------------------------

-- 1a. UNIQUE (id_pengembalian, jenis_denda) pada denda
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda'
      AND INDEX_NAME = 'uq_denda_peng_jenis') = 0,
  'ALTER TABLE pustaka_nusa.denda ADD CONSTRAINT uq_denda_peng_jenis UNIQUE (id_pengembalian, jenis_denda)',
  'SELECT ''uq_denda_peng_jenis sudah ada'' AS info');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1b. CHECK: status_bayar Dibayar  <=>  tanggal_bayar terisi
--     Tidak ada CHECK jumlah_denda > 0, karena denda Rusak/Hilang boleh 0.
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda'
      AND CONSTRAINT_NAME = 'ck_denda_bayar') = 0,
  'ALTER TABLE pustaka_nusa.denda ADD CONSTRAINT ck_denda_bayar CHECK ((status_bayar = ''Dibayar'') = (tanggal_bayar IS NOT NULL))',
  'SELECT ''ck_denda_bayar sudah ada'' AS info');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1c. INDEKS jatuh tempo (pencarian pinjaman jatuh tempo / terlambat)
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'detail_peminjaman'
      AND INDEX_NAME = 'idx_detail_jatuh_tempo') = 0,
  'CREATE INDEX idx_detail_jatuh_tempo ON pustaka_nusa.detail_peminjaman (tanggal_jatuh_tempo)',
  'SELECT ''idx_detail_jatuh_tempo sudah ada'' AS info');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1d. INDEKS status eksemplar (hitung stok tersedia)
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'eksemplar'
      AND INDEX_NAME = 'idx_eksemplar_status') = 0,
  'CREATE INDEX idx_eksemplar_status ON pustaka_nusa.eksemplar (status)',
  'SELECT ''idx_eksemplar_status sudah ada'' AS info');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1e. INDEKS status keanggotaan (saring anggota aktif)
SET @sql = IF(
  (SELECT COUNT(*) FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'keanggotaan'
      AND INDEX_NAME = 'idx_keanggotaan_status') = 0,
  'CREATE INDEX idx_keanggotaan_status ON pustaka_nusa.keanggotaan (status)',
  'SELECT ''idx_keanggotaan_status sudah ada'' AS info');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2. VERIFIKASI (hanya membaca): semua kolom "ada" harus 1
-- ------------------------------------------------------------
SELECT 'uq_denda_peng_jenis' AS item, (COUNT(*) > 0) AS ada
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda' AND INDEX_NAME = 'uq_denda_peng_jenis'
UNION ALL
SELECT 'ck_denda_bayar', (COUNT(*) > 0)
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda' AND CONSTRAINT_NAME = 'ck_denda_bayar'
UNION ALL
SELECT 'idx_detail_jatuh_tempo', (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'detail_peminjaman' AND INDEX_NAME = 'idx_detail_jatuh_tempo'
UNION ALL
SELECT 'idx_eksemplar_status', (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'eksemplar' AND INDEX_NAME = 'idx_eksemplar_status'
UNION ALL
SELECT 'idx_keanggotaan_status', (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'keanggotaan' AND INDEX_NAME = 'idx_keanggotaan_status';

-- Daftar indeks tabel denda (hanya membaca)
SELECT INDEX_NAME,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS kolom,
       NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda'
GROUP BY INDEX_NAME, NON_UNIQUE;
