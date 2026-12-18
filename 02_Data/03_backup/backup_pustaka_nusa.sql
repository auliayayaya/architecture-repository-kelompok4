-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 13 Des 2026 pada 00.38
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pustaka_nusa`
--

DELIMITER $$
--
-- Prosedur
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kembalikan_buku` (IN `p_id_detail` BIGINT, IN `p_id_user` BIGINT, IN `p_tanggal` DATE, IN `p_kondisi` VARCHAR(20), OUT `p_id_pengembalian` BIGINT)   BEGIN
    DECLARE v_id_eksemplar  BIGINT DEFAULT NULL;
    DECLARE v_jatuh_tempo   DATE   DEFAULT NULL;
    DECLARE v_id_aturan     BIGINT DEFAULT NULL;
    DECLARE v_toleransi     INT    DEFAULT 0;
    DECLARE v_tarif         INT    DEFAULT 0;
    DECLARE v_maks          INT    DEFAULT 0;
    DECLARE v_denda_rusak   INT    DEFAULT 0;
    DECLARE v_denda_hilang  INT    DEFAULT 0;
    DECLARE v_sudah         INT    DEFAULT 0;
    DECLARE v_hari          INT    DEFAULT 0;
    DECLARE v_status_baru   VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- SELECT INTO tanpa baris tidak error; variabel tetap NULL.
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_id_eksemplar = NULL;

    -- Validasi sama seperti Eksemplar::KONDISI
    IF p_kondisi IS NULL OR p_kondisi NOT IN ('Baik', 'Rusak Ringan', 'Rusak Berat', 'Hilang') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kondisi pengembalian tidak valid.';
    END IF;

    START TRANSACTION;

    -- 1. Kunci detail peminjaman
    SELECT id_eksemplar, tanggal_jatuh_tempo, id_aturan_sirkulasi
      INTO v_id_eksemplar, v_jatuh_tempo, v_id_aturan
      FROM detail_peminjaman
     WHERE id_detail_peminjaman = p_id_detail
     FOR UPDATE;

    IF v_id_eksemplar IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Detail peminjaman tidak ditemukan.';
    END IF;

    -- 2. Sudah pernah dikembalikan?
    SELECT COUNT(*) INTO v_sudah
      FROM pengembalian
     WHERE id_detail_peminjaman = p_id_detail;

    IF v_sudah > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Eksemplar ini sudah dikembalikan.';
    END IF;

    -- 3. Aturan saat transaksi
    SELECT hari_toleransi, tarif_denda_per_hari, denda_maksimal, denda_rusak, denda_hilang
      INTO v_toleransi, v_tarif, v_maks, v_denda_rusak, v_denda_hilang
      FROM aturan_sirkulasi
     WHERE id_aturan_sirkulasi = v_id_aturan;

    -- 4. Hari terlambat setelah toleransi (rumus DendaCalculator::hariTerlambat)
    SET v_hari = GREATEST(DATEDIFF(p_tanggal, v_jatuh_tempo) - v_toleransi, 0);

    -- 5. Catat pengembalian (UNIQUE id_detail_peminjaman juga menolak ganda)
    INSERT INTO pengembalian
        (id_detail_peminjaman, id_user, tanggal_kembali, hari_terlambat, kondisi_kembali, dibuat_pada, diubah_pada)
    VALUES
        (p_id_detail, p_id_user, p_tanggal, v_hari, p_kondisi, NOW(), NOW());
    SET p_id_pengembalian = LAST_INSERT_ID();

    -- 6. Kondisi dan status eksemplar
    SET v_status_baru = CASE p_kondisi
                          WHEN 'Hilang'      THEN 'Hilang'
                          WHEN 'Rusak Berat' THEN 'Dalam Perbaikan'
                          ELSE 'Tersedia'
                        END;

    UPDATE eksemplar
       SET kondisi = p_kondisi, status = v_status_baru, diubah_pada = NOW()
     WHERE id_eksemplar = v_id_eksemplar;

    -- 7. Denda otomatis (id_user dibiarkan NULL, seperti Denda::create di Laravel)
    IF v_hari > 0 THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, NULL, 'Terlambat', LEAST(v_hari * v_tarif, v_maks),
             'Belum Dibayar', CONCAT('Terlambat ', v_hari, ' hari.'), NOW(), NOW());
    END IF;

    IF p_kondisi = 'Rusak Berat' THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, NULL, 'Rusak', v_denda_rusak,
             'Belum Dibayar', 'Buku kembali dalam kondisi rusak berat.', NOW(), NOW());
    ELSEIF p_kondisi = 'Hilang' THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, NULL, 'Hilang', v_denda_hilang,
             'Belum Dibayar', 'Buku dilaporkan hilang.', NOW(), NOW());
    END IF;

    COMMIT;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pinjam_buku` (IN `p_id_keanggotaan` BIGINT, IN `p_id_user` BIGINT, IN `p_kode_barcodes` TEXT, IN `p_tanggal` DATE, IN `p_catatan` VARCHAR(255), OUT `p_id_peminjaman` BIGINT, OUT `p_kode_peminjaman` VARCHAR(30))   BEGIN
    DECLARE v_status_ka   VARCHAR(20) DEFAULT NULL;
    DECLARE v_id_aturan   BIGINT      DEFAULT NULL;
    DECLARE v_masa        INT         DEFAULT 0;
    DECLARE v_maks        INT         DEFAULT 0;
    DECLARE v_sedang      INT         DEFAULT 0;
    DECLARE v_jumlah      INT         DEFAULT 0;
    DECLARE v_rest        TEXT;
    DECLARE v_item        VARCHAR(30);
    DECLARE v_pos         INT;
    DECLARE v_bad         VARCHAR(30) DEFAULT NULL;
    DECLARE v_status_bad  VARCHAR(20);
    DECLARE v_jenis_bad   VARCHAR(80);
    DECLARE v_dummy       INT;
    DECLARE v_msg         VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_barcode;
        RESIGNAL;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_bad = v_bad;

    -- Daftar kode eksemplar -> tabel sementara (tanpa duplikat, tanpa spasi)
    DROP TEMPORARY TABLE IF EXISTS tmp_barcode;
    CREATE TEMPORARY TABLE tmp_barcode (kode VARCHAR(30) NOT NULL PRIMARY KEY) ENGINE=MEMORY;

    SET v_rest = p_kode_barcodes;
    WHILE v_rest IS NOT NULL AND CHAR_LENGTH(TRIM(v_rest)) > 0 DO
        SET v_pos = LOCATE(',', v_rest);
        IF v_pos = 0 THEN
            SET v_item = TRIM(v_rest);
            SET v_rest = NULL;
        ELSE
            SET v_item = TRIM(LEFT(v_rest, v_pos - 1));
            SET v_rest = SUBSTRING(v_rest, v_pos + 1);
        END IF;
        IF CHAR_LENGTH(v_item) > 0 THEN
            INSERT IGNORE INTO tmp_barcode (kode) VALUES (v_item);
        END IF;
    END WHILE;

    SELECT COUNT(*) INTO v_jumlah FROM tmp_barcode;
    IF v_jumlah = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Isi minimal satu kode eksemplar.';
    END IF;

    START TRANSACTION;

    -- 1. Keanggotaan harus Aktif
    SELECT status INTO v_status_ka
      FROM keanggotaan
     WHERE id_keanggotaan = p_id_keanggotaan
     FOR UPDATE;

    IF v_status_ka IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Keanggotaan tidak ditemukan.';
    END IF;
    IF v_status_ka <> 'Aktif' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Keanggotaan siswa ini tidak aktif.';
    END IF;

    -- 2. Aturan yang berlaku (aktif, id terbesar)
    SELECT id_aturan_sirkulasi, masa_pinjam_hari, maks_buku_pinjam
      INTO v_id_aturan, v_masa, v_maks
      FROM aturan_sirkulasi
     WHERE aktif = 1
     ORDER BY id_aturan_sirkulasi DESC
     LIMIT 1;

    IF v_id_aturan IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Belum ada aturan sirkulasi yang aktif. Atur dulu di menu Aturan Sirkulasi.';
    END IF;

    -- 3. Batas pinjam
    SELECT COUNT(*) INTO v_sedang
      FROM detail_peminjaman dp
      JOIN peminjaman p ON p.id_peminjaman = dp.id_peminjaman
     WHERE p.id_keanggotaan = p_id_keanggotaan
       AND NOT EXISTS (SELECT 1 FROM pengembalian pg
                        WHERE pg.id_detail_peminjaman = dp.id_detail_peminjaman);

    IF v_sedang + v_jumlah > v_maks THEN
        SET v_msg = CONCAT('Batas pinjam ', v_maks, ' buku terlampaui (sedang meminjam ', v_sedang, ').');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 4. Kunci semua eksemplar yang diminta
    SELECT COUNT(*) INTO v_dummy
      FROM eksemplar e
      JOIN tmp_barcode t ON t.kode = e.kode_barcode
     FOR UPDATE;

    -- 5. Validasi eksemplar
    SELECT MIN(t.kode) INTO v_bad
      FROM tmp_barcode t
      LEFT JOIN eksemplar e ON e.kode_barcode = t.kode
     WHERE e.id_eksemplar IS NULL;
    IF v_bad IS NOT NULL THEN
        SET v_msg = CONCAT('Kode eksemplar ', v_bad, ' tidak ditemukan.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT MIN(e.kode_barcode) INTO v_bad
      FROM eksemplar e
      JOIN tmp_barcode t ON t.kode = e.kode_barcode
     WHERE e.status <> 'Tersedia';
    IF v_bad IS NOT NULL THEN
        SELECT status INTO v_status_bad FROM eksemplar WHERE kode_barcode = v_bad;
        SET v_msg = CONCAT('Eksemplar ', v_bad, ' tidak tersedia (status: ', v_status_bad, ').');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    SELECT MIN(e.kode_barcode) INTO v_bad
      FROM eksemplar e
      JOIN tmp_barcode t ON t.kode = e.kode_barcode
      JOIN buku b ON b.id_buku = e.id_buku
      JOIN jenis_koleksi j ON j.id_jenis_koleksi = b.id_jenis_koleksi
     WHERE j.dapat_dipinjam = 0;
    IF v_bad IS NOT NULL THEN
        SELECT j.nama_jenis INTO v_jenis_bad
          FROM eksemplar e
          JOIN buku b ON b.id_buku = e.id_buku
          JOIN jenis_koleksi j ON j.id_jenis_koleksi = b.id_jenis_koleksi
         WHERE e.kode_barcode = v_bad;
        SET v_msg = CONCAT('Eksemplar ', v_bad, ' berjenis ', v_jenis_bad,
                           ' dan hanya boleh dibaca di tempat.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_msg;
    END IF;

    -- 6. Header peminjaman (kode seperti Laravel: PJM + ymd + 5 karakter)
    SET p_kode_peminjaman = CONCAT('PJM', DATE_FORMAT(p_tanggal, '%y%m%d'),
                                   UPPER(SUBSTRING(REPLACE(UUID(), '-', ''), 1, 5)));

    INSERT INTO peminjaman
        (kode_peminjaman, id_keanggotaan, id_user, tanggal_pinjam, catatan, dibuat_pada, diubah_pada)
    VALUES
        (p_kode_peminjaman, p_id_keanggotaan, p_id_user, p_tanggal, p_catatan, NOW(), NOW());
    SET p_id_peminjaman = LAST_INSERT_ID();

    -- 7. Detail: satu baris per eksemplar
    --    (trigger 05, jika dipasang, mengecek status sebelum baris ini masuk)
    INSERT INTO detail_peminjaman
        (id_peminjaman, id_eksemplar, id_aturan_sirkulasi, tanggal_jatuh_tempo, dibuat_pada, diubah_pada)
    SELECT p_id_peminjaman, e.id_eksemplar, v_id_aturan,
           DATE_ADD(p_tanggal, INTERVAL v_masa DAY), NOW(), NOW()
      FROM eksemplar e
      JOIN tmp_barcode t ON t.kode = e.kode_barcode;

    -- 8. Status eksemplar -> Dipinjam
    UPDATE eksemplar e
      JOIN tmp_barcode t ON t.kode = e.kode_barcode
       SET e.status = 'Dipinjam', e.diubah_pada = NOW()
     WHERE e.status = 'Tersedia';

    IF ROW_COUNT() <> v_jumlah THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gagal memperbarui status eksemplar.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_barcode;
    COMMIT;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_proses_pengembalian` (IN `p_id_detail` BIGINT UNSIGNED, IN `p_id_user` BIGINT UNSIGNED, IN `p_tanggal_kembali` DATE, IN `p_kondisi` VARCHAR(20), OUT `p_id_pengembalian` BIGINT UNSIGNED, OUT `p_total_denda` INT UNSIGNED)   BEGIN
    DECLARE v_id_eksemplar  BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_jatuh_tempo   DATE DEFAULT NULL;
    DECLARE v_toleransi     INT DEFAULT 0;
    DECLARE v_tarif         INT DEFAULT 0;
    DECLARE v_maks          INT DEFAULT 0;
    DECLARE v_denda_rusak   INT DEFAULT 0;
    DECLARE v_denda_hilang  INT DEFAULT 0;
    DECLARE v_hari          INT DEFAULT 0;
    DECLARE v_sudah         INT DEFAULT 0;
    DECLARE v_status_baru   VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_kondisi NOT IN ('Baik', 'Rusak Ringan', 'Rusak Berat', 'Hilang') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kondisi kembali tidak valid.';
    END IF;

    START TRANSACTION;

    SELECT dp.id_eksemplar, dp.tanggal_jatuh_tempo,
           a.hari_toleransi, a.tarif_denda_per_hari, a.denda_maksimal,
           a.denda_rusak, a.denda_hilang
      INTO v_id_eksemplar, v_jatuh_tempo,
           v_toleransi, v_tarif, v_maks,
           v_denda_rusak, v_denda_hilang
      FROM detail_peminjaman dp
      JOIN aturan_sirkulasi a ON a.id_aturan_sirkulasi = dp.id_aturan_sirkulasi
     WHERE dp.id_detail_peminjaman = p_id_detail
       FOR UPDATE;

    IF v_id_eksemplar IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Detail peminjaman tidak ditemukan.';
    END IF;

    SELECT COUNT(*) INTO v_sudah
      FROM pengembalian WHERE id_detail_peminjaman = p_id_detail;

    IF v_sudah > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Buku ini sudah dikembalikan.';
    END IF;

    SET v_hari = GREATEST(DATEDIFF(p_tanggal_kembali, v_jatuh_tempo) - v_toleransi, 0);

    -- 1) Catat pengembalian
    INSERT INTO pengembalian
        (id_detail_peminjaman, id_user, tanggal_kembali, hari_terlambat, kondisi_kembali, dibuat_pada, diubah_pada)
    VALUES
        (p_id_detail, p_id_user, p_tanggal_kembali, v_hari, p_kondisi, NOW(), NOW());

    SET p_id_pengembalian = LAST_INSERT_ID();

    -- 2) Denda terlambat
    IF v_hari > 0 THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, p_id_user, 'Terlambat', LEAST(v_hari * v_tarif, v_maks),
             'Belum Dibayar', CONCAT('Terlambat ', v_hari, ' hari.'), NOW(), NOW());
    END IF;

    -- 3) Denda rusak berat / hilang
    IF p_kondisi = 'Rusak Berat' THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, p_id_user, 'Rusak', v_denda_rusak,
             'Belum Dibayar', 'Buku dikembalikan dalam kondisi rusak berat.', NOW(), NOW());
    ELSEIF p_kondisi = 'Hilang' THEN
        INSERT INTO denda
            (id_pengembalian, id_user, jenis_denda, jumlah_denda, status_bayar, keterangan, dibuat_pada, diubah_pada)
        VALUES
            (p_id_pengembalian, p_id_user, 'Hilang', v_denda_hilang,
             'Belum Dibayar', 'Buku dilaporkan hilang.', NOW(), NOW());
    END IF;

    -- 4) Perbarui eksemplar (harus sedang 'Dipinjam', jika tidak seluruhnya dibatalkan)
    SET v_status_baru = CASE p_kondisi
                            WHEN 'Rusak Berat' THEN 'Dalam Perbaikan'
                            WHEN 'Hilang'      THEN 'Hilang'
                            ELSE 'Tersedia'
                        END;

    UPDATE eksemplar
       SET status = v_status_baru, kondisi = p_kondisi, diubah_pada = NOW()
     WHERE id_eksemplar = v_id_eksemplar AND status = 'Dipinjam';

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Eksemplar tidak berstatus Dipinjam; pengembalian dibatalkan.';
    END IF;

    SELECT COALESCE(SUM(jumlah_denda), 0) INTO p_total_denda
      FROM denda WHERE id_pengembalian = p_id_pengembalian;

    COMMIT;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ubah_status_denda` (IN `p_id_denda` BIGINT, IN `p_id_user` BIGINT, IN `p_status_baru` VARCHAR(20), IN `p_tanggal_bayar` DATE)   BEGIN
    DECLARE v_id BIGINT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_id = NULL;

    IF p_status_baru IS NULL OR p_status_baru NOT IN ('Belum Dibayar', 'Dibayar') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Status pembayaran tidak valid.';
    END IF;

    START TRANSACTION;

    SELECT id_denda INTO v_id
      FROM denda
     WHERE id_denda = p_id_denda
     FOR UPDATE;

    IF v_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Denda tidak ditemukan.';
    END IF;

    IF p_status_baru = 'Dibayar' THEN
        UPDATE denda
           SET status_bayar = 'Dibayar',
               tanggal_bayar = IFNULL(p_tanggal_bayar, CURDATE()),
               id_user = p_id_user,
               diubah_pada = NOW()
         WHERE id_denda = p_id_denda;
    ELSE
        UPDATE denda
           SET status_bayar = 'Belum Dibayar',
               tanggal_bayar = NULL,
               id_user = NULL,
               diubah_pada = NOW()
         WHERE id_denda = p_id_denda;
    END IF;

    COMMIT;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `anggota`
--

CREATE TABLE `anggota` (
  `id_anggota` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL,
  `kode_anggota` varchar(20) NOT NULL,
  `nis` varchar(20) NOT NULL,
  `nama` varchar(120) NOT NULL,
  `jenis_kelamin` enum('Laki-laki','Perempuan') NOT NULL,
  `alamat` text DEFAULT NULL,
  `foto_kartu` varchar(255) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `anggota`
--

INSERT INTO `anggota` (`id_anggota`, `id_user`, `kode_anggota`, `nis`, `nama`, `jenis_kelamin`, `alamat`, `foto_kartu`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 5, 'AGT-0001', '26000001', 'Alya Putri Maharani', 'Perempuan', 'Jl. Berdikari, Payo Selincah', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:59'),
(2, 6, 'AGT-0002', '26000002', 'Bagas Pratama', 'Laki-laki', 'Jl. Sunan Giri, Simpang III Sipin', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:59'),
(3, 7, 'AGT-0003', '26000003', 'Citra Lestari', 'Perempuan', 'Jl. Kol. Amir Hamzah, Selamat', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:59'),
(4, NULL, 'AGT-0004', '26000004', 'Dimas Saputra', 'Laki-laki', 'Jl. Pangeran Hidayat, Paal Lima', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(5, NULL, 'AGT-0005', '26000005', 'Elsa Nuraini', 'Perempuan', 'Jl. Lingkar Barat, Kenali Besar', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(6, NULL, 'AGT-0006', '26000006', 'Farhan Maulana', 'Laki-laki', 'Jl. Patimura, Beliung', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(7, NULL, 'AGT-0007', '26000007', 'Gita Savitri', 'Perempuan', 'Jl. Depati Parbo, Bagan Pete', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(8, NULL, 'AGT-0008', '26000008', 'Hanif Ramadhan', 'Laki-laki', 'Jl. Kapt. Pattimura, Mayang Mangurai', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(9, NULL, 'AGT-0009', '26000009', 'Intan Permata Sari', 'Perempuan', 'Jl. HOS Cokroaminoto, Suka Karya', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(10, NULL, 'AGT-0010', '26000010', 'Jovan Alfarizi', 'Laki-laki', 'Jl. Abdul Rahman Saleh, Legok', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(11, NULL, 'AGT-0011', '26000011', 'Kezia Anindita', 'Perempuan', 'Jl. Sunan Ampel, Murni', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(12, NULL, 'AGT-0012', '26000012', 'Luthfi Hakim', 'Laki-laki', 'Jl. A. Thalib, Telanaipura', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(13, NULL, 'AGT-0013', '26000013', 'Maya Salsabila', 'Perempuan', 'Jl. Piere Tendean, Telanaipura', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(14, NULL, 'AGT-0014', '26000014', 'Naufal Rizki', 'Laki-laki', 'Jl. Dr. Sumbiyono, Jelutung', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(15, NULL, 'AGT-0015', '26000015', 'Olivia Cahyani', 'Perempuan', 'Jl. Hayam Wuruk, Jelutung', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(16, NULL, 'AGT-0016', '26000016', 'Pandu Prakoso', 'Laki-laki', 'Jl. Gajah Mada, Jelutung', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(17, NULL, 'AGT-0017', '26000017', 'Qonita Azzahra', 'Perempuan', 'Jl. Amangkurat, Tanjung Pinang', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(18, NULL, 'AGT-0018', '26000018', 'Rafi Akbar', 'Laki-laki', 'Jl. Raden Mattaher, Sulanjana', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(19, NULL, 'AGT-0019', '26000019', 'Salma Nabila', 'Perempuan', 'Jl. Slamet Riyadi, Solok Sipin', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(20, NULL, 'AGT-0020', '26000020', 'Tegar Aditya', 'Laki-laki', 'Jl. Sumantri Brojonegoro, Sungai Putri', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(21, NULL, 'AGT-0021', '26000021', 'Ulfah Khairunnisa', 'Perempuan', 'Jl. Prof. Dr. M. Yamin, Payo Lebar', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(22, NULL, 'AGT-0022', '26000022', 'Vino Kurniawan', 'Laki-laki', 'Jl. Sultan Thaha, Pasar Jambi', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(23, NULL, 'AGT-0023', '26000023', 'Wulan Anggraini', 'Perempuan', 'Jl. Dr. Sutomo, Pasar Jambi', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(24, NULL, 'AGT-0024', '26000024', 'Xavier Pramana', 'Laki-laki', 'Jl. Orang Kayo Pingai, Talang Banjar', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(25, NULL, 'AGT-0025', '26000025', 'Yasmin Aulia', 'Perempuan', 'Jl. Raden Fatah, Seberang Kota', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(26, NULL, 'AGT-0026', '26000026', 'Zaki Fadillah', 'Laki-laki', 'Jl. KH. Ibrahim, Olak Kemang', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(27, NULL, 'AGT-0027', '26000027', 'Anisa Rahmadani', 'Perempuan', 'Jl. Guru Muchtar, Tanjung Johor', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(28, NULL, 'AGT-0028', '26000028', 'Bima Setyawan', 'Laki-laki', 'Jl. Sunan Bonang, Tahtul Yaman', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(29, NULL, 'AGT-0029', '26000029', 'Caca Amelia', 'Perempuan', 'Jl. Sultan Syahril, Talang Bakung', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(30, NULL, 'AGT-0030', '26000030', 'Daffa Alamsyah', 'Laki-laki', 'Jl. Lingkar Selatan, Paal Merah', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(31, NULL, 'AGT-0031', '26000031', 'Erina Putri', 'Perempuan', 'Jl. Soekarno Hatta, Pasir Putih', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(32, NULL, 'AGT-0032', '26000032', 'Fikri Hidayat', 'Laki-laki', 'Jl. Karya Bakti, Wijaya Pura', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(33, NULL, 'AGT-0033', '26000033', 'Ghina Azzahra', 'Perempuan', 'Jl. Adityawarman, Thehok', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(34, NULL, 'AGT-0034', '26000034', 'Hafiz Alamsyah', 'Laki-laki', 'Jl. Slamet Riyadi, Rajawali', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(35, NULL, 'AGT-0035', '26000035', 'Ira Melati', 'Perempuan', 'Jl. R. Wijaya, Pakuan Baru', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(36, NULL, 'AGT-0036', '26000036', 'Jihan Kamilah', 'Perempuan', 'Jl. Basuki Rahmat, Paal Lima', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(37, NULL, 'AGT-0037', '26000037', 'Kevin Maulana', 'Laki-laki', 'Jl. Sunan Kalijaga, Rawa Sari', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(38, NULL, 'AGT-0038', '26000038', 'Lina Oktaviani', 'Perempuan', 'Jl. Ismail Malik, Kenali Asam', NULL, '2026-12-04 14:20:58', '2026-12-04 14:20:58');

-- --------------------------------------------------------

--
-- Struktur dari tabel `aturan_sirkulasi`
--

CREATE TABLE `aturan_sirkulasi` (
  `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL,
  `nama_aturan` varchar(100) NOT NULL,
  `masa_pinjam_hari` smallint(5) UNSIGNED NOT NULL DEFAULT 7,
  `hari_toleransi` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `maks_buku_pinjam` smallint(5) UNSIGNED NOT NULL DEFAULT 3,
  `tarif_denda_per_hari` int(10) UNSIGNED NOT NULL DEFAULT 1000,
  `denda_maksimal` int(10) UNSIGNED NOT NULL DEFAULT 50000,
  `denda_rusak` int(10) UNSIGNED NOT NULL DEFAULT 25000,
  `denda_hilang` int(10) UNSIGNED NOT NULL DEFAULT 75000,
  `aktif` tinyint(1) NOT NULL DEFAULT 1,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ;

