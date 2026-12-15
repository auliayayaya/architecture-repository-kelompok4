-- ============================================================
-- 02 · CONSTRAINT & INDEKS TAMBAHAN (REVISI 2, tanpa error)
-- Disusun oleh:  ______________ (DBA)
-- Direview oleh: ______________ (Programmer)
-- Tanggal:       ______________
--
-- STATUS di pustaka_nusa: semua item di bagian 0 sudah ada (= 1).
-- Maka file ini hanya perlu dijalankan bagian 0 dan bagian 3 (membaca).
-- Blok pemasangan (bagian 1 sampai 2) DIKOMENTARI supaya tidak error #1061.
-- Buka komentar hanya untuk database yang item-nya 0 di bagian 0.
-- Tidak ada perintah DROP di file ini.
-- ============================================================

-- ------------------------------------------------------------
-- 0. CEK: item yang sudah ada (1 = ada, 0 = belum)
-- ------------------------------------------------------------
SELECT 'uq_denda_peng_jenis' AS item,
       (COUNT(*) > 0) AS ada
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda' AND INDEX_NAME = 'uq_denda_peng_jenis'
UNION ALL
SELECT 'ck_denda_bayar',
       (COUNT(*) > 0)
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND CONSTRAINT_NAME = 'ck_denda_bayar'
UNION ALL
SELECT 'idx_dp_jatuh_tempo',
       (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'detail_peminjaman' AND INDEX_NAME = 'idx_dp_jatuh_tempo'
UNION ALL
SELECT 'idx_eksemplar_status',
       (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'eksemplar' AND INDEX_NAME = 'idx_eksemplar_status'
UNION ALL
SELECT 'idx_keanggotaan_status',
       (COUNT(*) > 0)
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'keanggotaan' AND INDEX_NAME = 'idx_keanggotaan_status';

-- ------------------------------------------------------------
-- 1. UNIQUE (DIKOMENTARI: sudah terpasang di pustaka_nusa)
-- ------------------------------------------------------------
-- ALTER TABLE pustaka_nusa.denda
--   ADD CONSTRAINT uq_denda_peng_jenis UNIQUE (id_pengembalian, jenis_denda);

-- ------------------------------------------------------------
-- 2. CHECK antarkolom (DIKOMENTARI: sudah terpasang di pustaka_nusa)
--    Tidak ada CHECK jumlah_denda > 0, karena denda Rusak/Hilang boleh 0.
-- ------------------------------------------------------------
-- ALTER TABLE pustaka_nusa.denda
--   ADD CONSTRAINT ck_denda_bayar
--   CHECK ((status_bayar = 'Dibayar') = (tanggal_bayar IS NOT NULL));

-- ------------------------------------------------------------
-- 3. INDEKS (DIKOMENTARI: sudah terpasang di pustaka_nusa)
-- ------------------------------------------------------------
-- CREATE INDEX idx_dp_jatuh_tempo ON pustaka_nusa.detail_peminjaman (tanggal_jatuh_tempo);
-- CREATE INDEX idx_eksemplar_status ON pustaka_nusa.eksemplar (status);
-- CREATE INDEX idx_keanggotaan_status ON pustaka_nusa.keanggotaan (status);

-- ------------------------------------------------------------
-- 4. PEMERIKSAAN indeks denda (hanya membaca, tidak mengubah apa pun)
--    Dipakai untuk pertanyaan terbuka di pembahasan_programmer.md bagian 5.
-- ------------------------------------------------------------
SELECT INDEX_NAME,
       GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) AS kolom,
       NON_UNIQUE
FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA = 'pustaka_nusa' AND TABLE_NAME = 'denda'
GROUP BY INDEX_NAME, NON_UNIQUE
ORDER BY INDEX_NAME;