--
-- Dumping data untuk tabel `aturan_sirkulasi`
--

INSERT INTO `aturan_sirkulasi` (`id_aturan_sirkulasi`, `id_user`, `nama_aturan`, `masa_pinjam_hari`, `hari_toleransi`, `maks_buku_pinjam`, `tarif_denda_per_hari`, `denda_maksimal`, `denda_rusak`, `denda_hilang`, `aktif`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 2, 'Aturan Standar Siswa', 7, 0, 3, 2000, 50000, 25000, 75000, 1, '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `audit_log`
--

CREATE TABLE `audit_log` (
  `id_audit_log` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL,
  `aksi` varchar(30) NOT NULL,
  `nama_tabel` varchar(60) DEFAULT NULL,
  `id_data` varchar(40) DEFAULT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `buku`
--

CREATE TABLE `buku` (
  `id_buku` bigint(20) UNSIGNED NOT NULL,
  `id_kategori` bigint(20) UNSIGNED NOT NULL,
  `id_penerbit` bigint(20) UNSIGNED NOT NULL,
  `id_jenis_koleksi` bigint(20) UNSIGNED NOT NULL,
  `judul` varchar(255) NOT NULL,
  `isbn` varchar(20) DEFAULT NULL,
  `nomor_panggil` varchar(40) DEFAULT NULL,
  `tahun_terbit` smallint(5) UNSIGNED DEFAULT NULL,
  `jumlah_halaman` smallint(5) UNSIGNED DEFAULT NULL,
  `bahasa` varchar(40) NOT NULL DEFAULT 'Indonesia',
  `cover` varchar(500) DEFAULT NULL,
  `sinopsis` text DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ;

--
-- Dumping data untuk tabel `buku`
--

INSERT INTO `buku` (`id_buku`, `id_kategori`, `id_penerbit`, `id_jenis_koleksi`, `judul`, `isbn`, `nomor_panggil`, `tahun_terbit`, `jumlah_halaman`, `bahasa`, `cover`, `sinopsis`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 1, 1, 'Matematika Edisi Revisi SMA/MA/SMK/MAK Kelas X', NULL, '510 TIM', 2023, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Matematika_BS_KLS_X_Rev_Cover.png', 'Buku teks Matematika kelas X yang menyajikan materi dan aktivitas pembelajaran sesuai Kurikulum Merdeka untuk mengembangkan kemampuan bernalar dan memecahkan masalah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(2, 2, 3, 4, 'Panduan Guru Bahasa Indonesia Edisi Revisi SMA/MA/SMK/MAK Kelas X', NULL, '410 TIM', 2023, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Bahasa_Indonesia_BG_KLS_X_Rev_Cover.png', 'Panduan bagi guru untuk melaksanakan pembelajaran Bahasa Indonesia kelas X sesuai Capaian Pembelajaran Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 7, 2, 1, 'Informatika SMA Kelas X', NULL, '004 TIM', 2021, NULL, 'Indonesia', 'https://penerbitlitnus.co.id/wp-content/uploads/2025/07/Informatika-BS-KLS-X-Cover.png', 'Membahas berpikir komputasional, teknologi informasi, sistem komputer, jaringan, analisis data, algoritma, dan dampak sosial informatika.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 4, 1, 1, 'IPA Fisika untuk SMA/MA Kelas X', NULL, '530 NIK', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSYgJzzBI4Zog0X27UziEbvpI01hpnteatP1zBxOhemGznyR_wl50HtS4c&s=10', 'Menyajikan materi Fisika kelas X untuk membantu siswa memahami konsep, melakukan kegiatan, dan menerapkan fisika dalam kehidupan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(5, 5, 1, 1, 'IPA Kimia untuk SMA/MA Kelas X', NULL, '540 UNG', 2022, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045400760.png', 'Membantu siswa memahami konsep Kimia secara mendalam melalui materi esensial, kegiatan, dan soal sesuai Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 6, 1, 1, 'IPA Biologi untuk SMA/MA Kelas X', NULL, '570 IRN', 2023, NULL, 'Indonesia', 'https://www2.erlangga.co.id/images/2023/IPA%20Biologi%20Kelas%2010.png', 'Menyajikan materi Biologi kelas X dengan kegiatan dan soal untuk memahami konsep kehidupan serta penerapannya.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(7, 8, 1, 1, 'IPS Sejarah untuk SMA/MA Kelas X', NULL, '900 RAT', 2023, NULL, 'Indonesia', 'https://www2.erlangga.co.id/images/2023/IPS%20Sejarah%20SMA%20Kelas%2010.png', 'Membahas materi sejarah untuk menumbuhkan pemahaman dan kesadaran mengenai perkembangan masyarakat dan keindonesiaan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(8, 9, 1, 1, 'IPS Geografi untuk SMA/MA Kelas X', NULL, '910 YAS', 2022, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0049000350.png', 'Membantu siswa memahami konsep dan fenomena geografi melalui materi esensial, kegiatan, dan evaluasi sesuai Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(9, 10, 1, 1, 'IPS Ekonomi untuk SMA/MA Kelas X', NULL, '330 ALA', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043300160.png', 'Membahas konsep ekonomi melalui materi esensial, kegiatan, contoh, dan soal untuk mencapai tujuan pembelajaran Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(10, 11, 1, 1, 'IPS Sosiologi 1 untuk SMA/MA Kelas X', NULL, '300 KUN', 2022, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043010150.png', 'Disusun untuk membantu peserta didik memahami Sosiologi secara mendalam melalui materi esensial, kegiatan, dan soal sesuai Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(11, 1, 1, 1, 'Matematika 2 untuk SMA/MA Kelas XI', NULL, '510 BKN', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045101300.png', 'Menyajikan materi Matematika kelas XI secara mendalam melalui konsep, aktivitas, pendalaman, rangkuman, refleksi, dan evaluasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(12, 2, 1, 1, 'Kompeten Berbahasa Indonesia 2 untuk SMA/MA Kelas XI', NULL, '410 TIM', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0044900290.png', 'Mengembangkan kompetensi literasi dan keterampilan menyimak, membaca, memirsa, berbicara, mempresentasikan, dan menulis.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(13, 3, 1, 1, 'Pathway to English 2 for SMA/MA Grade XI', NULL, '420 THM', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0044200460.png', 'Mengembangkan kemampuan Bahasa Inggris melalui beragam aktivitas, teks, komunikasi, dan pembelajaran lintas mata pelajaran.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(14, 4, 1, 1, 'Fisika untuk SMA/MA Kelas XI', NULL, '530 NIK', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045300920.png', 'Menyajikan materi Fisika kelas XI dengan kegiatan, konsep, soal, dan evaluasi untuk memperdalam pemahaman peserta didik.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(15, 5, 1, 1, 'Kimia untuk SMA/MA Kelas XI', NULL, '540 UNG', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045400770.png', 'Menyajikan materi esensial Kimia kelas XI, kegiatan praktikum, contoh soal, rangkuman, refleksi, dan evaluasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(16, 6, 1, 1, 'Biologi untuk SMA/MA Kelas XI', NULL, '570 IRN', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C00457005101.png', 'Membahas materi Biologi kelas XI melalui konsep, kegiatan, evaluasi, dan penguatan Profil Pelajar Pancasila.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(17, 8, 1, 1, 'Sejarah untuk SMA/MA Kelas XI', NULL, '900 RAT', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0049070270.png', 'Menyajikan materi sejarah kelas XI untuk memperkuat pemahaman dan kesadaran sejarah melalui kegiatan dan keterampilan proses sejarah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(18, 9, 1, 1, 'Geografi untuk SMA/MA Kelas XI', NULL, '910 YAS', 2025, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C00490006401.png', 'Membahas geografi kelas XI melalui materi esensial, kegiatan, contoh, evaluasi, dan aktivitas yang mendukung pemahaman fenomena wilayah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(19, 10, 1, 1, 'Ekonomi untuk SMA/MA Kelas XI', NULL, '330 ALA', 2025, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043300530.png', 'Menyajikan materi Ekonomi kelas XI untuk memahami konsep dan persoalan ekonomi melalui kegiatan dan evaluasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(20, 11, 1, 1, 'Sosiologi untuk SMA/MA Kelas XI Kelompok Mata Pelajaran Pilihan', NULL, '300 KUN', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043010520.png', 'Membantu peserta didik memahami ilmu Sosiologi secara lebih mendalam melalui konsep, kegiatan, contoh, evaluasi, dan proyek.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(21, 1, 1, 1, 'Matematika 3 untuk SMA/MA Kelas XII', NULL, '510 IMA', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045101420.png', 'Menyajikan materi Matematika kelas XII secara mendalam melalui aktivitas, pendalaman, rangkuman, refleksi, dan evaluasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(22, 2, 1, 1, 'Kompeten Berbahasa Indonesia 3 untuk SMA/MA Kelas XII', NULL, '410 TIM', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0044900300.png', 'Mengembangkan kompetensi literasi melalui keterampilan menyimak, membaca, memirsa, berbicara, mempresentasikan, dan menulis serta berbagai teks multimodal.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(23, 3, 1, 1, 'Pathway to English Tingkat Lanjut SMA/MA Grade XII', NULL, '420 THM', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0044200590.png', 'Mengembangkan pengalaman belajar Bahasa Inggris melalui berbagai teks, aktivitas lintas kurikulum, komunikasi, dan project-based learning.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(24, 4, 1, 1, 'Fisika untuk SMA/MA Kelas XII Kelompok Mata Pelajaran Pilihan', NULL, '530 NIK', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045301020.png', 'Membantu siswa memahami Fisika secara mendalam melalui materi esensial, kegiatan, konsep, dan evaluasi sesuai Kurikulum Merdeka.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(25, 5, 1, 1, 'Kimia untuk SMA/MA Kelas XII', NULL, '540 UNG', 2024, NULL, 'Indonesia', 'https://www2.erlangga.co.id/images/2023/Kimia%20SMA%20Kelas%2012.png', 'Menyajikan materi Kimia kelas XII dengan konsep, kegiatan, praktikum, rangkuman, refleksi, dan evaluasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(26, 6, 1, 1, 'Biologi untuk SMA/MA Kelas XII', NULL, '570 IRN', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0045700560.png', 'Menyajikan materi Biologi kelas XII melalui konsep, kegiatan, soal, evaluasi, dan penguatan Profil Pelajar Pancasila.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(27, 8, 1, 1, 'Sejarah untuk SMA/MA Kelas XII', NULL, '900 RAT', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0049070280.png', 'Membantu peserta didik menumbuhkan pemahaman dan kesadaran mengenai keindonesiaan melalui kegiatan dan keterampilan proses sejarah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(28, 9, 1, 1, 'Geografi untuk SMA/MA Kelas XII', NULL, '910 YAS', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0049000430.png', 'Menyajikan materi Geografi kelas XII melalui konsep, kegiatan, evaluasi, dan pembelajaran yang mengembangkan pemahaman fenomena wilayah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(29, 10, 1, 1, 'Ekonomi untuk SMA/MA Kelas XII Kelompok Mata Pelajaran Pilihan', NULL, '330 ALA', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043300400.png', 'Membahas ilmu ekonomi secara lebih mendalam melalui materi esensial, kegiatan, contoh soal, evaluasi, AKM, praprojek, dan refleksi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(30, 11, 1, 1, 'Sosiologi untuk SMA/MA Kelas XII Kelompok Mata Pelajaran Pilihan', NULL, '300 KUN', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/PDF004-301-053-0.png', 'Membahas Sosiologi kelas XII melalui konsep, kegiatan, contoh, evaluasi, AKM, praprojek, dan refleksi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(31, 12, 1, 1, 'Pendidikan Pancasila 1 untuk SMA/MA Kelas X', NULL, '320 YUY', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043230420.png', 'Membahas nilai dan penerapan Pancasila serta kehidupan berbangsa dan bernegara melalui materi dan aktivitas pembelajaran.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(32, 13, 1, 1, 'Pendidikan Agama Islam dan Budi Pekerti untuk SMA Kelas X', NULL, '297 SAD', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0042970440.png', 'Membahas ajaran Islam dan pembentukan budi pekerti melalui materi keagamaan serta penerapannya dalam kehidupan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(33, 19, 1, 1, 'PJOK Pendidikan Jasmani, Olahraga, dan Kesehatan untuk SMA/MA Kelas X', NULL, '796 MUH', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTFb6F4z_TstKbISkUCf-FRSzKZap05CMsITBdMNJwbvg&s=10', 'Membahas pendidikan jasmani, olahraga, dan kesehatan melalui aktivitas fisik serta pembentukan kebugaran dan pola hidup sehat.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(34, 20, 1, 1, 'Seni Rupa 1 untuk SMA/MA Kelas X', NULL, '700 SUG', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047400040.png', 'Menyajikan materi Seni Rupa kelas X melalui konsep, aktivitas berkarya, apresiasi, dan evaluasi pembelajaran.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(35, 21, 1, 1, 'Seni Musik untuk SMA/MA Kelas X', NULL, '780 TAP', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000280.png', 'Membahas apresiasi, praktik, dan pengembangan karya musik melalui kegiatan pembelajaran Seni Musik kelas X.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(36, 22, 1, 1, 'Seni Tari untuk SMA/MA Kelas X', NULL, '793.3 PRO', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSZx6p1tV0KxGncme-1Uh4fQiel2zQNSVmPFyhTeGdl1tUrZXtlHujcPow&s=10', 'Membahas konsep, apresiasi, eksplorasi, praktik, dan penciptaan karya tari sesuai pembelajaran Seni Tari kelas X.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(37, 23, 1, 1, 'Seni Teater untuk SMA/MA Kelas X', NULL, '792 SAP', 2023, NULL, 'Indonesia', 'https://www2.erlangga.co.id/images/2023/CVR%20Seni%20Teater%20X%20SMA%20KM.jpg', 'Mengenalkan seni teater melalui olah tubuh, vokal, pemeranan, proses kreatif, pementasan, dan apresiasi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(38, 24, 1, 1, 'Prakarya & Kewirausahaan untuk SMA/MA Kelas X', NULL, '658.11 HAF', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000400.png', 'Mengembangkan keterampilan berkarya sekaligus mengenalkan proses produksi, kreativitas, dan kewirausahaan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(39, 14, 2, 1, 'Pendidikan Agama Kristen dan Budi Pekerti Mengutamakan Pembangunan Karakter Kristiani dalam Bingkai Moderasi Beragama SMA/SMK Kelas X', NULL, '230 PDT', 2023, NULL, 'Indonesia', 'https://cdn.gramedia.com/uploads/picture_meta/2023/4/11/jfttci3jmsttywaoyasmry.jpg', 'Membahas Pendidikan Agama Kristen dan pembentukan karakter Kristiani dalam konteks moderasi beragama bagi siswa SMA/SMK kelas X.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(40, 15, 5, 1, 'Pendidikan Agama Katolik dan Budi Pekerti SMA Kelas X', NULL, '282 TID', 2023, NULL, 'Indonesia', 'https://binamediaperintis.com/wp-content/uploads/2023/02/PAK-SMA-10-Merdeka-dpn.jpg', 'Membahas ajaran dan nilai iman Katolik serta penerapannya dalam kehidupan peserta didik.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(41, 16, 3, 1, 'Pendidikan Agama Hindu dan Budi Pekerti SMA/SMK Kelas X', NULL, '294.5 TIM', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Hindu-BS-KLS-X-Cover.png', 'Membahas nilai-nilai agama Hindu dan budi pekerti untuk membentuk peserta didik yang berkarakter dan berlandaskan nilai Pancasila.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(42, 17, 3, 1, 'Pendidikan Agama Buddha dan Budi Pekerti SMA/SMK Kelas X', NULL, '294.3 KUN', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Buddha-BS-KLS-X-Cover.png', 'Membentuk peserta didik melalui nilai agama Buddha yang terintegrasi dengan moralitas, meditasi, kebijaksanaan, dan nilai Pancasila.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(43, 18, 3, 1, 'Pendidikan Agama Khonghucu dan Budi Pekerti SMA/SMK Kelas X', NULL, '299.512 GUN', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Khonghucu-BS-KLS-X-Cover.png', 'Buku teks pembelajaran Pendidikan Agama Khonghucu dan Budi Pekerti bagi siswa SMA/SMK kelas X.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(44, 12, 1, 1, 'Pendidikan Pancasila 2 untuk SMA/MA Kelas XI', NULL, '320 YUY', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0043230440.png', 'Membahas Pendidikan Pancasila kelas XI melalui materi dan kegiatan yang mengembangkan pemahaman nilai kebangsaan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(45, 13, 1, 1, 'Pendidikan Agama Islam dan Budi Pekerti untuk SMA Kelas XI', NULL, '297 SAD', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0042970450.png', 'Membahas ajaran Islam dan budi pekerti untuk memperkuat pemahaman keagamaan dan penerapannya dalam kehidupan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(46, 19, 1, 1, 'PJOK Pendidikan Jasmani, Olahraga, dan Kesehatan untuk SMA/MA Kelas XI', NULL, '796 SRI', 2023, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0046130220.png', 'Membahas pendidikan jasmani, olahraga, dan kesehatan melalui aktivitas fisik, keterampilan gerak, kebugaran, dan kesehatan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(47, 20, 1, 1, 'Seni Rupa 2 untuk SMA/MA Kelas XI Edisi Revisi', NULL, '700 SUG', 2025, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C00474001201.png', 'Menyajikan materi Seni Rupa kelas XI melalui konsep, kegiatan, contoh, evaluasi, proyek, dan refleksi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(48, 21, 1, 1, 'Seni Musik 2 untuk SMA/MA Kelas XI', NULL, '780 TAP', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQp5Hwjoj1Kl0JgSKao-pvsZWdmKH7VEt8eR_mwmfUUe5TzmfZHdiY3kFw&s=10', 'Membahas apresiasi, praktik, dan pengembangan karya musik untuk peserta didik kelas XI.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(49, 22, 1, 1, 'Seni Tari 2 untuk SMA/MAK Kelas XI Edisi Revisi', NULL, '793.3 DED', 2026, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000550.png', 'Membahas seni tari secara lebih mendalam melalui tujuan pembelajaran, kegiatan, contoh, evaluasi, projek, dan refleksi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(50, 23, 1, 1, 'Seni Teater untuk SMA/MA Kelas XI', NULL, '792 TSA', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcStN7M7V5YGs6grEYa8bEcGQ-7MtvvT-l2Q7UgEbcmU318m-mh145Oa_Vzr&s=10', 'Membahas seni teater kelas XI melalui praktik, proses kreatif, pementasan, apresiasi, dan kegiatan pembelajaran.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(51, 24, 1, 1, 'Prakarya & Kewirausahaan untuk SMA/MA Kelas XI', NULL, '658.11 HAF', 2023, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRLfdAwrNSalHtZJ3_copgthDbaRhHDF0u3mc_wpi2ctX6RmiZtpCjeBBLR&s=10', 'Mengembangkan keterampilan berkarya, kreativitas, produksi, dan kewirausahaan melalui kegiatan pembelajaran kelas XI.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(52, 14, 3, 4, 'Buku Panduan Guru Pendidikan Agama Kristen dan Budi Pekerti SMA/SMK Kelas XI', NULL, '230 TIM', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Kristen-BG-KLS-XI-cover.png', 'Panduan guru untuk melaksanakan pembelajaran Pendidikan Agama Kristen dan Budi Pekerti kelas XI.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(53, 15, 3, 1, 'Pendidikan Agama Katolik dan Budi Pekerti SMA/SMK Kelas XI', NULL, '282 TIM', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Katolik-BS-KLS-XI-cover.png', 'Buku teks Pendidikan Agama Katolik dan Budi Pekerti untuk pembelajaran siswa SMA/SMK kelas XI.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(54, 16, 3, 1, 'Pendidikan Agama Hindu dan Budi Pekerti SMA/SMK Kelas XI', NULL, '294.5 TIM', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/thumbnail/Cover_Kelas_XI_Hindu_BS.png', 'Membahas ajaran, nilai, dan budi pekerti Hindu untuk mendukung pembentukan karakter siswa kelas XI.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(55, 17, 3, 1, 'Pendidikan Agama Buddha dan Budi Pekerti SMA/SMK Kelas XI', NULL, '294.3 TIM', 2021, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQQK5PolrMhUp7Lng98I4td24MaklkjYq99q2C07e6qoQ&s=10', 'Membahas nilai dan ajaran Buddha serta pembentukan sikap dan karakter siswa kelas XI.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(56, 18, 3, 1, 'Pendidikan Agama Khonghucu dan Budi Pekerti SMA/SMK Kelas XI', NULL, '299.512 TIM', 2021, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Khonghucu-BS-KLS-XI-cover.png', 'Membahas ajaran Khonghucu, kebajikan, dan budi pekerti dalam kehidupan siswa kelas XI.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(57, 12, 1, 1, 'Pendidikan Pancasila untuk SMA/MA Kelas XII', NULL, '320 YUY', 2024, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTcGj_pHz3Xzt6GQi5kjwWwbzCo6BJJoOHS_m8U_ct78A&s=10', 'Membahas Pendidikan Pancasila kelas XII melalui materi dan kegiatan yang mengembangkan pemahaman kebangsaan.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(58, 13, 1, 1, 'Pendidikan Agama Islam dan Budi Pekerti untuk SMA Kelas XII', NULL, '297 SAD', 2024, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTq8fUAuf0_Ity46cqxbTNGDBOoHLQp-qlQng5LVbfWtQ&s=10', 'Membahas ajaran Islam dan budi pekerti untuk memperkuat pemahaman agama serta penerapannya dalam kehidupan.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(59, 19, 1, 1, 'PJOK Pendidikan Jasmani, Olahraga, dan Kesehatan untuk SMA/MA Kelas XII', NULL, '796 SRI', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0046130230.png', 'Membahas pendidikan jasmani, olahraga, dan kesehatan melalui aktivitas fisik, keterampilan, kebugaran, dan pola hidup sehat.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(60, 20, 1, 1, 'Seni Rupa untuk SMA/MA Kelas XII', NULL, '700 SUG', 2024, NULL, 'Indonesia', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTOs1ZKaRShNCv0KheAg5EpDj2KIN71Y3Xa8VylZI5ECTkM4LUKLV2UuMNa&s=10', 'Membahas seni rupa kelas XII melalui kegiatan berkarya, apresiasi, pengembangan ide, dan evaluasi.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(61, 21, 1, 1, 'Seni Musik untuk SMA/MA Kelas XII', NULL, '780 TAP', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000360.png', 'Membahas seni musik kelas XII melalui apresiasi, praktik, pengembangan karya, dan kegiatan pembelajaran.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(62, 22, 1, 1, 'Seni Tari untuk SMA/MA Kelas XII', NULL, '793.3 DED', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000560.png', 'Membahas seni tari kelas XII melalui konsep, praktik, projek, apresiasi, dan refleksi.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(63, 23, 1, 1, 'Seni Teater untuk SMA/MA Kelas XII', NULL, '792 TSA', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047900080.png', 'Membahas seni teater kelas XII melalui proses kreatif, pemeranan, pementasan, apresiasi, dan projek.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(64, 24, 1, 1, 'Prakarya & Kewirausahaan untuk SMA/MA Kelas XII', NULL, '658.11 HAF', 2024, NULL, 'Indonesia', 'https://ebook.erlanggaonline.co.id/cover/C0047000440.png', 'Mengembangkan keterampilan berkarya, produksi, kreativitas, dan kewirausahaan melalui kegiatan pembelajaran kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(65, 14, 4, 1, 'Pendidikan Agama Kristen dan Budi Pekerti SMA/SMK Kelas XII', NULL, '230 TIM', 2022, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Kristen-BS-KLS-XII-Cover.png', 'Membahas Pendidikan Agama Kristen dan Budi Pekerti untuk membentuk karakter, iman, dan kehidupan bersama pada kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(66, 15, 4, 1, 'Pendidikan Agama Katolik dan Budi Pekerti SMA/SMK Kelas XII', NULL, '282 TIM', 2022, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Katolik_BS_KLS_XII_Cover.png', 'Membahas ajaran dan nilai iman Katolik serta penerapannya dalam kehidupan siswa SMA/SMK kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(67, 16, 4, 4, 'Buku Panduan Guru Pendidikan Agama Hindu dan Budi Pekerti SMA/SMK Kelas XII', NULL, '294.5 TIM', 2022, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Hindu-BG-KLS-XII-Cover.png', 'Panduan guru untuk melaksanakan pembelajaran Pendidikan Agama Hindu dan Budi Pekerti kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(68, 17, 4, 1, 'Pendidikan Agama Buddha dan Budi Pekerti SMA/SMK Kelas XII', NULL, '294.3 TIM', 2022, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Buddha_BS_KLS_XII_Cover.png', 'Membahas ajaran Buddha, moralitas, kebijaksanaan, dan pembentukan karakter siswa kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(69, 18, 4, 1, 'Pendidikan Agama Khonghucu dan Budi Pekerti SMA/SMK Kelas XII', NULL, '299.512 TIM', 2022, NULL, 'Indonesia', 'https://static-sc.cloudapp.web.id/content/image/coverteks/coverkurikulum21/Khonghucu-BS-KLS-XII-Cover.png', 'Membahas ajaran, kebajikan, dan budi pekerti Khonghucu dalam kehidupan siswa SMA/SMK kelas XII.', '2026-12-04 14:20:58', '2026-12-04 14:20:58');

-- --------------------------------------------------------

--
-- Struktur dari tabel `buku_pengarang`
--

CREATE TABLE `buku_pengarang` (
  `id_buku` bigint(20) UNSIGNED NOT NULL,
  `id_pengarang` bigint(20) UNSIGNED NOT NULL,
  `urutan` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `buku_pengarang`
--

INSERT INTO `buku_pengarang` (`id_buku`, `id_pengarang`, `urutan`) VALUES
(1, 1, 1),
(2, 1, 1),
(3, 1, 1),
(4, 2, 1),
(5, 3, 1),
(6, 4, 1),
(6, 5, 2),
(7, 6, 1),
(7, 7, 2),
(8, 8, 1),
(9, 9, 1),
(9, 10, 2),
(10, 11, 1),
(10, 12, 2),
(10, 13, 3),
(11, 14, 1),
(12, 15, 1),
(13, 16, 1),
(13, 17, 2),
(14, 2, 1),
(15, 3, 1),
(16, 4, 1),
(16, 5, 2),
(17, 6, 1),
(17, 7, 2),
(18, 8, 1),
(19, 9, 1),
(19, 10, 2),
(20, 11, 1),
(20, 12, 2),
(20, 13, 3),
(21, 14, 2),
(21, 18, 1),
(22, 15, 1),
(23, 16, 1),
(23, 17, 2),
(24, 2, 1),
(25, 3, 1),
(26, 4, 1),
(26, 5, 2),
(27, 6, 1),
(27, 7, 2),
(28, 8, 1),
(29, 9, 1),
(29, 10, 2),
(30, 11, 1),
(30, 12, 2),
(30, 13, 3),
(31, 19, 1),
(32, 20, 1),
(33, 21, 1),
(34, 22, 1),
(34, 23, 2),
(35, 24, 1),
(35, 25, 2),
(36, 22, 2),
(36, 26, 1),
(37, 27, 1),
(37, 28, 2),
(38, 29, 1),
(38, 30, 2),
(39, 31, 1),
(39, 32, 2),
(39, 33, 3),
(40, 34, 1),
(41, 1, 1),
(42, 35, 1),
(42, 36, 2),
(43, 37, 1),
(43, 38, 2),
(44, 19, 1),
(45, 20, 1),
(46, 39, 1),
(47, 22, 1),
(47, 23, 2),
(48, 24, 1),
(48, 25, 2),
(49, 40, 1),
(49, 41, 2),
(49, 42, 3),
(50, 28, 2),
(50, 43, 1),
(51, 29, 1),
(51, 30, 2),
(52, 1, 1),
(53, 1, 1),
(54, 1, 1),
(55, 1, 1),
(56, 1, 1),
(57, 19, 1),
(58, 20, 1),
(59, 39, 1),
(60, 22, 1),
(60, 23, 2),
(61, 24, 1),
(61, 25, 2),
(62, 40, 1),
(62, 41, 2),
(62, 42, 3),
(63, 28, 2),
(63, 43, 1),
(64, 29, 1),
(64, 30, 2),
(65, 1, 1),
(66, 1, 1),
(67, 1, 1),
(68, 1, 1),
(69, 1, 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `denda`
--

CREATE TABLE `denda` (
  `id_denda` bigint(20) UNSIGNED NOT NULL,
  `id_pengembalian` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL,
  `jenis_denda` enum('Terlambat','Rusak','Hilang') NOT NULL,
  `jumlah_denda` int(10) UNSIGNED NOT NULL,
  `status_bayar` enum('Belum Dibayar','Dibayar') NOT NULL DEFAULT 'Belum Dibayar',
  `tanggal_bayar` date DEFAULT NULL,
  `keterangan` varchar(255) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ;

--
-- Dumping data untuk tabel `denda`
--

INSERT INTO `denda` (`id_denda`, `id_pengembalian`, `id_user`, `jenis_denda`, `jumlah_denda`, `status_bayar`, `tanggal_bayar`, `keterangan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 2, 'Terlambat', 4000, 'Dibayar', '2026-12-01', 'Terlambat 2 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(2, 2, NULL, 'Terlambat', 6000, 'Belum Dibayar', NULL, 'Terlambat 3 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(3, 3, NULL, 'Terlambat', 8000, 'Belum Dibayar', NULL, 'Terlambat 4 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(4, 4, 2, 'Terlambat', 10000, 'Dibayar', '2026-12-04', 'Terlambat 5 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(5, 5, NULL, 'Terlambat', 4000, 'Belum Dibayar', NULL, 'Terlambat 2 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(6, 6, NULL, 'Terlambat', 6000, 'Belum Dibayar', NULL, 'Terlambat 3 hari.', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(7, 7, 2, 'Terlambat', 8000, 'Dibayar', '2026-12-03', 'Terlambat 4 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(8, 8, NULL, 'Terlambat', 10000, 'Belum Dibayar', NULL, 'Terlambat 5 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(9, 8, NULL, 'Rusak', 25000, 'Belum Dibayar', NULL, 'Buku kembali dalam kondisi rusak berat.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(10, 9, NULL, 'Terlambat', 4000, 'Belum Dibayar', NULL, 'Terlambat 2 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(11, 10, 2, 'Terlambat', 6000, 'Dibayar', '2026-12-02', 'Terlambat 3 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(12, 11, NULL, 'Terlambat', 8000, 'Belum Dibayar', NULL, 'Terlambat 4 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(13, 12, NULL, 'Terlambat', 10000, 'Belum Dibayar', NULL, 'Terlambat 5 hari.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(14, 12, NULL, 'Hilang', 75000, 'Belum Dibayar', NULL, 'Buku dilaporkan hilang.', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(15, 31, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(16, 32, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(17, 32, 5, 'Rusak', 25000, 'Belum Dibayar', NULL, 'Buku dikembalikan dalam kondisi rusak berat.', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(18, 33, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(19, 33, 5, 'Hilang', 75000, 'Belum Dibayar', NULL, 'Buku dilaporkan hilang.', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(24, 48, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(25, 49, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(26, 49, 5, 'Rusak', 25000, 'Belum Dibayar', NULL, 'Buku dikembalikan dalam kondisi rusak berat.', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(27, 50, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(28, 50, 5, 'Hilang', 75000, 'Belum Dibayar', NULL, 'Buku dilaporkan hilang.', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(33, 53, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(34, 54, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(35, 54, 5, 'Rusak', 25000, 'Belum Dibayar', NULL, 'Buku dikembalikan dalam kondisi rusak berat.', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(36, 55, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(37, 55, 5, 'Hilang', 75000, 'Belum Dibayar', NULL, 'Buku dilaporkan hilang.', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(40, 64, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(41, 65, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(42, 65, 5, 'Rusak', 25000, 'Belum Dibayar', NULL, 'Buku dikembalikan dalam kondisi rusak berat.', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(43, 66, 5, 'Terlambat', 14000, 'Belum Dibayar', NULL, 'Terlambat 7 hari.', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(44, 66, 5, 'Hilang', 75000, 'Belum Dibayar', NULL, 'Buku dilaporkan hilang.', '2026-12-09 23:04:10', '2026-12-09 23:04:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `detail_peminjaman`
--

CREATE TABLE `detail_peminjaman` (
  `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_eksemplar` bigint(20) UNSIGNED NOT NULL,
  `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL,
  `tanggal_jatuh_tempo` date NOT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `detail_peminjaman`
--

INSERT INTO `detail_peminjaman` (`id_detail_peminjaman`, `id_peminjaman`, `id_eksemplar`, `id_aturan_sirkulasi`, `tanggal_jatuh_tempo`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 1, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(2, 2, 15, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(3, 3, 23, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(4, 4, 31, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(5, 5, 39, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(6, 6, 47, 1, '2026-11-29', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(7, 7, 55, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(8, 8, 63, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(9, 9, 71, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(10, 10, 79, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(11, 11, 87, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(12, 12, 95, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(13, 13, 103, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(14, 14, 111, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(15, 15, 119, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(16, 16, 127, 1, '2026-12-07', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(17, 17, 135, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(18, 18, 143, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(19, 19, 151, 1, '2026-12-06', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(20, 20, 159, 1, '2026-12-06', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(21, 21, 167, 1, '2026-12-02', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(22, 22, 175, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(23, 23, 183, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(24, 24, 191, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(25, 25, 199, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(26, 26, 207, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(27, 27, 215, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(28, 28, 223, 1, '2026-12-07', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(29, 29, 231, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(30, 30, 239, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(31, 31, 247, 1, '2026-12-08', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(32, 32, 255, 1, '2026-12-07', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(33, 33, 263, 1, '2026-12-06', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(34, 34, 271, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(35, 35, 279, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(36, 36, 287, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(37, 37, 295, 1, '2026-12-02', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(38, 38, 303, 1, '2026-12-01', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(39, 39, 317, 1, '2026-11-30', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(40, 40, 325, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(41, 41, 333, 1, '2026-11-28', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(42, 42, 341, 1, '2026-11-27', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(43, 43, 349, 1, '2026-12-08', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(44, 44, 357, 1, '2026-12-07', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(45, 45, 365, 1, '2026-12-06', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(46, 46, 373, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(47, 47, 381, 1, '2026-12-04', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(48, 48, 389, 1, '2026-12-03', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(49, 49, 403, 1, '2026-12-02', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(50, 50, 411, 1, '2026-12-01', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(51, 51, 4, 1, '2026-11-30', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(52, 52, 20, 1, '2026-11-29', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(53, 53, 30, 1, '2026-11-28', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(54, 54, 41, 1, '2026-11-27', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(55, 55, 51, 1, '2026-12-08', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(56, 56, 61, 1, '2026-12-07', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(57, 57, 72, 1, '2026-12-06', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(58, 58, 82, 1, '2026-12-05', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(60, 60, 1, 1, '2026-12-14', '2026-12-07 05:12:17', '2026-12-07 05:12:17'),
(61, 61, 2, 1, '2026-12-16', NULL, NULL),
(64, 66, 5, 1, '2026-12-16', NULL, NULL),
(67, 69, 6, 1, '2026-12-17', NULL, NULL),
(69, 71, 7, 1, '2026-12-03', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(70, 71, 8, 1, '2026-12-03', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(71, 71, 9, 1, '2026-12-03', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(72, 71, 10, 1, '2026-12-03', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(73, 71, 11, 1, '2026-12-12', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(74, 72, 7, 1, '2026-12-12', '2026-12-09 22:38:05', '2026-12-09 22:38:05'),
(75, 72, 10, 1, '2026-12-12', '2026-12-09 22:38:05', '2026-12-09 22:38:05'),
(76, 72, 11, 1, '2026-12-12', '2026-12-09 22:38:05', '2026-12-09 22:38:05'),
(77, 73, 7, 1, '2026-12-12', '2026-12-09 22:41:49', '2026-12-09 22:41:49'),
(78, 73, 12, 1, '2026-12-12', '2026-12-09 22:41:49', '2026-12-09 22:41:49'),
(79, 73, 13, 1, '2026-12-12', '2026-12-09 22:41:49', '2026-12-09 22:41:49'),
(80, 74, 14, 1, '2026-12-03', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(81, 74, 15, 1, '2026-12-03', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(82, 74, 16, 1, '2026-12-03', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(83, 74, 17, 1, '2026-12-03', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(84, 75, 14, 1, '2026-12-03', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(85, 75, 18, 1, '2026-12-03', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(86, 75, 19, 1, '2026-12-03', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(87, 75, 21, 1, '2026-12-03', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(88, 76, 14, 1, '2026-12-12', '2026-12-09 22:57:27', '2026-12-09 22:57:27'),
(89, 77, 14, 1, '2026-12-12', '2026-12-09 22:57:53', '2026-12-09 22:57:53'),
(90, 78, 22, 1, '2026-12-12', '2026-12-09 22:58:16', '2026-12-09 22:58:16'),
(91, 79, 22, 1, '2026-12-12', '2026-12-09 22:58:16', '2026-12-09 22:58:16'),
(92, 80, 23, 1, '2026-12-12', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(93, 81, 24, 1, '2026-12-12', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(94, 82, 24, 1, '2026-12-03', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(95, 83, 24, 1, '2026-12-03', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(96, 84, 25, 1, '2026-12-03', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(97, 85, 26, 1, '2026-12-03', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(98, 86, 27, 1, '2026-12-03', '2026-12-09 23:04:10', '2026-12-09 23:04:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `eksemplar`
--

CREATE TABLE `eksemplar` (
  `id_eksemplar` bigint(20) UNSIGNED NOT NULL,
  `id_buku` bigint(20) UNSIGNED NOT NULL,
  `kode_barcode` varchar(30) NOT NULL,
  `kondisi` enum('Baik','Rusak Ringan','Rusak Berat','Hilang') NOT NULL DEFAULT 'Baik',
  `status` enum('Tersedia','Dipinjam','Dalam Perbaikan','Hilang') NOT NULL DEFAULT 'Tersedia',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `eksemplar`
--

INSERT INTO `eksemplar` (`id_eksemplar`, `id_buku`, `kode_barcode`, `kondisi`, `status`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 'B000001-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-07 05:08:56'),
(2, 1, 'B000001-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 1, 'B000001-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 1, 'B000001-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(5, 1, 'B000001-05', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 2, 'B000002-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(7, 2, 'B000002-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-09 22:38:05'),
(8, 2, 'B000002-03', 'Rusak Berat', 'Dalam Perbaikan', '2026-12-04 14:20:57', '2026-12-09 22:37:09'),
(9, 2, 'B000002-04', 'Hilang', 'Hilang', '2026-12-04 14:20:57', '2026-12-09 22:37:09'),
(10, 2, 'B000002-05', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(11, 2, 'B000002-06', 'Rusak Ringan', 'Tersedia', '2026-12-04 14:20:57', '2026-12-09 22:38:06'),
(12, 3, 'B000003-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(13, 3, 'B000003-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(14, 3, 'B000003-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-09 22:57:27'),
(15, 3, 'B000003-04', 'Rusak Berat', 'Dalam Perbaikan', '2026-12-04 14:20:57', '2026-12-09 22:52:08'),
(16, 3, 'B000003-05', 'Hilang', 'Hilang', '2026-12-04 14:20:57', '2026-12-09 22:52:08'),
(17, 3, 'B000003-06', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(18, 3, 'B000003-07', 'Rusak Berat', 'Dalam Perbaikan', '2026-12-04 14:20:57', '2026-12-09 22:56:19'),
(19, 4, 'B000004-01', 'Hilang', 'Hilang', '2026-12-04 14:20:57', '2026-12-09 22:56:19'),
(20, 4, 'B000004-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(21, 4, 'B000004-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(22, 4, 'B000004-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-09 22:58:16'),
(23, 4, 'B000004-05', 'Rusak Ringan', 'Tersedia', '2026-12-04 14:20:57', '2026-12-09 22:58:17'),
(24, 4, 'B000004-06', 'Rusak Berat', 'Dalam Perbaikan', '2026-12-04 14:20:57', '2026-12-09 23:04:10'),
(25, 4, 'B000004-07', 'Hilang', 'Hilang', '2026-12-04 14:20:57', '2026-12-09 23:04:10'),
(26, 4, 'B000004-08', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(27, 5, 'B000005-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(28, 5, 'B000005-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(29, 5, 'B000005-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(30, 5, 'B000005-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(31, 6, 'B000006-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:59'),
(32, 6, 'B000006-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(33, 6, 'B000006-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(34, 6, 'B000006-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(35, 6, 'B000006-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(36, 7, 'B000007-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(37, 7, 'B000007-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(38, 7, 'B000007-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(39, 7, 'B000007-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:59'),
(40, 7, 'B000007-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(41, 7, 'B000007-06', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(42, 8, 'B000008-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(43, 8, 'B000008-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(44, 8, 'B000008-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(45, 8, 'B000008-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(46, 8, 'B000008-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(47, 8, 'B000008-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:59'),
(48, 8, 'B000008-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(49, 9, 'B000009-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(50, 9, 'B000009-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(51, 9, 'B000009-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(52, 9, 'B000009-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(53, 9, 'B000009-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(54, 9, 'B000009-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(55, 9, 'B000009-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(56, 9, 'B000009-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(57, 10, 'B000010-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(58, 10, 'B000010-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(59, 10, 'B000010-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(60, 10, 'B000010-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(61, 11, 'B000011-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(62, 11, 'B000011-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(63, 11, 'B000011-03', 'Rusak Berat', 'Dalam Perbaikan', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(64, 11, 'B000011-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(65, 11, 'B000011-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(66, 12, 'B000012-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(67, 12, 'B000012-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(68, 12, 'B000012-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(69, 12, 'B000012-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(70, 12, 'B000012-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(71, 12, 'B000012-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(72, 13, 'B000013-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(73, 13, 'B000013-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(74, 13, 'B000013-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(75, 13, 'B000013-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(76, 13, 'B000013-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(77, 13, 'B000013-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(78, 13, 'B000013-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(79, 14, 'B000014-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(80, 14, 'B000014-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(81, 14, 'B000014-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(82, 14, 'B000014-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(83, 14, 'B000014-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(84, 14, 'B000014-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(85, 14, 'B000014-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(86, 14, 'B000014-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(87, 15, 'B000015-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(88, 15, 'B000015-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(89, 15, 'B000015-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(90, 15, 'B000015-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(91, 16, 'B000016-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(92, 16, 'B000016-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(93, 16, 'B000016-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(94, 16, 'B000016-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(95, 16, 'B000016-05', 'Hilang', 'Hilang', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(96, 17, 'B000017-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(97, 17, 'B000017-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(98, 17, 'B000017-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(99, 17, 'B000017-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(100, 17, 'B000017-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(101, 17, 'B000017-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(102, 18, 'B000018-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(103, 18, 'B000018-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(104, 18, 'B000018-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(105, 18, 'B000018-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(106, 18, 'B000018-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(107, 18, 'B000018-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(108, 18, 'B000018-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(109, 19, 'B000019-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(110, 19, 'B000019-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(111, 19, 'B000019-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(112, 19, 'B000019-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(113, 19, 'B000019-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(114, 19, 'B000019-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(115, 19, 'B000019-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(116, 19, 'B000019-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(117, 20, 'B000020-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(118, 20, 'B000020-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(119, 20, 'B000020-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(120, 20, 'B000020-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(121, 21, 'B000021-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(122, 21, 'B000021-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(123, 21, 'B000021-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(124, 21, 'B000021-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(125, 21, 'B000021-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(126, 22, 'B000022-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(127, 22, 'B000022-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(128, 22, 'B000022-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(129, 22, 'B000022-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(130, 22, 'B000022-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(131, 22, 'B000022-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(132, 23, 'B000023-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(133, 23, 'B000023-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(134, 23, 'B000023-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(135, 23, 'B000023-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(136, 23, 'B000023-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(137, 23, 'B000023-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(138, 23, 'B000023-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(139, 24, 'B000024-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(140, 24, 'B000024-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(141, 24, 'B000024-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(142, 24, 'B000024-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(143, 24, 'B000024-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(144, 24, 'B000024-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(145, 24, 'B000024-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(146, 24, 'B000024-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(147, 25, 'B000025-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(148, 25, 'B000025-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(149, 25, 'B000025-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(150, 25, 'B000025-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(151, 26, 'B000026-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(152, 26, 'B000026-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(153, 26, 'B000026-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(154, 26, 'B000026-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(155, 26, 'B000026-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(156, 27, 'B000027-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(157, 27, 'B000027-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(158, 27, 'B000027-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(159, 27, 'B000027-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(160, 27, 'B000027-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(161, 27, 'B000027-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(162, 28, 'B000028-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(163, 28, 'B000028-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(164, 28, 'B000028-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(165, 28, 'B000028-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(166, 28, 'B000028-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(167, 28, 'B000028-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(168, 28, 'B000028-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(169, 29, 'B000029-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(170, 29, 'B000029-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(171, 29, 'B000029-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(172, 29, 'B000029-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(173, 29, 'B000029-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(174, 29, 'B000029-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(175, 29, 'B000029-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(176, 29, 'B000029-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(177, 30, 'B000030-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(178, 30, 'B000030-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(179, 30, 'B000030-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(180, 30, 'B000030-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(181, 31, 'B000031-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(182, 31, 'B000031-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(183, 31, 'B000031-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(184, 31, 'B000031-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(185, 31, 'B000031-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(186, 32, 'B000032-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(187, 32, 'B000032-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(188, 32, 'B000032-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(189, 32, 'B000032-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(190, 32, 'B000032-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(191, 32, 'B000032-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(192, 33, 'B000033-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(193, 33, 'B000033-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(194, 33, 'B000033-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(195, 33, 'B000033-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(196, 33, 'B000033-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(197, 33, 'B000033-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(198, 33, 'B000033-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(199, 34, 'B000034-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(200, 34, 'B000034-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(201, 34, 'B000034-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(202, 34, 'B000034-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(203, 34, 'B000034-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(204, 34, 'B000034-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(205, 34, 'B000034-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(206, 34, 'B000034-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(207, 35, 'B000035-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(208, 35, 'B000035-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(209, 35, 'B000035-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(210, 35, 'B000035-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(211, 36, 'B000036-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(212, 36, 'B000036-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(213, 36, 'B000036-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(214, 36, 'B000036-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(215, 36, 'B000036-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(216, 37, 'B000037-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(217, 37, 'B000037-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(218, 37, 'B000037-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(219, 37, 'B000037-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(220, 37, 'B000037-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(221, 37, 'B000037-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(222, 38, 'B000038-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(223, 38, 'B000038-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(224, 38, 'B000038-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(225, 38, 'B000038-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(226, 38, 'B000038-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(227, 38, 'B000038-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(228, 38, 'B000038-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(229, 39, 'B000039-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(230, 39, 'B000039-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(231, 39, 'B000039-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(232, 39, 'B000039-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(233, 39, 'B000039-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(234, 39, 'B000039-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(235, 39, 'B000039-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(236, 39, 'B000039-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(237, 40, 'B000040-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(238, 40, 'B000040-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(239, 40, 'B000040-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(240, 40, 'B000040-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(241, 41, 'B000041-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(242, 41, 'B000041-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(243, 41, 'B000041-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(244, 41, 'B000041-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(245, 41, 'B000041-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(246, 42, 'B000042-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(247, 42, 'B000042-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(248, 42, 'B000042-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(249, 42, 'B000042-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(250, 42, 'B000042-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(251, 42, 'B000042-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(252, 43, 'B000043-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(253, 43, 'B000043-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(254, 43, 'B000043-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(255, 43, 'B000043-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(256, 43, 'B000043-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(257, 43, 'B000043-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(258, 43, 'B000043-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(259, 44, 'B000044-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(260, 44, 'B000044-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(261, 44, 'B000044-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(262, 44, 'B000044-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(263, 44, 'B000044-05', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(264, 44, 'B000044-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(265, 44, 'B000044-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(266, 44, 'B000044-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(267, 45, 'B000045-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(268, 45, 'B000045-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(269, 45, 'B000045-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(270, 45, 'B000045-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(271, 46, 'B000046-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(272, 46, 'B000046-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(273, 46, 'B000046-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(274, 46, 'B000046-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(275, 46, 'B000046-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(276, 47, 'B000047-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(277, 47, 'B000047-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(278, 47, 'B000047-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(279, 47, 'B000047-04', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(280, 47, 'B000047-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(281, 47, 'B000047-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(282, 48, 'B000048-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(283, 48, 'B000048-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(284, 48, 'B000048-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(285, 48, 'B000048-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(286, 48, 'B000048-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(287, 48, 'B000048-06', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(288, 48, 'B000048-07', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(289, 49, 'B000049-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(290, 49, 'B000049-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(291, 49, 'B000049-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(292, 49, 'B000049-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(293, 49, 'B000049-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(294, 49, 'B000049-06', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(295, 49, 'B000049-07', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(296, 49, 'B000049-08', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(297, 50, 'B000050-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(298, 50, 'B000050-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(299, 50, 'B000050-03', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(300, 50, 'B000050-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(301, 51, 'B000051-01', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(302, 51, 'B000051-02', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(303, 51, 'B000051-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:57', '2026-12-04 14:21:00'),
(304, 51, 'B000051-04', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(305, 51, 'B000051-05', 'Baik', 'Tersedia', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(306, 52, 'B000052-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(307, 52, 'B000052-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(308, 52, 'B000052-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(309, 52, 'B000052-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(310, 52, 'B000052-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(311, 52, 'B000052-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(312, 53, 'B000053-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(313, 53, 'B000053-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(314, 53, 'B000053-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(315, 53, 'B000053-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(316, 53, 'B000053-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(317, 53, 'B000053-06', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(318, 53, 'B000053-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(319, 54, 'B000054-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(320, 54, 'B000054-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(321, 54, 'B000054-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(322, 54, 'B000054-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(323, 54, 'B000054-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(324, 54, 'B000054-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(325, 54, 'B000054-07', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(326, 54, 'B000054-08', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(327, 55, 'B000055-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(328, 55, 'B000055-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(329, 55, 'B000055-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(330, 55, 'B000055-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(331, 56, 'B000056-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(332, 56, 'B000056-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(333, 56, 'B000056-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(334, 56, 'B000056-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(335, 56, 'B000056-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(336, 57, 'B000057-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(337, 57, 'B000057-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(338, 57, 'B000057-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(339, 57, 'B000057-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(340, 57, 'B000057-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(341, 57, 'B000057-06', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(342, 58, 'B000058-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(343, 58, 'B000058-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(344, 58, 'B000058-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(345, 58, 'B000058-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(346, 58, 'B000058-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(347, 58, 'B000058-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(348, 58, 'B000058-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(349, 59, 'B000059-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(350, 59, 'B000059-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(351, 59, 'B000059-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(352, 59, 'B000059-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(353, 59, 'B000059-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(354, 59, 'B000059-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(355, 59, 'B000059-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(356, 59, 'B000059-08', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(357, 60, 'B000060-01', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(358, 60, 'B000060-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(359, 60, 'B000060-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(360, 60, 'B000060-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(361, 61, 'B000061-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(362, 61, 'B000061-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(363, 61, 'B000061-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(364, 61, 'B000061-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(365, 61, 'B000061-05', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(366, 62, 'B000062-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(367, 62, 'B000062-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(368, 62, 'B000062-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(369, 62, 'B000062-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(370, 62, 'B000062-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(371, 62, 'B000062-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(372, 63, 'B000063-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(373, 63, 'B000063-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(374, 63, 'B000063-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(375, 63, 'B000063-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(376, 63, 'B000063-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(377, 63, 'B000063-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(378, 63, 'B000063-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(379, 64, 'B000064-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(380, 64, 'B000064-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(381, 64, 'B000064-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(382, 64, 'B000064-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(383, 64, 'B000064-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(384, 64, 'B000064-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(385, 64, 'B000064-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(386, 64, 'B000064-08', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(387, 65, 'B000065-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(388, 65, 'B000065-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(389, 65, 'B000065-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(390, 65, 'B000065-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(391, 66, 'B000066-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(392, 66, 'B000066-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(393, 66, 'B000066-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(394, 66, 'B000066-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(395, 66, 'B000066-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(396, 67, 'B000067-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(397, 67, 'B000067-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(398, 67, 'B000067-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(399, 67, 'B000067-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(400, 67, 'B000067-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(401, 67, 'B000067-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(402, 68, 'B000068-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(403, 68, 'B000068-02', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(404, 68, 'B000068-03', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(405, 68, 'B000068-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(406, 68, 'B000068-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(407, 68, 'B000068-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(408, 68, 'B000068-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(409, 69, 'B000069-01', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(410, 69, 'B000069-02', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(411, 69, 'B000069-03', 'Baik', 'Dipinjam', '2026-12-04 14:20:58', '2026-12-04 14:21:00'),
(412, 69, 'B000069-04', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(413, 69, 'B000069-05', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(414, 69, 'B000069-06', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(415, 69, 'B000069-07', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(416, 69, 'B000069-08', 'Baik', 'Tersedia', '2026-12-04 14:20:58', '2026-12-04 14:20:58');

-- --------------------------------------------------------

--
-- Struktur dari tabel `jenis_koleksi`
--

CREATE TABLE `jenis_koleksi` (
  `id_jenis_koleksi` bigint(20) UNSIGNED NOT NULL,
  `nama_jenis` varchar(80) NOT NULL,
  `dapat_dipinjam` tinyint(1) NOT NULL DEFAULT 1,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `jenis_koleksi`
--

INSERT INTO `jenis_koleksi` (`id_jenis_koleksi`, `nama_jenis`, `dapat_dipinjam`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'Buku Teks Pelajaran', 1, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(2, 'Buku Pengayaan', 1, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 'Buku Fiksi', 1, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 'Buku Panduan Guru', 0, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(5, 'Buku Referensi', 0, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 'Majalah dan Jurnal', 0, '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kategori`
--

CREATE TABLE `kategori` (
  `id_kategori` bigint(20) UNSIGNED NOT NULL,
  `kode_kategori` varchar(20) NOT NULL,
  `nama_kategori` varchar(100) NOT NULL,
  `kode_klasifikasi` varchar(20) DEFAULT NULL,
  `rak` varchar(30) DEFAULT NULL,
  `keterangan` text DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `kategori`
--

INSERT INTO `kategori` (`id_kategori`, `kode_kategori`, `nama_kategori`, `kode_klasifikasi`, `rak`, `keterangan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'KTG001', 'Matematika', '510', 'Rak 500', 'Buku pelajaran Matematika.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(2, 'KTG002', 'Bahasa Indonesia', '410', 'Rak 400', 'Buku pelajaran Bahasa Indonesia.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 'KTG003', 'Bahasa Inggris', '420', 'Rak 400', 'Buku pelajaran Bahasa Inggris.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 'KTG004', 'Fisika', '530', 'Rak 500', 'Buku pelajaran Fisika.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(5, 'KTG005', 'Kimia', '540', 'Rak 500', 'Buku pelajaran Kimia.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 'KTG006', 'Biologi', '570', 'Rak 500', 'Buku pelajaran Biologi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(7, 'KTG007', 'Informatika', '004', 'Rak 000', 'Buku pelajaran Informatika.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(8, 'KTG008', 'Sejarah', '900', 'Rak 900', 'Buku pelajaran Sejarah.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(9, 'KTG009', 'Geografi', '910', 'Rak 900', 'Buku pelajaran Geografi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(10, 'KTG010', 'Ekonomi', '330', 'Rak 300', 'Buku pelajaran Ekonomi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(11, 'KTG011', 'Sosiologi', '300', 'Rak 300', 'Buku pelajaran Sosiologi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(12, 'KTG012', 'Pendidikan Pancasila', '320', 'Rak 300', 'Pendidikan kewarganegaraan dan Pancasila.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(13, 'KTG013', 'Pendidikan Agama Islam', '297', 'Rak 200', 'Pendidikan agama Islam dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(14, 'KTG014', 'Pendidikan Agama Kristen', '230', 'Rak 200', 'Pendidikan agama Kristen dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(15, 'KTG015', 'Pendidikan Agama Katolik', '282', 'Rak 200', 'Pendidikan agama Katolik dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(16, 'KTG016', 'Pendidikan Agama Hindu', '294.5', 'Rak 200', 'Pendidikan agama Hindu dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(17, 'KTG017', 'Pendidikan Agama Buddha', '294.3', 'Rak 200', 'Pendidikan agama Buddha dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(18, 'KTG018', 'Pendidikan Agama Khonghucu', '299.512', 'Rak 200', 'Pendidikan agama Khonghucu dan budi pekerti.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(19, 'KTG019', 'PJOK', '796', 'Rak 700', 'Pendidikan jasmani, olahraga, dan kesehatan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(20, 'KTG020', 'Seni Rupa', '700', 'Rak 700', 'Pendidikan seni rupa.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(21, 'KTG021', 'Seni Musik', '780', 'Rak 700', 'Pendidikan seni musik.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(22, 'KTG022', 'Seni Tari', '793.3', 'Rak 700', 'Pendidikan seni tari.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(23, 'KTG023', 'Seni Teater', '792', 'Rak 700', 'Pendidikan seni teater.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(24, 'KTG024', 'Prakarya dan Kewirausahaan', '658.11', 'Rak 600', 'Prakarya dan kewirausahaan.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(25, 'KTG025', 'Antropologi', '301', 'Rak 300', 'Buku pelajaran Antropologi.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(26, 'KTG026', 'Bahasa Arab', '492.7', 'Rak 400', 'Buku pelajaran Bahasa Arab.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(27, 'KTG027', 'Bahasa Jepang', '495.6', 'Rak 400', 'Buku pelajaran Bahasa Jepang.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(28, 'KTG028', 'Bahasa Mandarin', '495.1', 'Rak 400', 'Buku pelajaran Bahasa Mandarin.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(29, 'KTG029', 'Bahasa Jerman', '430', 'Rak 400', 'Buku pelajaran Bahasa Jerman.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(30, 'KTG030', 'Bimbingan Konseling', '371.4', 'Rak 300', 'Bimbingan dan konseling siswa.', '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `keanggotaan`
--

CREATE TABLE `keanggotaan` (
  `id_keanggotaan` bigint(20) UNSIGNED NOT NULL,
  `id_anggota` bigint(20) UNSIGNED NOT NULL,
  `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL,
  `id_kelas` bigint(20) UNSIGNED NOT NULL,
  `nomor_kartu` varchar(30) NOT NULL,
  `status` enum('Aktif','Nonaktif','Lulus') NOT NULL DEFAULT 'Aktif',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `keanggotaan`
--

INSERT INTO `keanggotaan` (`id_keanggotaan`, `id_anggota`, `id_tahun_ajaran`, `id_kelas`, `nomor_kartu`, `status`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 5, 1, 'KRT-2026-0001', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(2, 2, 5, 2, 'KRT-2026-0002', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(3, 3, 5, 3, 'KRT-2026-0003', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(4, 4, 5, 4, 'KRT-2026-0004', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(5, 5, 5, 5, 'KRT-2026-0005', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(6, 6, 5, 6, 'KRT-2026-0006', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(7, 7, 5, 7, 'KRT-2026-0007', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(8, 8, 5, 8, 'KRT-2026-0008', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(9, 9, 5, 9, 'KRT-2026-0009', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(10, 10, 5, 10, 'KRT-2026-0010', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(11, 11, 5, 11, 'KRT-2026-0011', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(12, 12, 5, 12, 'KRT-2026-0012', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(13, 13, 5, 13, 'KRT-2026-0013', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(14, 14, 5, 14, 'KRT-2026-0014', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(15, 15, 5, 15, 'KRT-2026-0015', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(16, 16, 5, 16, 'KRT-2026-0016', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(17, 17, 5, 17, 'KRT-2026-0017', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(18, 18, 5, 18, 'KRT-2026-0018', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(19, 19, 5, 19, 'KRT-2026-0019', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(20, 20, 5, 20, 'KRT-2026-0020', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(21, 21, 5, 21, 'KRT-2026-0021', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(22, 22, 5, 22, 'KRT-2026-0022', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(23, 23, 5, 23, 'KRT-2026-0023', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(24, 24, 5, 24, 'KRT-2026-0024', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(25, 25, 5, 1, 'KRT-2026-0025', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(26, 26, 5, 2, 'KRT-2026-0026', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(27, 27, 5, 3, 'KRT-2026-0027', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(28, 28, 5, 4, 'KRT-2026-0028', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(29, 29, 5, 5, 'KRT-2026-0029', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(30, 30, 5, 6, 'KRT-2026-0030', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(31, 31, 5, 7, 'KRT-2026-0031', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(32, 32, 5, 8, 'KRT-2026-0032', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(33, 33, 5, 9, 'KRT-2026-0033', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(34, 34, 5, 10, 'KRT-2026-0034', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(35, 35, 5, 11, 'KRT-2026-0035', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(36, 36, 5, 12, 'KRT-2026-0036', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(37, 37, 5, 13, 'KRT-2026-0037', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58'),
(38, 38, 5, 14, 'KRT-2026-0038', 'Aktif', '2026-12-04 14:20:58', '2026-12-04 14:20:58');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kelas`
--

CREATE TABLE `kelas` (
  `id_kelas` bigint(20) UNSIGNED NOT NULL,
  `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL,
  `tingkat` enum('X','XI','XII') NOT NULL,
  `jurusan` enum('IPA','IPS') NOT NULL,
  `nomor_rombel` tinyint(3) UNSIGNED NOT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ;

--
-- Dumping data untuk tabel `kelas`
--

INSERT INTO `kelas` (`id_kelas`, `id_tahun_ajaran`, `tingkat`, `jurusan`, `nomor_rombel`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 5, 'X', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(2, 5, 'X', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(3, 5, 'X', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(4, 5, 'X', 'IPA', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(5, 5, 'X', 'IPS', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(6, 5, 'X', 'IPS', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(7, 5, 'X', 'IPS', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(8, 5, 'X', 'IPS', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(9, 5, 'XI', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(10, 5, 'XI', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(11, 5, 'XI', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(12, 5, 'XI', 'IPA', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(13, 5, 'XI', 'IPS', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(14, 5, 'XI', 'IPS', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(15, 5, 'XI', 'IPS', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(16, 5, 'XI', 'IPS', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(17, 5, 'XII', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(18, 5, 'XII', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(19, 5, 'XII', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(20, 5, 'XII', 'IPA', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(21, 5, 'XII', 'IPS', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(22, 5, 'XII', 'IPS', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(23, 5, 'XII', 'IPS', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(24, 5, 'XII', 'IPS', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(25, 4, 'X', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(26, 4, 'X', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(27, 4, 'X', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(28, 4, 'X', 'IPA', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(29, 4, 'X', 'IPS', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(30, 4, 'X', 'IPS', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(31, 4, 'X', 'IPS', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(32, 4, 'X', 'IPS', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(33, 4, 'XI', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(34, 4, 'XI', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(35, 4, 'XI', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(36, 4, 'XI', 'IPA', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(37, 4, 'XI', 'IPS', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(38, 4, 'XI', 'IPS', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(39, 4, 'XI', 'IPS', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(40, 4, 'XI', 'IPS', 4, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(41, 4, 'XII', 'IPA', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(42, 4, 'XII', 'IPA', 2, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(43, 4, 'XII', 'IPA', 3, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(44, 4, 'XII', 'IPA', 4, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(45, 4, 'XII', 'IPS', 1, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(46, 4, 'XII', 'IPS', 2, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(47, 4, 'XII', 'IPS', 3, '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(48, 4, 'XII', 'IPS', 4, '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000001_create_cache_table', 1),
(2, '2026_01_01_000001_create_peran_table', 1),
(3, '2026_01_01_000002_create_users_table', 1),
(4, '2026_01_01_000003_create_tahun_ajaran_table', 1),
(5, '2026_01_01_000004_create_kelas_table', 1),
(6, '2026_01_01_000005_create_anggota_table', 1),
(7, '2026_01_01_000006_create_keanggotaan_table', 1),
(8, '2026_01_01_000007_create_kategori_table', 1),
(9, '2026_01_01_000008_create_penerbit_table', 1),
(10, '2026_01_01_000009_create_pengarang_table', 1),
(11, '2026_01_01_000010_create_jenis_koleksi_table', 1),
(12, '2026_01_01_000011_create_buku_table', 1),
(13, '2026_01_01_000012_create_buku_pengarang_table', 1),
(14, '2026_01_01_000013_create_eksemplar_table', 1),
(15, '2026_01_01_000014_create_aturan_sirkulasi_table', 1),
(16, '2026_01_01_000015_create_peminjaman_table', 1),
(17, '2026_01_01_000016_create_detail_peminjaman_table', 1),
(18, '2026_01_01_000017_create_pengembalian_table', 1),
(19, '2026_01_01_000018_create_denda_table', 1),
(20, '2026_01_01_000019_create_audit_log_table', 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `peminjaman`
--

CREATE TABLE `peminjaman` (
  `id_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `kode_peminjaman` varchar(30) NOT NULL,
  `id_keanggotaan` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED NOT NULL,
  `tanggal_pinjam` date NOT NULL,
  `catatan` varchar(255) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `peminjaman`
--

INSERT INTO `peminjaman` (`id_peminjaman`, `kode_peminjaman`, `id_keanggotaan`, `id_user`, `tanggal_pinjam`, `catatan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'PJM261122ULRRR', 1, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(2, 'PJM261122CQ3VN', 2, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(3, 'PJM261122LFQWB', 3, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(4, 'PJM261122THQ64', 4, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(5, 'PJM261122A0FYY', 5, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(6, 'PJM261122TW8YN', 6, 2, '2026-11-22', NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(7, 'PJM261122MPSHK', 7, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(8, 'PJM261122L76WG', 8, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(9, 'PJM261122T7W5K', 9, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(10, 'PJM261122X6JUS', 10, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(11, 'PJM261122NVNFL', 11, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(12, 'PJM261122LQCE0', 12, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(13, 'PJM261127EBNFP', 13, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(14, 'PJM261127DEETT', 14, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(15, 'PJM261127ST8UH', 15, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(16, 'PJM261130RXJ0E', 16, 2, '2026-11-30', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(17, 'PJM261126IJF1I', 17, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(18, 'PJM261126A5AXY', 18, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(19, 'PJM2611291TIYN', 19, 2, '2026-11-29', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(20, 'PJM261129TQRRQ', 20, 2, '2026-11-29', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(21, 'PJM261125QZSDP', 21, 2, '2026-11-25', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(22, 'PJM261128GXVML', 22, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(23, 'PJM261128785OU', 23, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(24, 'PJM261128KDEFR', 24, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(25, 'PJM261127GEAIC', 25, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(26, 'PJM2611273OAV8', 26, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(27, 'PJM261127ZDUHX', 27, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(28, 'PJM261130JCBGY', 28, 2, '2026-11-30', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(29, 'PJM261126JQMJV', 29, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(30, 'PJM261126F9FAX', 30, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(31, 'PJM261201SL4N4', 1, 2, '2026-12-01', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(32, 'PJM261130HYFBE', 2, 2, '2026-11-30', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(33, 'PJM261129V6BDH', 3, 2, '2026-11-29', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(34, 'PJM261128LHBUS', 4, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(35, 'PJM261127SQX0E', 5, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(36, 'PJM261126651C2', 6, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(37, 'PJM261125XERFB', 7, 2, '2026-11-25', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(38, 'PJM261124YLJ7L', 8, 2, '2026-11-24', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(39, 'PJM2611233LTJP', 9, 2, '2026-11-23', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(40, 'PJM2611225NUHC', 10, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(41, 'PJM261121JFA0G', 11, 2, '2026-11-21', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(42, 'PJM261120DEZAL', 12, 2, '2026-11-20', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(43, 'PJM261201C9NLW', 13, 2, '2026-12-01', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(44, 'PJM261130PP3DJ', 14, 2, '2026-11-30', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(45, 'PJM261129IB7VT', 15, 2, '2026-11-29', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(46, 'PJM261128XTXEF', 16, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(47, 'PJM2611272Y6DU', 17, 2, '2026-11-27', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(48, 'PJM261126MUGQ1', 18, 2, '2026-11-26', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(49, 'PJM261125WCEDN', 19, 2, '2026-11-25', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(50, 'PJM261124YYSWJ', 20, 2, '2026-11-24', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(51, 'PJM261123I9VLK', 21, 2, '2026-11-23', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(52, 'PJM261122J5BFO', 22, 2, '2026-11-22', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(53, 'PJM261121NFXVE', 23, 2, '2026-11-21', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(54, 'PJM261120VPK1K', 24, 2, '2026-11-20', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(55, 'PJM261201FFPIM', 25, 2, '2026-12-01', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(56, 'PJM261130LF5PQ', 26, 2, '2026-11-30', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(57, 'PJM26112987ESC', 27, 2, '2026-11-29', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(58, 'PJM261128VWDX4', 28, 2, '2026-11-28', NULL, '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(60, 'PJM2612079D780F', 28, 2, '2026-12-07', 'Pengujian transaksi P14', '2026-12-07 05:04:00', '2026-12-07 05:04:00'),
(61, 'UJI-COMMIT-20261209221128', 1, 5, '2026-12-09', 'Data pengujian transaksi COMMIT', NULL, NULL),
(65, 'UJI-COMMIT-20261209235809', 1, 5, '2026-12-09', 'Data pengujian transaksi COMMIT', NULL, NULL),
(66, 'UJI-COMMIT-20261209235920', 1, 5, '2026-12-09', 'Data pengujian transaksi COMMIT', NULL, NULL),
(69, 'UJI-COMMIT-20261210002843', 1, 5, '2026-12-10', 'Data pengujian transaksi COMMIT', NULL, NULL),
(71, 'UJI-KEMBALI-20261210053709', 1, 5, '2026-11-26', 'Data uji pengembalian dan denda', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(72, 'UJI-KEMBALI-20261210053805', 1, 5, '2026-12-05', 'Data uji pengembalian', '2026-12-09 22:38:05', '2026-12-09 22:38:05'),
(73, 'UJI-KEMBALI-20261210054149', 1, 5, '2026-12-05', 'Data uji pengembalian', '2026-12-09 22:41:49', '2026-12-09 22:41:49'),
(74, 'UJI-DENDA-20261210055208', 1, 5, '2026-11-26', 'Data uji denda', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(75, 'UJI-DENDA-20261210055619', 1, 5, '2026-11-26', 'Data uji denda', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(76, 'UJI-KEMBALI-S1-e7e78cd2', 1, 5, '2026-12-05', 'Uji pengembalian COMMIT', '2026-12-09 22:57:27', '2026-12-09 22:57:27'),
(77, 'UJI-KEMBALI-S2-f7654401', 1, 5, '2026-12-05', 'Uji pengembalian ROLLBACK', '2026-12-09 22:57:53', '2026-12-09 22:57:53'),
(78, 'UJI-KEMBALI-S1-053c5fcf', 1, 5, '2026-12-05', 'Uji pengembalian COMMIT', '2026-12-09 22:58:16', '2026-12-09 22:58:16'),
(79, 'UJI-KEMBALI-S2-054682be', 1, 5, '2026-12-05', 'Uji pengembalian ROLLBACK', '2026-12-09 22:58:16', '2026-12-09 22:58:16'),
(80, 'UJI-KEMBALI-S3-054cb589', 1, 5, '2026-12-05', 'Uji pengembalian rusak ringan', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(81, 'UJI-KEMBALI-S4-05520860', 1, 5, '2026-12-05', 'Uji pengembalian ganda', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(82, 'UJI-DENDA-S1-d7b32c5d', 1, 5, '2026-11-26', 'Uji denda terlambat COMMIT', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(83, 'UJI-DENDA-S2-d7bf4f2e', 1, 5, '2026-11-26', 'Uji denda rusak berat', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(84, 'UJI-DENDA-S3-d7c3f96b', 1, 5, '2026-11-26', 'Uji denda hilang', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(85, 'UJI-DENDA-S4-d7c8d876', 1, 5, '2026-11-26', 'Uji denda ROLLBACK', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(86, 'UJI-DENDA-S5-d7d01928', 1, 5, '2026-11-26', 'Uji rollback otomatis procedure', '2026-12-09 23:04:10', '2026-12-09 23:04:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `penerbit`
--

CREATE TABLE `penerbit` (
  `id_penerbit` bigint(20) UNSIGNED NOT NULL,
  `nama_penerbit` varchar(150) NOT NULL,
  `kota` varchar(80) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `penerbit`
--

INSERT INTO `penerbit` (`id_penerbit`, `nama_penerbit`, `kota`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'Erlangga', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(2, 'Penerbit Andi', 'Yogyakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 'Pusat Kurikulum dan Perbukuan', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 'Pusat Perbukuan', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(5, 'Bina Media Perintis', 'Medan', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 'Yudhistira', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(7, 'Grasindo', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(8, 'Intan Pariwara', 'Klaten', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(9, 'Yrama Widya', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(10, 'Gramedia Pustaka Utama', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(11, 'Tiga Serangkai', 'Solo', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(12, 'Quadra', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(13, 'Platinum', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(14, 'Mediatama', 'Surakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(15, 'Ganesha Exact', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(16, 'Bumi Aksara', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(17, 'Armico', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(18, 'Widya Duta Grafika', 'Surakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(19, 'Pustaka Setia', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(20, 'Remaja Rosdakarya', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(21, 'Sinar Baru Algensindo', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(22, 'Pakar Raya', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(23, 'Esis', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(24, 'Kanisius', 'Yogyakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(25, 'Pustaka Pelajar', 'Yogyakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(26, 'Gelora Aksara Pratama', 'Jakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(27, 'Rajawali Pers', 'Depok', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(28, 'Mizan', 'Bandung', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(29, 'Bentang Pustaka', 'Yogyakarta', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(30, 'Gema Insani', 'Depok', '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengarang`
--

CREATE TABLE `pengarang` (
  `id_pengarang` bigint(20) UNSIGNED NOT NULL,
  `nama_pengarang` varchar(150) NOT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `pengarang`
--

INSERT INTO `pengarang` (`id_pengarang`, `nama_pengarang`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'Tim Penulis', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(2, 'Ni Ketut Lasmi', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(3, 'Unggul Sudarmo', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(4, 'Irnaningtyas', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(5, 'Sylva Sagita', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(6, 'Ratna Hapsari', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(7, 'M. Adil', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(8, 'Yasinto Sindhu Priastomo', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(9, 'Alam S.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(10, 'Aristanti W.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(11, 'Kun Maryati', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(12, 'Juju Suryawati', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(13, 'Nina R. Suminar', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(14, 'B.K. Noormandiri', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(15, 'Tim Edukatif', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(16, 'Th. M. Sudarwati', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(17, 'Eudia Grace', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(18, 'Iman Santoso', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(19, 'Yuyus Kardiman, dkk.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(20, 'Sadi', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(21, 'Muhajir', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(22, 'Sugiyanto', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(23, 'Mujiyono', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(24, 'T. A. Prabarini Rahayu', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(25, 'R. A. A. Eka Nugroho', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(26, 'Probo Harjanti', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(27, 'Sapto Sayogo', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(28, 'Eka Permana', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(29, 'Hafidz Z. B.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(30, 'Ilham H. F.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(31, 'Pdt. Mariska Lauterboom, Ph.D.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(32, 'Dorkas Jami, M.Si.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(33, 'Pdt. Dr. Daniel Nuhamara, M.Th.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(34, 'Tidak tercantum pada cover', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(35, 'Kuntari', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(36, 'Kuswanto', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(37, 'Gunadi', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(38, 'Kristan', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(39, 'Sri Winarni, dkk.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(40, 'Deden H.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(41, 'Fitri D.', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(42, 'Milasari', '2026-12-04 14:20:57', '2026-12-04 14:20:57'),
(43, 'T. Sapto Sayogo', '2026-12-04 14:20:57', '2026-12-04 14:20:57');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengembalian`
--

CREATE TABLE `pengembalian` (
  `id_pengembalian` bigint(20) UNSIGNED NOT NULL,
  `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED NOT NULL,
  `tanggal_kembali` date NOT NULL,
  `hari_terlambat` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `kondisi_kembali` enum('Baik','Rusak Ringan','Rusak Berat','Hilang') NOT NULL DEFAULT 'Baik',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `pengembalian`
--

INSERT INTO `pengembalian` (`id_pengembalian`, `id_detail_peminjaman`, `id_user`, `tanggal_kembali`, `hari_terlambat`, `kondisi_kembali`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 2, '2026-12-01', 2, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(2, 2, 2, '2026-12-02', 3, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(3, 3, 2, '2026-12-03', 4, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(4, 4, 2, '2026-12-04', 5, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(5, 5, 2, '2026-12-01', 2, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(6, 6, 2, '2026-12-02', 3, 'Baik', '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(7, 7, 2, '2026-12-03', 4, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(8, 8, 2, '2026-12-04', 5, 'Rusak Berat', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(9, 9, 2, '2026-12-01', 2, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(10, 10, 2, '2026-12-02', 3, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(11, 11, 2, '2026-12-03', 4, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(12, 12, 2, '2026-12-04', 5, 'Hilang', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(13, 13, 2, '2026-12-01', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(14, 14, 2, '2026-12-02', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(15, 15, 2, '2026-12-03', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(16, 16, 2, '2026-12-04', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(17, 17, 2, '2026-12-01', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(18, 18, 2, '2026-12-02', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(19, 19, 2, '2026-12-03', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(20, 20, 2, '2026-12-04', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(21, 21, 2, '2026-12-01', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(22, 22, 2, '2026-12-02', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(23, 23, 2, '2026-12-03', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(24, 24, 2, '2026-12-04', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(25, 25, 2, '2026-12-01', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(26, 26, 2, '2026-12-02', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(27, 27, 2, '2026-12-03', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(28, 28, 2, '2026-12-04', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(29, 29, 2, '2026-12-01', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(30, 30, 2, '2026-12-02', 0, 'Baik', '2026-12-04 14:21:00', '2026-12-04 14:21:00'),
(31, 69, 5, '2026-12-10', 7, 'Baik', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(32, 70, 5, '2026-12-10', 7, 'Rusak Berat', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(33, 71, 5, '2026-12-10', 7, 'Hilang', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(34, 73, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:37:09', '2026-12-09 22:37:09'),
(37, 74, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:38:05', '2026-12-09 22:38:05'),
(39, 76, 5, '2026-12-10', 0, 'Rusak Ringan', '2026-12-09 22:38:06', '2026-12-09 22:38:06'),
(41, 77, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:46:45', '2026-12-09 22:46:45'),
(43, 79, 5, '2026-12-10', 0, 'Rusak Ringan', '2026-12-09 22:49:18', '2026-12-09 22:49:18'),
(48, 80, 5, '2026-12-10', 7, 'Baik', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(49, 81, 5, '2026-12-10', 7, 'Rusak Berat', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(50, 82, 5, '2026-12-10', 7, 'Hilang', '2026-12-09 22:52:08', '2026-12-09 22:52:08'),
(53, 84, 5, '2026-12-10', 7, 'Baik', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(54, 85, 5, '2026-12-10', 7, 'Rusak Berat', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(55, 86, 5, '2026-12-10', 7, 'Hilang', '2026-12-09 22:56:19', '2026-12-09 22:56:19'),
(57, 88, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:57:27', '2026-12-09 22:57:27'),
(59, 90, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:58:16', '2026-12-09 22:58:16'),
(61, 92, 5, '2026-12-10', 0, 'Rusak Ringan', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(62, 93, 5, '2026-12-10', 0, 'Baik', '2026-12-09 22:58:17', '2026-12-09 22:58:17'),
(64, 94, 5, '2026-12-10', 7, 'Baik', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(65, 95, 5, '2026-12-10', 7, 'Rusak Berat', '2026-12-09 23:04:10', '2026-12-09 23:04:10'),
(66, 96, 5, '2026-12-10', 7, 'Hilang', '2026-12-09 23:04:10', '2026-12-09 23:04:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `peran`
--

CREATE TABLE `peran` (
  `id_peran` bigint(20) UNSIGNED NOT NULL,
  `kode_peran` varchar(20) NOT NULL,
  `nama_peran` varchar(60) NOT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `peran`
--

INSERT INTO `peran` (`id_peran`, `kode_peran`, `nama_peran`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'ADMIN', 'Admin Perpustakaan', '2026-12-04 14:20:55', '2026-12-04 14:20:55'),
(2, 'KEPALA', 'Kepala Perpustakaan', '2026-12-04 14:20:55', '2026-12-04 14:20:55'),
(3, 'SISWA', 'Siswa', '2026-12-04 14:20:55', '2026-12-04 14:20:55');

-- --------------------------------------------------------

--
-- Struktur dari tabel `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `tahun_ajaran`
--

CREATE TABLE `tahun_ajaran` (
  `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL,
  `kode_tahun_ajaran` varchar(20) NOT NULL,
  `tanggal_mulai` date NOT NULL,
  `tanggal_selesai` date NOT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT 0,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ;

--
-- Dumping data untuk tabel `tahun_ajaran`
--

INSERT INTO `tahun_ajaran` (`id_tahun_ajaran`, `kode_tahun_ajaran`, `tanggal_mulai`, `tanggal_selesai`, `aktif`, `dibuat_pada`, `diubah_pada`) VALUES
(1, '2022/2023', '2022-07-15', '2023-06-30', 0, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(2, '2023/2024', '2023-07-15', '2024-06-30', 0, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(3, '2024/2025', '2024-07-15', '2025-06-30', 0, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(4, '2025/2026', '2025-07-15', '2026-06-30', 0, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(5, '2026/2027', '2026-07-15', '2027-06-30', 1, '2026-12-04 14:20:56', '2026-12-04 14:20:56');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `id_peran` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `no_hp` varchar(20) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT 1,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `id_peran`, `name`, `email`, `no_hp`, `password`, `aktif`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 2, 'Kepala Perpustakaan', 'kepala@perpus.test', '081234567800', '$2y$12$Obl7MRWQ1qtBKOEZBZfD4.P46/l2gMI.nLWUpIsHquGihU6yfIU2C', 1, NULL, '2026-12-04 14:20:55', '2026-12-04 14:20:55'),
(2, 1, 'Admin Perpustakaan', 'admin@perpus.test', '081234567801', '$2y$12$kn3ZVcXFm2SUm.9vRSzE0eKSLnVrH66EfdBHC6WrPIsiSbQDYxJ3O', 1, NULL, '2026-12-04 14:20:55', '2026-12-04 14:20:55'),
(3, 1, 'Nadia Puspitasari', 'nadia.puspitasari@perpus.test', '081234567802', '$2y$12$hwHgVLN5o2FIoYJLrBXR2uTR63LjAD74WS0/5A07QJjMjTC6.QWqe', 1, NULL, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(4, 1, 'Rizal Firmansyah', 'rizal.firmansyah@perpus.test', '081234567803', '$2y$12$qP4z2ysm7T7wbmQwVoLO.O2eoZ.cXPX80TDdaUd17g3ftL1S.0ZV2', 1, NULL, '2026-12-04 14:20:56', '2026-12-04 14:20:56'),
(5, 3, 'Alya Putri Maharani', 'siswa1@perpus.test', '08127000001', '$2y$12$7J3bKjYnW/sOIayfaL5YP.h3rwIWEEGLW0aR7vsdmj161X//pwqSC', 1, NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(6, 3, 'Bagas Pratama', 'siswa2@perpus.test', '08127000002', '$2y$12$m2fNbIdkiFRZ8sH0KBbrNO.tnMnibrtNRZURbzl3/.tc1X3X/KpU.', 1, NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59'),
(7, 3, 'Citra Lestari', 'siswa3@perpus.test', '08127000003', '$2y$12$7K86QkV9132VQ35bnmSDueD3NlWCrcAX1eRLGY4UnlWm.sVOL800y', 1, NULL, '2026-12-04 14:20:59', '2026-12-04 14:20:59');

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_eksemplar`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_eksemplar` (
`id_eksemplar` bigint(20) unsigned
,`kode_barcode` varchar(30)
,`kondisi` enum('Baik','Rusak Ringan','Rusak Berat','Hilang')
,`status` enum('Tersedia','Dipinjam','Dalam Perbaikan','Hilang')
,`id_buku` bigint(20) unsigned
,`judul` varchar(255)
,`nomor_panggil` varchar(40)
,`id_kategori` bigint(20) unsigned
,`nama_kategori` varchar(100)
,`kode_rak` varchar(30)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_keanggotaan`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_keanggotaan` (
`id_keanggotaan` bigint(20) unsigned
,`nomor_kartu` varchar(30)
,`status_keanggotaan` enum('Aktif','Nonaktif','Lulus')
,`id_anggota` bigint(20) unsigned
,`kode_anggota` varchar(20)
,`nis` varchar(20)
,`nama_anggota` varchar(120)
,`jenis_kelamin` enum('Laki-laki','Perempuan')
,`id_kelas` bigint(20) unsigned
,`nama_kelas` varchar(11)
,`id_tahun_ajaran` bigint(20) unsigned
,`kode_tahun_ajaran` varchar(20)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_kelas`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_kelas` (
`id_kelas` bigint(20) unsigned
,`id_tahun_ajaran` bigint(20) unsigned
,`kode_tahun_ajaran` varchar(20)
,`tingkat` enum('X','XI','XII')
,`kode_jurusan` enum('IPA','IPS')
,`nomor_rombel` tinyint(3) unsigned
,`nama_kelas` varchar(11)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_laporan_denda`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_laporan_denda` (
`id_denda` bigint(20) unsigned
,`id_pengembalian` bigint(20) unsigned
,`kode_peminjaman` varchar(30)
,`tanggal_kembali` date
,`nomor_kartu` varchar(30)
,`kode_anggota` varchar(20)
,`nis` varchar(20)
,`nama_anggota` varchar(120)
,`nama_kelas` varchar(11)
,`kode_barcode` varchar(30)
,`judul` varchar(255)
,`jenis_denda` enum('Terlambat','Rusak','Hilang')
,`jumlah_denda` int(10) unsigned
,`status_bayar` enum('Belum Dibayar','Dibayar')
,`tanggal_bayar` date
,`keterangan` varchar(255)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_peminjaman_aktif`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_peminjaman_aktif` (
`id_peminjaman` bigint(20) unsigned
,`kode_peminjaman` varchar(30)
,`tanggal_pinjam` date
,`id_keanggotaan` bigint(20) unsigned
,`nomor_kartu` varchar(30)
,`kode_anggota` varchar(20)
,`nis` varchar(20)
,`nama_anggota` varchar(120)
,`nama_kelas` varchar(11)
,`id_detail_peminjaman` bigint(20) unsigned
,`id_eksemplar` bigint(20) unsigned
,`kode_barcode` varchar(30)
,`id_buku` bigint(20) unsigned
,`judul` varchar(255)
,`tanggal_jatuh_tempo` date
,`hari_terlambat` decimal(7,0)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_pengembalian`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_pengembalian` (
`id_pengembalian` bigint(20) unsigned
,`id_detail_peminjaman` bigint(20) unsigned
,`id_peminjaman` bigint(20) unsigned
,`kode_peminjaman` varchar(30)
,`tanggal_pinjam` date
,`nomor_kartu` varchar(30)
,`kode_anggota` varchar(20)
,`nis` varchar(20)
,`nama_anggota` varchar(120)
,`nama_kelas` varchar(11)
,`kode_barcode` varchar(30)
,`id_buku` bigint(20) unsigned
,`judul` varchar(255)
,`tanggal_jatuh_tempo` date
,`tanggal_kembali` date
,`hari_terlambat` smallint(5) unsigned
,`kondisi_kembali` enum('Baik','Rusak Ringan','Rusak Berat','Hilang')
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_rekap_denda_status`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_rekap_denda_status` (
`jenis_denda` enum('Terlambat','Rusak','Hilang')
,`status_bayar` enum('Belum Dibayar','Dibayar')
,`jumlah_transaksi` bigint(21)
,`total_rupiah` decimal(32,0)
);

-- --------------------------------------------------------

--
-- Struktur untuk view `v_eksemplar`
--
DROP TABLE IF EXISTS `v_eksemplar`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_eksemplar`  AS SELECT `e`.`id_eksemplar` AS `id_eksemplar`, `e`.`kode_barcode` AS `kode_barcode`, `e`.`kondisi` AS `kondisi`, `e`.`status` AS `status`, `b`.`id_buku` AS `id_buku`, `b`.`judul` AS `judul`, `b`.`nomor_panggil` AS `nomor_panggil`, `k`.`id_kategori` AS `id_kategori`, `k`.`nama_kategori` AS `nama_kategori`, `k`.`rak` AS `kode_rak` FROM ((`eksemplar` `e` join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) join `kategori` `k` on(`k`.`id_kategori` = `b`.`id_kategori`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_keanggotaan`
--
DROP TABLE IF EXISTS `v_keanggotaan`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_keanggotaan`  AS SELECT `ka`.`id_keanggotaan` AS `id_keanggotaan`, `ka`.`nomor_kartu` AS `nomor_kartu`, `ka`.`status` AS `status_keanggotaan`, `a`.`id_anggota` AS `id_anggota`, `a`.`kode_anggota` AS `kode_anggota`, `a`.`nis` AS `nis`, `a`.`nama` AS `nama_anggota`, `a`.`jenis_kelamin` AS `jenis_kelamin`, `k`.`id_kelas` AS `id_kelas`, concat(`k`.`tingkat`,' ',`k`.`jurusan`,' ',`k`.`nomor_rombel`) AS `nama_kelas`, `ta`.`id_tahun_ajaran` AS `id_tahun_ajaran`, `ta`.`kode_tahun_ajaran` AS `kode_tahun_ajaran` FROM (((`keanggotaan` `ka` join `anggota` `a` on(`a`.`id_anggota` = `ka`.`id_anggota`)) join `kelas` `k` on(`k`.`id_kelas` = `ka`.`id_kelas`)) join `tahun_ajaran` `ta` on(`ta`.`id_tahun_ajaran` = `ka`.`id_tahun_ajaran`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_kelas`
--
DROP TABLE IF EXISTS `v_kelas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_kelas`  AS SELECT `k`.`id_kelas` AS `id_kelas`, `k`.`id_tahun_ajaran` AS `id_tahun_ajaran`, `ta`.`kode_tahun_ajaran` AS `kode_tahun_ajaran`, `k`.`tingkat` AS `tingkat`, `k`.`jurusan` AS `kode_jurusan`, `k`.`nomor_rombel` AS `nomor_rombel`, concat(`k`.`tingkat`,' ',`k`.`jurusan`,' ',`k`.`nomor_rombel`) AS `nama_kelas` FROM (`kelas` `k` join `tahun_ajaran` `ta` on(`ta`.`id_tahun_ajaran` = `k`.`id_tahun_ajaran`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_laporan_denda`
--
DROP TABLE IF EXISTS `v_laporan_denda`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_laporan_denda`  AS SELECT `d`.`id_denda` AS `id_denda`, `d`.`id_pengembalian` AS `id_pengembalian`, `p`.`kode_peminjaman` AS `kode_peminjaman`, `pg`.`tanggal_kembali` AS `tanggal_kembali`, `va`.`nomor_kartu` AS `nomor_kartu`, `va`.`kode_anggota` AS `kode_anggota`, `va`.`nis` AS `nis`, `va`.`nama_anggota` AS `nama_anggota`, `va`.`nama_kelas` AS `nama_kelas`, `e`.`kode_barcode` AS `kode_barcode`, `b`.`judul` AS `judul`, `d`.`jenis_denda` AS `jenis_denda`, `d`.`jumlah_denda` AS `jumlah_denda`, `d`.`status_bayar` AS `status_bayar`, `d`.`tanggal_bayar` AS `tanggal_bayar`, `d`.`keterangan` AS `keterangan` FROM ((((((`denda` `d` join `pengembalian` `pg` on(`pg`.`id_pengembalian` = `d`.`id_pengembalian`)) join `detail_peminjaman` `dp` on(`dp`.`id_detail_peminjaman` = `pg`.`id_detail_peminjaman`)) join `peminjaman` `p` on(`p`.`id_peminjaman` = `dp`.`id_peminjaman`)) join `v_keanggotaan` `va` on(`va`.`id_keanggotaan` = `p`.`id_keanggotaan`)) join `eksemplar` `e` on(`e`.`id_eksemplar` = `dp`.`id_eksemplar`)) join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_peminjaman_aktif`
--
DROP TABLE IF EXISTS `v_peminjaman_aktif`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_peminjaman_aktif`  AS SELECT `p`.`id_peminjaman` AS `id_peminjaman`, `p`.`kode_peminjaman` AS `kode_peminjaman`, `p`.`tanggal_pinjam` AS `tanggal_pinjam`, `va`.`id_keanggotaan` AS `id_keanggotaan`, `va`.`nomor_kartu` AS `nomor_kartu`, `va`.`kode_anggota` AS `kode_anggota`, `va`.`nis` AS `nis`, `va`.`nama_anggota` AS `nama_anggota`, `va`.`nama_kelas` AS `nama_kelas`, `dp`.`id_detail_peminjaman` AS `id_detail_peminjaman`, `dp`.`id_eksemplar` AS `id_eksemplar`, `e`.`kode_barcode` AS `kode_barcode`, `b`.`id_buku` AS `id_buku`, `b`.`judul` AS `judul`, `dp`.`tanggal_jatuh_tempo` AS `tanggal_jatuh_tempo`, greatest(to_days(curdate()) - to_days(`dp`.`tanggal_jatuh_tempo`) - coalesce(`a`.`hari_toleransi`,0),0) AS `hari_terlambat` FROM ((((((`peminjaman` `p` join `detail_peminjaman` `dp` on(`dp`.`id_peminjaman` = `p`.`id_peminjaman`)) join `eksemplar` `e` on(`e`.`id_eksemplar` = `dp`.`id_eksemplar`)) join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) join `v_keanggotaan` `va` on(`va`.`id_keanggotaan` = `p`.`id_keanggotaan`)) join `aturan_sirkulasi` `a` on(`a`.`id_aturan_sirkulasi` = `dp`.`id_aturan_sirkulasi`)) left join `pengembalian` `pg` on(`pg`.`id_detail_peminjaman` = `dp`.`id_detail_peminjaman`)) WHERE `pg`.`id_pengembalian` is null ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_pengembalian`
--
DROP TABLE IF EXISTS `v_pengembalian`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_pengembalian`  AS SELECT `pg`.`id_pengembalian` AS `id_pengembalian`, `pg`.`id_detail_peminjaman` AS `id_detail_peminjaman`, `p`.`id_peminjaman` AS `id_peminjaman`, `p`.`kode_peminjaman` AS `kode_peminjaman`, `p`.`tanggal_pinjam` AS `tanggal_pinjam`, `va`.`nomor_kartu` AS `nomor_kartu`, `va`.`kode_anggota` AS `kode_anggota`, `va`.`nis` AS `nis`, `va`.`nama_anggota` AS `nama_anggota`, `va`.`nama_kelas` AS `nama_kelas`, `e`.`kode_barcode` AS `kode_barcode`, `b`.`id_buku` AS `id_buku`, `b`.`judul` AS `judul`, `dp`.`tanggal_jatuh_tempo` AS `tanggal_jatuh_tempo`, `pg`.`tanggal_kembali` AS `tanggal_kembali`, `pg`.`hari_terlambat` AS `hari_terlambat`, `pg`.`kondisi_kembali` AS `kondisi_kembali` FROM (((((`pengembalian` `pg` join `detail_peminjaman` `dp` on(`dp`.`id_detail_peminjaman` = `pg`.`id_detail_peminjaman`)) join `peminjaman` `p` on(`p`.`id_peminjaman` = `dp`.`id_peminjaman`)) join `v_keanggotaan` `va` on(`va`.`id_keanggotaan` = `p`.`id_keanggotaan`)) join `eksemplar` `e` on(`e`.`id_eksemplar` = `dp`.`id_eksemplar`)) join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_rekap_denda_status`
--
DROP TABLE IF EXISTS `v_rekap_denda_status`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_rekap_denda_status`  AS SELECT `denda`.`jenis_denda` AS `jenis_denda`, `denda`.`status_bayar` AS `status_bayar`, count(0) AS `jumlah_transaksi`, sum(`denda`.`jumlah_denda`) AS `total_rupiah` FROM `denda` GROUP BY `denda`.`jenis_denda`, `denda`.`status_bayar` ;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `anggota`
--
ALTER TABLE `anggota`
  ADD PRIMARY KEY (`id_anggota`),
  ADD UNIQUE KEY `anggota_kode_anggota_unique` (`kode_anggota`),
  ADD UNIQUE KEY `anggota_nis_unique` (`nis`),
  ADD UNIQUE KEY `anggota_id_user_unique` (`id_user`);

--
-- Indeks untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  ADD PRIMARY KEY (`id_aturan_sirkulasi`),
  ADD KEY `aturan_sirkulasi_id_user_foreign` (`id_user`);

--
-- Indeks untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`id_audit_log`),
  ADD KEY `audit_log_id_user_foreign` (`id_user`),
  ADD KEY `audit_log_aksi_index` (`aksi`);

--
-- Indeks untuk tabel `buku`
--
ALTER TABLE `buku`
  ADD PRIMARY KEY (`id_buku`),
  ADD KEY `buku_id_kategori_foreign` (`id_kategori`),
  ADD KEY `buku_id_penerbit_foreign` (`id_penerbit`),
  ADD KEY `buku_id_jenis_koleksi_foreign` (`id_jenis_koleksi`),
  ADD KEY `buku_judul_index` (`judul`);

--
-- Indeks untuk tabel `buku_pengarang`
--
ALTER TABLE `buku_pengarang`
  ADD PRIMARY KEY (`id_buku`,`id_pengarang`),
  ADD KEY `buku_pengarang_id_pengarang_foreign` (`id_pengarang`);

--
-- Indeks untuk tabel `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indeks untuk tabel `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indeks untuk tabel `denda`
--
ALTER TABLE `denda`
  ADD PRIMARY KEY (`id_denda`),
  ADD UNIQUE KEY `uq_denda_jenis` (`id_pengembalian`,`jenis_denda`),
  ADD UNIQUE KEY `uq_denda_peng_jenis` (`id_pengembalian`,`jenis_denda`),
  ADD KEY `denda_id_pengembalian_foreign` (`id_pengembalian`),
  ADD KEY `denda_id_user_foreign` (`id_user`),
  ADD KEY `denda_status_bayar_index` (`status_bayar`);

--
-- Indeks untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  ADD PRIMARY KEY (`id_detail_peminjaman`),
  ADD UNIQUE KEY `detail_peminjaman_id_peminjaman_id_eksemplar_unique` (`id_peminjaman`,`id_eksemplar`),
  ADD KEY `detail_peminjaman_id_eksemplar_foreign` (`id_eksemplar`),
  ADD KEY `detail_peminjaman_id_aturan_sirkulasi_foreign` (`id_aturan_sirkulasi`),
  ADD KEY `idx_detail_jatuh_tempo` (`tanggal_jatuh_tempo`),
  ADD KEY `idx_dp_jatuh_tempo` (`tanggal_jatuh_tempo`);

--
-- Indeks untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  ADD PRIMARY KEY (`id_eksemplar`),
  ADD UNIQUE KEY `eksemplar_kode_barcode_unique` (`kode_barcode`),
  ADD KEY `eksemplar_id_buku_foreign` (`id_buku`),
  ADD KEY `idx_eksemplar_status` (`status`);

--
-- Indeks untuk tabel `jenis_koleksi`
--
ALTER TABLE `jenis_koleksi`
  ADD PRIMARY KEY (`id_jenis_koleksi`),
  ADD UNIQUE KEY `jenis_koleksi_nama_jenis_unique` (`nama_jenis`);

--
-- Indeks untuk tabel `kategori`
--
ALTER TABLE `kategori`
  ADD PRIMARY KEY (`id_kategori`),
  ADD UNIQUE KEY `kategori_kode_kategori_unique` (`kode_kategori`),
  ADD UNIQUE KEY `kategori_nama_kategori_unique` (`nama_kategori`);

--
-- Indeks untuk tabel `keanggotaan`
--
ALTER TABLE `keanggotaan`
  ADD PRIMARY KEY (`id_keanggotaan`),
  ADD UNIQUE KEY `keanggotaan_id_anggota_id_tahun_ajaran_unique` (`id_anggota`,`id_tahun_ajaran`),
  ADD UNIQUE KEY `keanggotaan_nomor_kartu_unique` (`nomor_kartu`),
  ADD KEY `keanggotaan_id_tahun_ajaran_foreign` (`id_tahun_ajaran`),
  ADD KEY `keanggotaan_id_kelas_foreign` (`id_kelas`),
  ADD KEY `idx_keanggotaan_status` (`status`);

--
-- Indeks untuk tabel `kelas`
--
ALTER TABLE `kelas`
  ADD PRIMARY KEY (`id_kelas`),
  ADD UNIQUE KEY `kelas_id_tahun_ajaran_tingkat_jurusan_nomor_rombel_unique` (`id_tahun_ajaran`,`tingkat`,`jurusan`,`nomor_rombel`);

--
-- Indeks untuk tabel `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD PRIMARY KEY (`id_peminjaman`),
  ADD UNIQUE KEY `peminjaman_kode_peminjaman_unique` (`kode_peminjaman`),
  ADD KEY `peminjaman_id_keanggotaan_foreign` (`id_keanggotaan`),
  ADD KEY `peminjaman_id_user_foreign` (`id_user`),
  ADD KEY `peminjaman_tanggal_pinjam_index` (`tanggal_pinjam`);

--
-- Indeks untuk tabel `penerbit`
--
ALTER TABLE `penerbit`
  ADD PRIMARY KEY (`id_penerbit`),
  ADD UNIQUE KEY `penerbit_nama_penerbit_unique` (`nama_penerbit`);

--
-- Indeks untuk tabel `pengarang`
--
ALTER TABLE `pengarang`
  ADD PRIMARY KEY (`id_pengarang`),
  ADD UNIQUE KEY `pengarang_nama_pengarang_unique` (`nama_pengarang`);

--
-- Indeks untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  ADD PRIMARY KEY (`id_pengembalian`),
  ADD UNIQUE KEY `pengembalian_id_detail_peminjaman_unique` (`id_detail_peminjaman`),
  ADD KEY `pengembalian_id_user_foreign` (`id_user`),
  ADD KEY `pengembalian_tanggal_kembali_index` (`tanggal_kembali`);

--
-- Indeks untuk tabel `peran`
--
ALTER TABLE `peran`
  ADD PRIMARY KEY (`id_peran`),
  ADD UNIQUE KEY `peran_kode_peran_unique` (`kode_peran`);

--
-- Indeks untuk tabel `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indeks untuk tabel `tahun_ajaran`
--
ALTER TABLE `tahun_ajaran`
  ADD PRIMARY KEY (`id_tahun_ajaran`),
  ADD UNIQUE KEY `tahun_ajaran_kode_tahun_ajaran_unique` (`kode_tahun_ajaran`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD KEY `users_id_peran_foreign` (`id_peran`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `anggota`
--
ALTER TABLE `anggota`
  MODIFY `id_anggota` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  MODIFY `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `id_audit_log` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `buku`
--
ALTER TABLE `buku`
  MODIFY `id_buku` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `denda`
--
ALTER TABLE `denda`
  MODIFY `id_denda` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  MODIFY `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=99;

--
-- AUTO_INCREMENT untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  MODIFY `id_eksemplar` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=417;

--
-- AUTO_INCREMENT untuk tabel `jenis_koleksi`
--
ALTER TABLE `jenis_koleksi`
  MODIFY `id_jenis_koleksi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `kategori`
--
ALTER TABLE `kategori`
  MODIFY `id_kategori` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `keanggotaan`
--
ALTER TABLE `keanggotaan`
  MODIFY `id_keanggotaan` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- AUTO_INCREMENT untuk tabel `kelas`
--
ALTER TABLE `kelas`
  MODIFY `id_kelas` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  MODIFY `id_peminjaman` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=87;

--
-- AUTO_INCREMENT untuk tabel `penerbit`
--
ALTER TABLE `penerbit`
  MODIFY `id_penerbit` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `pengarang`
--
ALTER TABLE `pengarang`
  MODIFY `id_pengarang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

--
-- AUTO_INCREMENT untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  MODIFY `id_pengembalian` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=69;

--
-- AUTO_INCREMENT untuk tabel `peran`
--
ALTER TABLE `peran`
  MODIFY `id_peran` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `tahun_ajaran`
--
ALTER TABLE `tahun_ajaran`
  MODIFY `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `anggota`
--
ALTER TABLE `anggota`
  ADD CONSTRAINT `anggota_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  ADD CONSTRAINT `aturan_sirkulasi_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `audit_log_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `buku`
--
ALTER TABLE `buku`
  ADD CONSTRAINT `buku_id_jenis_koleksi_foreign` FOREIGN KEY (`id_jenis_koleksi`) REFERENCES `jenis_koleksi` (`id_jenis_koleksi`),
  ADD CONSTRAINT `buku_id_kategori_foreign` FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`),
  ADD CONSTRAINT `buku_id_penerbit_foreign` FOREIGN KEY (`id_penerbit`) REFERENCES `penerbit` (`id_penerbit`);

--
-- Ketidakleluasaan untuk tabel `buku_pengarang`
--
ALTER TABLE `buku_pengarang`
  ADD CONSTRAINT `buku_pengarang_id_buku_foreign` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE,
  ADD CONSTRAINT `buku_pengarang_id_pengarang_foreign` FOREIGN KEY (`id_pengarang`) REFERENCES `pengarang` (`id_pengarang`);

--
-- Ketidakleluasaan untuk tabel `denda`
--
ALTER TABLE `denda`
  ADD CONSTRAINT `denda_id_pengembalian_foreign` FOREIGN KEY (`id_pengembalian`) REFERENCES `pengembalian` (`id_pengembalian`),
  ADD CONSTRAINT `denda_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  ADD CONSTRAINT `detail_peminjaman_id_aturan_sirkulasi_foreign` FOREIGN KEY (`id_aturan_sirkulasi`) REFERENCES `aturan_sirkulasi` (`id_aturan_sirkulasi`),
  ADD CONSTRAINT `detail_peminjaman_id_eksemplar_foreign` FOREIGN KEY (`id_eksemplar`) REFERENCES `eksemplar` (`id_eksemplar`),
  ADD CONSTRAINT `detail_peminjaman_id_peminjaman_foreign` FOREIGN KEY (`id_peminjaman`) REFERENCES `peminjaman` (`id_peminjaman`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  ADD CONSTRAINT `eksemplar_id_buku_foreign` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `keanggotaan`
--
ALTER TABLE `keanggotaan`
  ADD CONSTRAINT `keanggotaan_id_anggota_foreign` FOREIGN KEY (`id_anggota`) REFERENCES `anggota` (`id_anggota`) ON DELETE CASCADE,
  ADD CONSTRAINT `keanggotaan_id_kelas_foreign` FOREIGN KEY (`id_kelas`) REFERENCES `kelas` (`id_kelas`),
  ADD CONSTRAINT `keanggotaan_id_tahun_ajaran_foreign` FOREIGN KEY (`id_tahun_ajaran`) REFERENCES `tahun_ajaran` (`id_tahun_ajaran`);

--
-- Ketidakleluasaan untuk tabel `kelas`
--
ALTER TABLE `kelas`
  ADD CONSTRAINT `kelas_id_tahun_ajaran_foreign` FOREIGN KEY (`id_tahun_ajaran`) REFERENCES `tahun_ajaran` (`id_tahun_ajaran`);

--
-- Ketidakleluasaan untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD CONSTRAINT `peminjaman_id_keanggotaan_foreign` FOREIGN KEY (`id_keanggotaan`) REFERENCES `keanggotaan` (`id_keanggotaan`),
  ADD CONSTRAINT `peminjaman_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  ADD CONSTRAINT `pengembalian_id_detail_peminjaman_foreign` FOREIGN KEY (`id_detail_peminjaman`) REFERENCES `detail_peminjaman` (`id_detail_peminjaman`),
  ADD CONSTRAINT `pengembalian_id_user_foreign` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_id_peran_foreign` FOREIGN KEY (`id_peran`) REFERENCES `peran` (`id_peran`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
