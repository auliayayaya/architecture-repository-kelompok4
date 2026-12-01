-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 01 Des 2026 pada 10.10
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
-- Database: `pustakaa_nusa`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `anggota`
--

CREATE TABLE `anggota` (
  `id_anggota` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Akun login (opsional)',
  `kode_anggota` varchar(20) NOT NULL,
  `nis` varchar(20) NOT NULL,
  `nama` varchar(120) NOT NULL,
  `jenis_kelamin` enum('Laki-laki','Perempuan') NOT NULL,
  `alamat` text DEFAULT NULL,
  `foto_kartu` varchar(255) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data pribadi siswa (tetap)';

--
-- Dumping data untuk tabel `anggota`
--

INSERT INTO `anggota` (`id_anggota`, `id_user`, `kode_anggota`, `nis`, `nama`, `jenis_kelamin`, `alamat`, `foto_kartu`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 5, 'AGT-0001', '26000001', 'Alya Putri Maharani', 'Perempuan', 'Jl. Depati Parbo, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(2, 6, 'AGT-0002', '26000002', 'Bagas Pratama', 'Laki-laki', 'Jl. Abdul Rahman Saleh, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(3, 7, 'AGT-0003', '26000003', 'Citra Lestari', 'Perempuan', 'Jl. Depati Parbo, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(4, NULL, 'AGT-0004', '26000004', 'Kezia Wijaya', 'Perempuan', 'Jl. Ahmad Yani, Thehok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(5, NULL, 'AGT-0005', '26000005', 'Farhan Hakim', 'Laki-laki', 'Jl. Kol. Amir Hamzah, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(6, NULL, 'AGT-0006', '26000006', 'Arif Lestari', 'Laki-laki', 'Jl. Ahmad Yani, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(7, NULL, 'AGT-0007', '26000007', 'Maya Pohan', 'Perempuan', 'Jl. Ahmad Yani, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(8, NULL, 'AGT-0008', '26000008', 'Dewi Siregar', 'Perempuan', 'Jl. Pangeran Hidayat, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(9, NULL, 'AGT-0009', '26000009', 'Yuni Purba', 'Perempuan', 'Jl. Halim Perdanakusuma, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(10, NULL, 'AGT-0010', '26000010', 'Aulia Pohan', 'Perempuan', 'Jl. Hayam Wuruk, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(11, NULL, 'AGT-0011', '26000011', 'Ayu Nugroho', 'Perempuan', 'Jl. Sultan Thaha, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(12, NULL, 'AGT-0012', '26000012', 'Gilang Pohan', 'Laki-laki', 'Jl. Depati Parbo, Telanaipura', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(13, NULL, 'AGT-0013', '26000013', 'Intan Dalimunthe', 'Perempuan', 'Jl. Sungai Asam, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(14, NULL, 'AGT-0014', '26000014', 'Gilang Saputra', 'Laki-laki', 'Jl. Pahlawan, Kenali Asam Bawah', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(15, NULL, 'AGT-0015', '26000015', 'Sari Maulana', 'Perempuan', 'Jl. Abdul Rahman Saleh, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(16, NULL, 'AGT-0016', '26000016', 'Maya Simanjuntak', 'Perempuan', 'Jl. Kapten Pattimura, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(17, NULL, 'AGT-0017', '26000017', 'Adit Rahmawati', 'Laki-laki', 'Jl. Hayam Wuruk, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(18, NULL, 'AGT-0018', '26000018', 'Ilham Harahap', 'Laki-laki', 'Jl. Kol. Amir Hamzah, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(19, NULL, 'AGT-0019', '26000019', 'Daffa Rahmawati', 'Laki-laki', 'Jl. Sungai Asam, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(20, NULL, 'AGT-0020', '26000020', 'Hana Siregar', 'Perempuan', 'Jl. Halim Perdanakusuma, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(21, NULL, 'AGT-0021', '26000021', 'Luthfi Nugroho', 'Laki-laki', 'Jl. Lingkar Barat, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(22, NULL, 'AGT-0022', '26000022', 'Lia Wijaya', 'Perempuan', 'Jl. Hayam Wuruk, Paal Lima', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(23, NULL, 'AGT-0023', '26000023', 'Tika Situmorang', 'Perempuan', 'Jl. Kapten Pattimura, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(24, NULL, 'AGT-0024', '26000024', 'Fikri Ginting', 'Laki-laki', 'Jl. Kapten Pattimura, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(25, NULL, 'AGT-0025', '26000025', 'Putri Rahmawati', 'Perempuan', 'Jl. Ahmad Yani, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(26, NULL, 'AGT-0026', '26000026', 'Farhan Dalimunthe', 'Laki-laki', 'Jl. Pangeran Hidayat, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(27, NULL, 'AGT-0027', '26000027', 'Anisa Situmorang', 'Perempuan', 'Jl. Kol. Amir Hamzah, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(28, NULL, 'AGT-0028', '26000028', 'Rizky Rahmawati', 'Laki-laki', 'Jl. Pangeran Hidayat, Beliung', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(29, NULL, 'AGT-0029', '26000029', 'Revan Hasibuan', 'Laki-laki', 'Jl. Depati Parbo, Pasir Putih', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(30, NULL, 'AGT-0030', '26000030', 'Mira Wijaya', 'Perempuan', 'Jl. Depati Parbo, Thehok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(31, NULL, 'AGT-0031', '26000031', 'Faris Ginting', 'Laki-laki', 'Jl. Hayam Wuruk, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(32, NULL, 'AGT-0032', '26000032', 'Revan Ginting', 'Laki-laki', 'Jl. Depati Parbo, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(33, NULL, 'AGT-0033', '26000033', 'Hanif Siregar', 'Laki-laki', 'Jl. Sungai Asam, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(34, NULL, 'AGT-0034', '26000034', 'Intan Hasibuan', 'Perempuan', 'Jl. Halim Perdanakusuma, Telanaipura', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(35, NULL, 'AGT-0035', '26000035', 'Anisa Pratama', 'Perempuan', 'Jl. Sultan Thaha, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(36, NULL, 'AGT-0036', '26000036', 'Farhan Situmorang', 'Laki-laki', 'Jl. Ahmad Yani, Paal Lima', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(37, NULL, 'AGT-0037', '26000037', 'Gita Rahmawati', 'Perempuan', 'Jl. Lingkar Barat, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(38, NULL, 'AGT-0038', '26000038', 'Anisa Hasibuan', 'Perempuan', 'Jl. Hayam Wuruk, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(39, NULL, 'AGT-0039', '26000039', 'Rara Rahmawati', 'Perempuan', 'Jl. Halim Perdanakusuma, Paal Lima', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(40, NULL, 'AGT-0040', '26000040', 'Kezia Pohan', 'Perempuan', 'Jl. Kapten Pattimura, Pasir Putih', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(41, NULL, 'AGT-0041', '26000041', 'Putri Harahap', 'Perempuan', 'Jl. Abdul Rahman Saleh, Thehok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(42, NULL, 'AGT-0042', '26000042', 'Farhan Purba', 'Laki-laki', 'Jl. Lingkar Barat, Simpang III Sipin', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(43, NULL, 'AGT-0043', '26000043', 'Dimas Ginting', 'Laki-laki', 'Jl. Halim Perdanakusuma, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(44, NULL, 'AGT-0044', '26000044', 'Tika Purba', 'Perempuan', 'Jl. Hayam Wuruk, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(45, NULL, 'AGT-0045', '26000045', 'Bayu Hasibuan', 'Laki-laki', 'Jl. Depati Parbo, Kenali Asam Bawah', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(46, NULL, 'AGT-0046', '26000046', 'Rizky Simanjuntak', 'Laki-laki', 'Jl. Ahmad Yani, Thehok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(47, NULL, 'AGT-0047', '26000047', 'Haikal Batubara', 'Laki-laki', 'Jl. Hayam Wuruk, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(48, NULL, 'AGT-0048', '26000048', 'Putri Dalimunthe', 'Perempuan', 'Jl. Halim Perdanakusuma, Mayang Mangurai', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(49, NULL, 'AGT-0049', '23000049', 'Kezia Susanto', 'Perempuan', 'Jl. Abdul Rahman Saleh, Telanaipura', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(50, NULL, 'AGT-0050', '23000050', 'Dedi Susanto', 'Laki-laki', 'Jl. Ahmad Yani, Kenali Besar', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(51, NULL, 'AGT-0051', '23000051', 'Rani Lestari', 'Perempuan', 'Jl. Kapten Pattimura, Telanaipura', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(52, NULL, 'AGT-0052', '23000052', 'Bayu Maulana', 'Laki-laki', 'Jl. Sultan Thaha, Pasir Putih', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(53, NULL, 'AGT-0053', '23000053', 'Fitri Batubara', 'Perempuan', 'Jl. Sungai Asam, Paal Lima', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(54, NULL, 'AGT-0054', '23000054', 'Naufal Nugroho', 'Laki-laki', 'Jl. Hayam Wuruk, Legok', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(55, NULL, 'AGT-0055', '23000055', 'Farhan Pratama', 'Laki-laki', 'Jl. Ahmad Yani, Pasir Putih', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(56, NULL, 'AGT-0056', '23000056', 'Intan Rahmawati', 'Perempuan', 'Jl. Abdul Rahman Saleh, Selamat', NULL, '2026-11-27 03:01:11', '2026-11-27 03:01:11');

-- --------------------------------------------------------

--
-- Struktur dari tabel `aturan_sirkulasi`
--

CREATE TABLE `aturan_sirkulasi` (
  `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Petugas yang membuat aturan',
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Parameter peminjaman & tarif denda';

--
-- Dumping data untuk tabel `aturan_sirkulasi`
--

INSERT INTO `aturan_sirkulasi` (`id_aturan_sirkulasi`, `id_user`, `nama_aturan`, `masa_pinjam_hari`, `hari_toleransi`, `maks_buku_pinjam`, `tarif_denda_per_hari`, `denda_maksimal`, `denda_rusak`, `denda_hilang`, `aktif`, `dibuat_pada`, `diubah_pada`) VALUES
(1, NULL, 'Aturan Standar Siswa', 7, 0, 3, 2000, 50000, 25000, 75000, 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Log aktivitas (catatan historis, bukan data master)';

--
-- Dumping data untuk tabel `audit_log`
--

INSERT INTO `audit_log` (`id_audit_log`, `id_user`, `aksi`, `nama_tabel`, `id_data`, `keterangan`, `ip_address`, `dibuat_pada`) VALUES
(1, 4, 'tambah', 'pengembalian', '6', 'Pengembalian eksemplar B000006-03', '127.0.0.1', '2026-09-08 06:13:00'),
(2, 2, 'tambah', 'pengembalian', '1', 'Pengembalian eksemplar B000028-02', '127.0.0.1', '2026-09-11 06:12:00'),
(3, 2, 'tambah', 'pengembalian', '8', 'Pengembalian eksemplar B000033-04', '127.0.0.1', '2026-09-11 06:55:00'),
(4, 4, 'tambah', 'pengembalian', '7', 'Pengembalian eksemplar B000039-02', '127.0.0.1', '2026-09-12 06:15:00'),
(5, 3, 'tambah', 'pengembalian', '10', 'Pengembalian eksemplar B000011-03', '127.0.0.1', '2026-09-12 06:15:00'),
(6, 3, 'tambah', 'pengembalian', '9', 'Pengembalian eksemplar B000022-03', '127.0.0.1', '2026-09-14 06:00:00'),
(7, 3, 'tambah', 'pengembalian', '4', 'Pengembalian eksemplar B000030-04', '127.0.0.1', '2026-09-16 06:25:00'),
(8, 3, 'tambah', 'pengembalian', '2', 'Pengembalian eksemplar B000001-04', '127.0.0.1', '2026-09-17 06:54:00'),
(9, 4, 'ubah', 'denda', '3', 'Status denda: Dibayar', '127.0.0.1', '2026-09-18 03:00:00'),
(10, 3, 'ubah', 'denda', '4', 'Status denda: Dibayar', '127.0.0.1', '2026-09-18 03:00:00'),
(11, 4, 'tambah', 'pengembalian', '3', 'Pengembalian eksemplar B000025-01', '127.0.0.1', '2026-09-18 06:45:00'),
(12, 3, 'tambah', 'pengembalian', '11', 'Pengembalian eksemplar B000011-01', '127.0.0.1', '2026-09-18 06:55:00'),
(13, 3, 'ubah', 'denda', '2', 'Status denda: Dibayar', '127.0.0.1', '2026-09-19 03:00:00'),
(14, 3, 'tambah', 'pengembalian', '5', 'Pengembalian eksemplar B000024-01', '127.0.0.1', '2026-09-19 06:47:00'),
(15, 3, 'ubah', 'denda', '6', 'Status denda: Dibayar', '127.0.0.1', '2026-09-20 03:00:00'),
(16, 3, 'ubah', 'denda', '8', 'Status denda: Dibayar', '127.0.0.1', '2026-09-20 03:00:00'),
(17, 4, 'tambah', 'pengembalian', '12', 'Pengembalian eksemplar B000031-02', '127.0.0.1', '2026-09-22 06:34:00'),
(18, 4, 'login', 'users', '4', 'Login berhasil', '127.0.0.1', '2026-09-24 01:06:00'),
(19, 4, 'ubah', 'denda', '7', 'Status denda: Dibayar', '127.0.0.1', '2026-09-24 03:00:00'),
(20, 4, 'logout', 'users', '4', 'Logout', '127.0.0.1', '2026-09-24 08:06:00'),
(21, 3, 'login', 'users', '3', 'Login berhasil', '127.0.0.1', '2026-09-28 01:04:00'),
(22, 3, 'logout', 'users', '3', 'Logout', '127.0.0.1', '2026-09-28 08:29:00'),
(23, 2, 'login', 'users', '2', 'Login berhasil', '127.0.0.1', '2026-10-03 01:17:00'),
(24, 2, 'logout', 'users', '2', 'Logout', '127.0.0.1', '2026-10-03 08:37:00'),
(25, 2, 'login', 'users', '2', 'Login berhasil', '127.0.0.1', '2026-10-12 01:24:00'),
(26, 2, 'logout', 'users', '2', 'Logout', '127.0.0.1', '2026-10-12 08:37:00'),
(27, 2, 'login', 'users', '2', 'Login berhasil', '127.0.0.1', '2026-10-22 01:11:00'),
(28, 2, 'logout', 'users', '2', 'Logout', '127.0.0.1', '2026-10-22 08:20:00'),
(29, 2, 'login', 'users', '2', 'Login berhasil', '127.0.0.1', '2026-10-23 01:35:00'),
(30, 2, 'logout', 'users', '2', 'Logout', '127.0.0.1', '2026-10-23 08:35:00'),
(31, 4, 'login', 'users', '4', 'Login berhasil', '127.0.0.1', '2026-10-28 01:27:00'),
(32, 4, 'logout', 'users', '4', 'Logout', '127.0.0.1', '2026-10-28 08:37:00'),
(33, 4, 'login', 'users', '4', 'Login berhasil', '127.0.0.1', '2026-11-06 01:04:00'),
(34, 4, 'logout', 'users', '4', 'Logout', '127.0.0.1', '2026-11-06 08:40:00'),
(35, 3, 'login', 'users', '3', 'Login berhasil', '127.0.0.1', '2026-11-10 01:32:00'),
(36, 3, 'logout', 'users', '3', 'Logout', '127.0.0.1', '2026-11-10 08:40:00'),
(37, 3, 'login', 'users', '3', 'Login berhasil', '127.0.0.1', '2026-11-12 01:21:00'),
(38, 3, 'logout', 'users', '3', 'Logout', '127.0.0.1', '2026-11-12 08:39:00'),
(39, 2, 'login', 'users', '2', 'Login berhasil', '127.0.0.1', '2026-11-16 01:26:00'),
(40, 2, 'logout', 'users', '2', 'Logout', '127.0.0.1', '2026-11-16 08:10:00'),
(41, 3, 'login', 'users', '3', 'Login berhasil', '127.0.0.1', '2026-11-28 01:19:00'),
(42, 3, 'logout', 'users', '3', 'Logout', '127.0.0.1', '2026-11-28 08:29:00');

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
  `nomor_panggil` varchar(40) DEFAULT NULL COMMENT 'Ditetapkan pustakawan (label punggung buku)',
  `tahun_terbit` smallint(5) UNSIGNED DEFAULT NULL,
  `jumlah_halaman` smallint(5) UNSIGNED DEFAULT NULL,
  `bahasa` varchar(40) NOT NULL DEFAULT 'Indonesia',
  `cover` varchar(500) DEFAULT NULL,
  `sinopsis` text DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Data bibliografis per judul';

--
-- Dumping data untuk tabel `buku`
--

INSERT INTO `buku` (`id_buku`, `id_kategori`, `id_penerbit`, `id_jenis_koleksi`, `judul`, `isbn`, `nomor_panggil`, `tahun_terbit`, `jumlah_halaman`, `bahasa`, `cover`, `sinopsis`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 1, 1, 'Matematika Kelas X', NULL, '510 ANG', 2023, 312, 'Indonesia', NULL, 'Materi Matematika kelas X sesuai Kurikulum Merdeka, lengkap dengan contoh dan latihan soal.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 1, 1, 1, 'Matematika Kelas XI', NULL, '510 ANG', 2024, 296, 'Indonesia', NULL, 'Materi Matematika kelas XI tentang fungsi, limit, dan statistika dasar.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 1, 1, 4, 'Panduan Guru Matematika Kelas X', NULL, '510 ANG', 2023, 198, 'Indonesia', NULL, 'Panduan pembelajaran Matematika kelas X bagi guru, dilengkapi kunci jawaban.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 1, 4, 2, 'Kumpulan Soal Matematika Olimpiade', NULL, '510 WIJ', 2022, 240, 'Indonesia', NULL, 'Kumpulan soal pengayaan matematika tingkat lanjut untuk siswa SMA.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 2, 2, 1, 'Bahasa Indonesia Kelas X', NULL, '410 ROH', 2023, 264, 'Indonesia', NULL, 'Materi Bahasa Indonesia kelas X tentang teks eksposisi, teks cerita, dan kegiatan berbahasa.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 2, 2, 1, 'Bahasa Indonesia Kelas XII', NULL, '410 ROH', 2024, 280, 'Indonesia', NULL, 'Materi Bahasa Indonesia kelas XII tentang teks argumentasi dan penulisan karya ilmiah.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(7, 2, 2, 4, 'Panduan Guru Bahasa Indonesia Kelas X', NULL, '410 ROH', 2023, 210, 'Indonesia', NULL, 'Panduan bagi guru untuk melaksanakan pembelajaran Bahasa Indonesia kelas X.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(8, 2, 5, 5, 'Kamus Besar Bahasa Indonesia Ringkas', NULL, '413 PEN', 2021, 620, 'Indonesia', NULL, 'Kamus ringkas sebagai rujukan kosakata bahasa Indonesia baku.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(9, 2, 3, 3, 'Senja di Tepian Batanghari', NULL, '899.221 KUS', 2019, 184, 'Indonesia', NULL, 'Kisah persahabatan remaja di tepian Sungai Batanghari dan perjuangan meraih mimpi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(10, 2, 3, 3, 'Mimpi di Ujung Sungai', NULL, '899.221 KUS', 2020, 210, 'Indonesia', NULL, 'Novel tentang seorang gadis desa yang merantau ke kota untuk melanjutkan sekolah.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(11, 2, 3, 3, 'Pelangi Kecil di Pasar Kota', NULL, '899.221 DEW', 2021, 168, 'Indonesia', NULL, 'Cerita tentang keberanian dan kebaikan hati di tengah keramaian pasar.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(12, 2, 5, 3, 'Jejak Sang Penjaga Hutan', NULL, '899.221 NUG', 2022, 232, 'Indonesia', NULL, 'Petualangan seorang remaja yang belajar menjaga hutan dari kerusakan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(13, 2, 6, 3, 'Surat untuk Ibu di Kota', NULL, '899.221 AIS', 2023, 156, 'Indonesia', NULL, 'Kumpulan kisah pendek tentang rindu, keluarga, dan kehidupan di perantauan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(14, 3, 4, 1, 'Bahasa Inggris Kelas X', NULL, '420 LUB', 2023, 288, 'Indonesia', NULL, 'Materi Bahasa Inggris kelas X dengan topik percakapan, teks deskriptif, dan recount.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(15, 3, 4, 1, 'Bahasa Inggris Kelas XI', NULL, '420 LUB', 2024, 272, 'Indonesia', NULL, 'Materi Bahasa Inggris kelas XI dengan topik teks prosedur, narrative, dan report.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(16, 4, 1, 1, 'Fisika Kelas X', NULL, '530 HAR', 2023, 320, 'Indonesia', NULL, 'Materi Fisika kelas X tentang besaran, gerak, dan gaya dengan kegiatan praktikum.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(17, 4, 1, 1, 'Fisika Kelas XI', NULL, '530 HAR', 2024, 304, 'Indonesia', NULL, 'Materi Fisika kelas XI tentang fluida, termodinamika, dan gelombang.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(18, 4, 1, 4, 'Panduan Guru Fisika Kelas X', NULL, '530 SUT', 2023, 186, 'Indonesia', NULL, 'Panduan guru untuk pembelajaran Fisika kelas X, termasuk rancangan praktikum.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(19, 4, 5, 5, 'Ensiklopedia Sains Remaja', NULL, '500 PEN', 2020, 410, 'Indonesia', NULL, 'Ensiklopedia ringkas tentang ilmu pengetahuan alam untuk referensi siswa.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(20, 5, 1, 1, 'Kimia Kelas X', NULL, '540 HAR', 2023, 268, 'Indonesia', NULL, 'Materi Kimia kelas X tentang struktur atom, tabel periodik, dan ikatan kimia.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(21, 6, 2, 1, 'Biologi Kelas XI', NULL, '570 AIS', 2024, 296, 'Indonesia', NULL, 'Materi Biologi kelas XI tentang sistem organ manusia dan bioteknologi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(22, 6, 2, 1, 'Biologi Kelas XII', NULL, '570 HID', 2024, 288, 'Indonesia', NULL, 'Materi Biologi kelas XII tentang genetika, evolusi, dan ekologi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(23, 7, 6, 1, 'Informatika Kelas X', NULL, '004 SAP', 2023, 252, 'Indonesia', NULL, 'Materi Informatika kelas X tentang berpikir komputasional, algoritma, dan jaringan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(24, 7, 4, 2, 'Belajar Coding Dasar Python', NULL, '005.13 PUR', 2022, 176, 'Indonesia', NULL, 'Pengenalan pemrograman Python untuk pemula, dilengkapi latihan membuat program sederhana.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(25, 8, 3, 1, 'Sejarah Indonesia Kelas XI', NULL, '959.8 LES', 2024, 296, 'Indonesia', NULL, 'Materi sejarah Indonesia kelas XI dari masa kolonial hingga kemerdekaan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(26, 8, 5, 2, 'Cerita Sejarah Nusantara', NULL, '959.8 LES', 2021, 198, 'Indonesia', NULL, 'Kumpulan cerita sejarah kerajaan-kerajaan Nusantara untuk bacaan pengayaan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(27, 9, 6, 1, 'Geografi Kelas X', NULL, '910 DAR', 2023, 260, 'Indonesia', NULL, 'Materi Geografi kelas X tentang litosfer, atmosfer, dan interaksi manusia dengan lingkungan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(28, 10, 1, 1, 'Ekonomi Kelas XI', NULL, '330 OKT', 2024, 280, 'Indonesia', NULL, 'Materi Ekonomi kelas XI tentang pasar, pendapatan nasional, dan kebijakan fiskal.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(29, 11, 3, 1, 'Sosiologi Kelas X', NULL, '300 SAR', 2023, 224, 'Indonesia', NULL, 'Materi Sosiologi kelas X tentang interaksi sosial, kelompok, dan perubahan sosial.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(30, 12, 2, 1, 'Pendidikan Pancasila Kelas X', NULL, '320 ANI', 2023, 240, 'Indonesia', NULL, 'Materi Pendidikan Pancasila kelas X tentang nilai kebangsaan dan demokrasi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(31, 13, 6, 1, 'Pendidikan Agama Islam Kelas XII', NULL, '297 FAU', 2024, 268, 'Indonesia', NULL, 'Materi Pendidikan Agama Islam kelas XII tentang akhlak dan muamalah.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(32, 14, 4, 1, 'Pendidikan Agama Kristen Kelas X', NULL, '230 SIM', 2023, 206, 'Indonesia', NULL, 'Materi Pendidikan Agama Kristen kelas X tentang iman dan kehidupan bermasyarakat.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(33, 19, 2, 1, 'PJOK Kelas X', NULL, '796 PUR', 2023, 232, 'Indonesia', NULL, 'Materi pendidikan jasmani, olahraga, dan kesehatan kelas X dengan praktik gerak dasar.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(34, 20, 3, 1, 'Seni Rupa Kelas X', NULL, '700 KAR', 2023, 192, 'Indonesia', NULL, 'Materi seni rupa kelas X tentang unsur rupa dan teknik dasar menggambar.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(35, 21, 6, 1, 'Seni Musik Kelas XI', NULL, '780 SAR', 2024, 176, 'Indonesia', NULL, 'Materi seni musik kelas XI tentang notasi, irama, dan apresiasi musik nusantara.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(36, 24, 1, 1, 'Prakarya dan Kewirausahaan Kelas XI', NULL, '658.11 WIJ', 2024, 220, 'Indonesia', NULL, 'Materi prakarya dan kewirausahaan kelas XI tentang perencanaan usaha kecil.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(37, 25, 5, 1, 'Antropologi Kelas XI', NULL, '301 HAR', 2024, 212, 'Indonesia', NULL, 'Materi antropologi kelas XI tentang budaya, kekerabatan, dan keragaman masyarakat.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(38, 26, 4, 1, 'Bahasa Arab Kelas X', NULL, '492.7 FAU', 2023, 188, 'Indonesia', NULL, 'Materi Bahasa Arab kelas X tentang kosakata dan percakapan dasar.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(39, 30, 6, 2, 'Bimbingan Konseling untuk Siswa SMA', NULL, '371.4 HAR', 2022, 174, 'Indonesia', NULL, 'Bacaan pengayaan tentang pengembangan diri, cara belajar, dan pilihan karier siswa SMA.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(40, 4, 5, 6, 'Majalah Sains Populer Edisi 12', NULL, '500 RED', 2025, 96, 'Indonesia', NULL, 'Majalah sains populer untuk remaja, berisi artikel ringkas dan infografis.', '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `buku_pengarang`
--

CREATE TABLE `buku_pengarang` (
  `id_buku` bigint(20) UNSIGNED NOT NULL,
  `id_pengarang` bigint(20) UNSIGNED NOT NULL,
  `urutan` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Relasi many-to-many buku <-> pengarang';

--
-- Dumping data untuk tabel `buku_pengarang`
--

INSERT INTO `buku_pengarang` (`id_buku`, `id_pengarang`, `urutan`) VALUES
(1, 1, 1),
(1, 2, 2),
(2, 1, 1),
(2, 3, 2),
(3, 1, 1),
(4, 2, 1),
(5, 4, 1),
(5, 5, 2),
(6, 4, 1),
(7, 4, 1),
(8, 6, 1),
(9, 7, 1),
(10, 7, 1),
(11, 8, 1),
(12, 9, 1),
(13, 10, 1),
(14, 11, 1),
(14, 12, 2),
(15, 11, 1),
(16, 13, 1),
(16, 14, 2),
(17, 13, 1),
(18, 14, 1),
(19, 6, 1),
(20, 15, 1),
(21, 10, 1),
(21, 16, 2),
(22, 16, 1),
(23, 17, 1),
(23, 18, 2),
(24, 19, 1),
(25, 19, 2),
(25, 20, 1),
(26, 20, 1),
(27, 21, 1),
(28, 12, 1),
(28, 17, 2),
(29, 22, 1),
(30, 23, 1),
(31, 24, 1),
(32, 25, 1),
(33, 19, 1),
(34, 18, 1),
(35, 22, 1),
(36, 2, 1),
(36, 23, 2),
(37, 15, 1),
(38, 24, 1),
(39, 13, 1),
(40, 26, 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `denda`
--

CREATE TABLE `denda` (
  `id_denda` bigint(20) UNSIGNED NOT NULL,
  `id_pengembalian` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED DEFAULT NULL COMMENT 'Petugas yang menerima pembayaran',
  `jenis_denda` enum('Terlambat','Rusak','Hilang') NOT NULL,
  `jumlah_denda` int(10) UNSIGNED NOT NULL COMMENT 'Snapshot nominal saat denda dibuat',
  `status_bayar` enum('Belum Dibayar','Dibayar') NOT NULL DEFAULT 'Belum Dibayar',
  `tanggal_bayar` date DEFAULT NULL,
  `keterangan` varchar(255) DEFAULT NULL COMMENT 'Catatan manual saja',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `denda`
--

INSERT INTO `denda` (`id_denda`, `id_pengembalian`, `id_user`, `jenis_denda`, `jumlah_denda`, `status_bayar`, `tanggal_bayar`, `keterangan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, NULL, 'Terlambat', 6000, 'Belum Dibayar', NULL, NULL, '2026-09-11 04:30:00', '2026-09-11 04:30:00'),
(2, 2, 3, 'Terlambat', 18000, 'Dibayar', '2026-09-19', NULL, '2026-09-17 04:30:00', '2026-09-17 04:30:00'),
(3, 3, 4, 'Terlambat', 18000, 'Dibayar', '2026-09-18', NULL, '2026-09-18 04:30:00', '2026-09-18 04:30:00'),
(4, 4, 3, 'Terlambat', 14000, 'Dibayar', '2026-09-18', 'Sudah dikonfirmasi ke wali kelas', '2026-09-16 04:30:00', '2026-09-16 04:30:00'),
(5, 5, NULL, 'Terlambat', 18000, 'Belum Dibayar', NULL, NULL, '2026-09-19 04:30:00', '2026-09-19 04:30:00'),
(6, 11, 3, 'Terlambat', 4000, 'Dibayar', '2026-09-20', NULL, '2026-09-18 04:30:00', '2026-09-18 04:30:00'),
(7, 12, 4, 'Terlambat', 10000, 'Dibayar', '2026-09-24', NULL, '2026-09-22 04:30:00', '2026-09-22 04:30:00'),
(8, 13, 3, 'Terlambat', 2000, 'Dibayar', '2026-09-20', NULL, '2026-09-18 04:30:00', '2026-09-18 04:30:00'),
(9, 13, 3, 'Rusak', 25000, 'Dibayar', '2026-09-18', NULL, '2026-09-18 04:30:00', '2026-09-18 04:30:00'),
(10, 14, 3, 'Terlambat', 18000, 'Dibayar', '2026-09-27', NULL, '2026-09-27 04:30:00', '2026-09-27 04:30:00'),
(11, 16, NULL, 'Terlambat', 16000, 'Belum Dibayar', NULL, NULL, '2026-09-28 04:30:00', '2026-09-28 04:30:00'),
(12, 18, 2, 'Terlambat', 16000, 'Dibayar', '2026-09-30', NULL, '2026-09-28 04:30:00', '2026-09-28 04:30:00'),
(13, 27, 3, 'Terlambat', 2000, 'Dibayar', '2026-10-05', NULL, '2026-10-03 04:30:00', '2026-10-03 04:30:00'),
(14, 28, 4, 'Terlambat', 6000, 'Dibayar', '2026-10-05', NULL, '2026-10-05 04:30:00', '2026-10-05 04:30:00'),
(15, 33, 2, 'Terlambat', 2000, 'Dibayar', '2026-10-07', NULL, '2026-10-05 04:30:00', '2026-10-05 04:30:00'),
(16, 44, NULL, 'Terlambat', 6000, 'Belum Dibayar', NULL, NULL, '2026-10-15 04:30:00', '2026-10-15 04:30:00'),
(17, 47, NULL, 'Terlambat', 14000, 'Belum Dibayar', NULL, NULL, '2026-10-21 04:30:00', '2026-10-21 04:30:00'),
(18, 48, 2, 'Terlambat', 12000, 'Dibayar', '2026-10-20', NULL, '2026-10-20 04:30:00', '2026-10-20 04:30:00'),
(19, 49, 4, 'Terlambat', 16000, 'Dibayar', '2026-10-22', NULL, '2026-10-22 04:30:00', '2026-10-22 04:30:00'),
(20, 53, NULL, 'Rusak', 25000, 'Belum Dibayar', NULL, NULL, '2026-10-17 04:30:00', '2026-10-17 04:30:00'),
(21, 54, 2, 'Terlambat', 14000, 'Dibayar', '2026-10-26', NULL, '2026-10-26 04:30:00', '2026-10-26 04:30:00'),
(22, 55, 4, 'Terlambat', 8000, 'Dibayar', '2026-10-26', NULL, '2026-10-26 04:30:00', '2026-10-26 04:30:00'),
(23, 55, 4, 'Rusak', 25000, 'Dibayar', '2026-10-26', 'Halaman sobek di bagian tengah', '2026-10-26 04:30:00', '2026-10-26 04:30:00'),
(24, 57, 4, 'Terlambat', 16000, 'Dibayar', '2026-10-30', NULL, '2026-10-30 04:30:00', '2026-10-30 04:30:00'),
(25, 59, NULL, 'Terlambat', 8000, 'Belum Dibayar', NULL, NULL, '2026-10-27 04:30:00', '2026-10-27 04:30:00'),
(26, 60, NULL, 'Terlambat', 12000, 'Belum Dibayar', NULL, NULL, '2026-10-30 04:30:00', '2026-10-30 04:30:00'),
(27, 63, NULL, 'Terlambat', 18000, 'Belum Dibayar', NULL, NULL, '2026-11-05 04:30:00', '2026-11-05 04:30:00'),
(28, 65, 3, 'Terlambat', 14000, 'Dibayar', '2026-11-05', NULL, '2026-11-05 04:30:00', '2026-11-05 04:30:00'),
(29, 66, 2, 'Terlambat', 14000, 'Dibayar', '2026-11-06', NULL, '2026-11-05 04:30:00', '2026-11-05 04:30:00'),
(30, 68, NULL, 'Rusak', 25000, 'Belum Dibayar', NULL, NULL, '2026-10-30 04:30:00', '2026-10-30 04:30:00'),
(31, 70, NULL, 'Terlambat', 10000, 'Belum Dibayar', NULL, NULL, '2026-11-05 04:30:00', '2026-11-05 04:30:00'),
(32, 70, 4, 'Rusak', 25000, 'Dibayar', '2026-11-06', NULL, '2026-11-05 04:30:00', '2026-11-05 04:30:00'),
(33, 72, NULL, 'Terlambat', 2000, 'Belum Dibayar', NULL, NULL, '2026-11-02 04:30:00', '2026-11-02 04:30:00'),
(34, 74, 4, 'Rusak', 25000, 'Dibayar', '2026-11-03', NULL, '2026-11-02 04:30:00', '2026-11-02 04:30:00'),
(35, 78, 3, 'Rusak', 25000, 'Dibayar', '2026-11-02', 'Halaman sobek di bagian tengah', '2026-10-31 04:30:00', '2026-10-31 04:30:00'),
(36, 81, 3, 'Terlambat', 6000, 'Dibayar', '2026-11-08', NULL, '2026-11-08 04:30:00', '2026-11-08 04:30:00'),
(37, 84, 3, 'Terlambat', 10000, 'Dibayar', '2026-11-13', NULL, '2026-11-12 04:30:00', '2026-11-12 04:30:00'),
(38, 86, 2, 'Terlambat', 18000, 'Dibayar', '2026-11-18', NULL, '2026-11-17 04:30:00', '2026-11-17 04:30:00'),
(39, 87, 3, 'Terlambat', 4000, 'Dibayar', '2026-11-12', NULL, '2026-11-10 04:30:00', '2026-11-10 04:30:00'),
(40, 89, 2, 'Terlambat', 14000, 'Dibayar', '2026-11-20', NULL, '2026-11-18 04:30:00', '2026-11-18 04:30:00'),
(41, 91, NULL, 'Terlambat', 14000, 'Belum Dibayar', NULL, NULL, '2026-11-20 04:30:00', '2026-11-20 04:30:00'),
(42, 92, NULL, 'Terlambat', 8000, 'Belum Dibayar', NULL, NULL, '2026-11-17 04:30:00', '2026-11-17 04:30:00'),
(43, 95, 3, 'Terlambat', 2000, 'Dibayar', '2026-11-17', 'Sudah dikonfirmasi ke wali kelas', '2026-11-16 04:30:00', '2026-11-16 04:30:00'),
(44, 98, 4, 'Terlambat', 18000, 'Dibayar', '2026-11-27', NULL, '2026-11-25 04:30:00', '2026-11-25 04:30:00'),
(45, 98, 4, 'Rusak', 25000, 'Dibayar', '2026-11-25', NULL, '2026-11-25 04:30:00', '2026-11-25 04:30:00'),
(46, 99, 3, 'Terlambat', 10000, 'Dibayar', '2026-11-23', NULL, '2026-11-23 04:30:00', '2026-11-23 04:30:00'),
(47, 104, NULL, 'Terlambat', 6000, 'Belum Dibayar', NULL, NULL, '2026-11-26 04:30:00', '2026-11-26 04:30:00'),
(48, 105, 4, 'Hilang', 75000, 'Dibayar', '2026-11-22', NULL, '2026-11-21 04:30:00', '2026-11-21 04:30:00');

-- --------------------------------------------------------

--
-- Struktur dari tabel `detail_peminjaman`
--

CREATE TABLE `detail_peminjaman` (
  `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_eksemplar` bigint(20) UNSIGNED NOT NULL,
  `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL,
  `tanggal_jatuh_tempo` date NOT NULL COMMENT 'Snapshot: tidak berubah walau aturan diubah',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Satu baris = satu eksemplar yang dipinjam';

--
-- Dumping data untuk tabel `detail_peminjaman`
--

INSERT INTO `detail_peminjaman` (`id_detail_peminjaman`, `id_peminjaman`, `id_eksemplar`, `id_aturan_sirkulasi`, `tanggal_jatuh_tempo`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 84, 1, '2026-09-08', '2026-09-01 01:16:00', '2026-09-01 01:16:00'),
(2, 1, 4, 1, '2026-09-08', '2026-09-01 01:16:00', '2026-09-01 01:16:00'),
(3, 2, 73, 1, '2026-09-09', '2026-09-02 01:54:00', '2026-09-02 01:54:00'),
(4, 2, 94, 1, '2026-09-09', '2026-09-02 01:54:00', '2026-09-02 01:54:00'),
(5, 3, 71, 1, '2026-09-10', '2026-09-03 01:08:00', '2026-09-03 01:08:00'),
(6, 4, 18, 1, '2026-09-11', '2026-09-04 01:12:00', '2026-09-04 01:12:00'),
(7, 5, 128, 1, '2026-09-13', '2026-09-06 01:08:00', '2026-09-06 01:08:00'),
(8, 6, 106, 1, '2026-09-14', '2026-09-07 01:50:00', '2026-09-07 01:50:00'),
(9, 6, 65, 1, '2026-09-14', '2026-09-07 01:50:00', '2026-09-07 01:50:00'),
(10, 6, 30, 1, '2026-09-14', '2026-09-07 01:50:00', '2026-09-07 01:50:00'),
(11, 7, 28, 1, '2026-09-16', '2026-09-09 01:48:00', '2026-09-09 01:48:00'),
(12, 8, 96, 1, '2026-09-17', '2026-09-10 01:47:00', '2026-09-10 01:47:00'),
(13, 8, 115, 1, '2026-09-17', '2026-09-10 01:47:00', '2026-09-10 01:47:00'),
(14, 9, 60, 1, '2026-09-18', '2026-09-11 01:40:00', '2026-09-11 01:40:00'),
(15, 9, 111, 1, '2026-09-18', '2026-09-11 01:40:00', '2026-09-11 01:40:00'),
(16, 10, 57, 1, '2026-09-20', '2026-09-13 01:31:00', '2026-09-13 01:31:00'),
(17, 10, 76, 1, '2026-09-20', '2026-09-13 01:31:00', '2026-09-13 01:31:00'),
(18, 10, 100, 1, '2026-09-20', '2026-09-13 01:31:00', '2026-09-13 01:31:00'),
(19, 11, 101, 1, '2026-09-22', '2026-09-15 01:30:00', '2026-09-15 01:30:00'),
(20, 12, 43, 1, '2026-09-23', '2026-09-16 01:10:00', '2026-09-16 01:10:00'),
(21, 13, 55, 1, '2026-09-24', '2026-09-17 01:00:00', '2026-09-17 01:00:00'),
(22, 13, 79, 1, '2026-09-24', '2026-09-17 01:00:00', '2026-09-17 01:00:00'),
(23, 14, 99, 1, '2026-09-26', '2026-09-19 01:25:00', '2026-09-19 01:25:00'),
(24, 15, 30, 1, '2026-09-27', '2026-09-20 01:45:00', '2026-09-20 01:45:00'),
(25, 16, 93, 1, '2026-09-29', '2026-09-22 01:07:00', '2026-09-22 01:07:00'),
(26, 17, 58, 1, '2026-10-01', '2026-09-24 01:37:00', '2026-09-24 01:37:00'),
(27, 18, 14, 1, '2026-10-02', '2026-09-25 01:36:00', '2026-09-25 01:36:00'),
(28, 18, 98, 1, '2026-10-02', '2026-09-25 01:36:00', '2026-09-25 01:36:00'),
(29, 18, 77, 1, '2026-10-02', '2026-09-25 01:36:00', '2026-09-25 01:36:00'),
(30, 19, 90, 1, '2026-10-03', '2026-09-26 01:08:00', '2026-09-26 01:08:00'),
(31, 19, 87, 1, '2026-10-03', '2026-09-26 01:08:00', '2026-09-26 01:08:00'),
(32, 19, 127, 1, '2026-10-03', '2026-09-26 01:08:00', '2026-09-26 01:08:00'),
(33, 20, 65, 1, '2026-10-04', '2026-09-27 01:03:00', '2026-09-27 01:03:00'),
(34, 21, 48, 1, '2026-10-05', '2026-09-28 01:02:00', '2026-09-28 01:02:00'),
(35, 21, 15, 1, '2026-10-05', '2026-09-28 01:02:00', '2026-09-28 01:02:00'),
(36, 22, 97, 1, '2026-10-08', '2026-10-01 01:33:00', '2026-10-01 01:33:00'),
(37, 22, 61, 1, '2026-10-08', '2026-10-01 01:33:00', '2026-10-01 01:33:00'),
(38, 23, 40, 1, '2026-10-09', '2026-10-02 01:47:00', '2026-10-02 01:47:00'),
(39, 23, 44, 1, '2026-10-09', '2026-10-02 01:47:00', '2026-10-02 01:47:00'),
(40, 24, 103, 1, '2026-10-10', '2026-10-03 01:21:00', '2026-10-03 01:21:00'),
(41, 24, 6, 1, '2026-10-10', '2026-10-03 01:21:00', '2026-10-03 01:21:00'),
(42, 25, 36, 1, '2026-10-11', '2026-10-04 01:58:00', '2026-10-04 01:58:00'),
(43, 25, 14, 1, '2026-10-11', '2026-10-04 01:58:00', '2026-10-04 01:58:00'),
(44, 26, 45, 1, '2026-10-12', '2026-10-05 01:43:00', '2026-10-05 01:43:00'),
(45, 26, 84, 1, '2026-10-12', '2026-10-05 01:43:00', '2026-10-05 01:43:00'),
(46, 27, 126, 1, '2026-10-13', '2026-10-06 01:14:00', '2026-10-06 01:14:00'),
(47, 28, 19, 1, '2026-10-14', '2026-10-07 01:53:00', '2026-10-07 01:53:00'),
(48, 28, 29, 1, '2026-10-14', '2026-10-07 01:53:00', '2026-10-07 01:53:00'),
(49, 28, 63, 1, '2026-10-14', '2026-10-07 01:53:00', '2026-10-07 01:53:00'),
(50, 29, 102, 1, '2026-10-16', '2026-10-09 01:28:00', '2026-10-09 01:28:00'),
(51, 30, 85, 1, '2026-10-17', '2026-10-10 01:40:00', '2026-10-10 01:40:00'),
(52, 30, 94, 1, '2026-10-17', '2026-10-10 01:40:00', '2026-10-10 01:40:00'),
(53, 31, 118, 1, '2026-10-19', '2026-10-12 01:14:00', '2026-10-12 01:14:00'),
(54, 31, 93, 1, '2026-10-19', '2026-10-12 01:14:00', '2026-10-12 01:14:00'),
(55, 32, 39, 1, '2026-10-22', '2026-10-15 01:04:00', '2026-10-15 01:04:00'),
(56, 32, 114, 1, '2026-10-22', '2026-10-15 01:04:00', '2026-10-15 01:04:00'),
(57, 32, 102, 1, '2026-10-22', '2026-10-15 01:04:00', '2026-10-15 01:04:00'),
(58, 33, 65, 1, '2026-10-23', '2026-10-16 01:46:00', '2026-10-16 01:46:00'),
(59, 33, 12, 1, '2026-10-23', '2026-10-16 01:46:00', '2026-10-16 01:46:00'),
(60, 34, 126, 1, '2026-10-24', '2026-10-17 01:32:00', '2026-10-17 01:32:00'),
(61, 35, 77, 1, '2026-10-25', '2026-10-18 01:31:00', '2026-10-18 01:31:00'),
(62, 35, 30, 1, '2026-10-25', '2026-10-18 01:31:00', '2026-10-18 01:31:00'),
(63, 36, 18, 1, '2026-10-27', '2026-10-20 01:45:00', '2026-10-20 01:45:00'),
(64, 36, 116, 1, '2026-10-27', '2026-10-20 01:45:00', '2026-10-20 01:45:00'),
(65, 37, 85, 1, '2026-10-29', '2026-10-22 01:54:00', '2026-10-22 01:54:00'),
(66, 37, 88, 1, '2026-10-29', '2026-10-22 01:54:00', '2026-10-22 01:54:00'),
(67, 37, 19, 1, '2026-10-29', '2026-10-22 01:54:00', '2026-10-22 01:54:00'),
(68, 38, 97, 1, '2026-10-30', '2026-10-23 01:45:00', '2026-10-23 01:45:00'),
(69, 39, 60, 1, '2026-10-31', '2026-10-24 01:42:00', '2026-10-24 01:42:00'),
(70, 39, 71, 1, '2026-10-31', '2026-10-24 01:42:00', '2026-10-24 01:42:00'),
(71, 39, 66, 1, '2026-10-31', '2026-10-24 01:42:00', '2026-10-24 01:42:00'),
(72, 40, 92, 1, '2026-11-01', '2026-10-25 01:47:00', '2026-10-25 01:47:00'),
(73, 40, 122, 1, '2026-11-01', '2026-10-25 01:47:00', '2026-10-25 01:47:00'),
(74, 41, 73, 1, '2026-11-02', '2026-10-26 01:46:00', '2026-10-26 01:46:00'),
(75, 41, 3, 1, '2026-11-02', '2026-10-26 01:46:00', '2026-10-26 01:46:00'),
(76, 42, 70, 1, '2026-11-03', '2026-10-27 01:11:00', '2026-10-27 01:11:00'),
(77, 42, 17, 1, '2026-11-03', '2026-10-27 01:11:00', '2026-10-27 01:11:00'),
(78, 42, 81, 1, '2026-11-03', '2026-10-27 01:11:00', '2026-10-27 01:11:00'),
(79, 43, 84, 1, '2026-11-04', '2026-10-28 01:36:00', '2026-10-28 01:36:00'),
(80, 44, 101, 1, '2026-11-05', '2026-10-29 01:45:00', '2026-10-29 01:45:00'),
(81, 44, 74, 1, '2026-11-05', '2026-10-29 01:45:00', '2026-10-29 01:45:00'),
(82, 45, 48, 1, '2026-11-06', '2026-10-30 01:35:00', '2026-10-30 01:35:00'),
(83, 45, 111, 1, '2026-11-06', '2026-10-30 01:35:00', '2026-10-30 01:35:00'),
(84, 46, 38, 1, '2026-11-07', '2026-10-31 01:44:00', '2026-10-31 01:44:00'),
(85, 46, 51, 1, '2026-11-07', '2026-10-31 01:44:00', '2026-10-31 01:44:00'),
(86, 47, 27, 1, '2026-11-08', '2026-11-01 01:06:00', '2026-11-01 01:06:00'),
(87, 47, 117, 1, '2026-11-08', '2026-11-01 01:06:00', '2026-11-01 01:06:00'),
(88, 48, 91, 1, '2026-11-09', '2026-11-02 01:00:00', '2026-11-02 01:00:00'),
(89, 49, 100, 1, '2026-11-11', '2026-11-04 01:31:00', '2026-11-04 01:31:00'),
(90, 50, 86, 1, '2026-11-12', '2026-11-05 01:47:00', '2026-11-05 01:47:00'),
(91, 51, 63, 1, '2026-11-13', '2026-11-06 01:08:00', '2026-11-06 01:08:00'),
(92, 51, 79, 1, '2026-11-13', '2026-11-06 01:08:00', '2026-11-06 01:08:00'),
(93, 52, 41, 1, '2026-11-14', '2026-11-07 01:08:00', '2026-11-07 01:08:00'),
(94, 53, 92, 1, '2026-11-15', '2026-11-08 01:14:00', '2026-11-08 01:14:00'),
(95, 53, 84, 1, '2026-11-15', '2026-11-08 01:14:00', '2026-11-08 01:14:00'),
(96, 53, 52, 1, '2026-11-15', '2026-11-08 01:14:00', '2026-11-08 01:14:00'),
(97, 54, 101, 1, '2026-11-16', '2026-11-09 01:12:00', '2026-11-09 01:12:00'),
(98, 54, 64, 1, '2026-11-16', '2026-11-09 01:12:00', '2026-11-09 01:12:00'),
(99, 55, 58, 1, '2026-11-18', '2026-11-11 01:40:00', '2026-11-11 01:40:00'),
(100, 56, 114, 1, '2026-11-20', '2026-11-13 01:17:00', '2026-11-13 01:17:00'),
(101, 57, 28, 1, '2026-11-21', '2026-11-14 01:47:00', '2026-11-14 01:47:00'),
(102, 58, 74, 1, '2026-11-22', '2026-11-15 01:01:00', '2026-11-15 01:01:00'),
(103, 58, 106, 1, '2026-11-22', '2026-11-15 01:01:00', '2026-11-15 01:01:00'),
(104, 59, 62, 1, '2026-11-23', '2026-11-16 01:05:00', '2026-11-16 01:05:00'),
(105, 59, 95, 1, '2026-11-23', '2026-11-16 01:05:00', '2026-11-16 01:05:00'),
(106, 60, 14, 1, '2026-11-24', '2026-11-17 01:02:00', '2026-11-17 01:02:00'),
(107, 61, 13, 1, '2026-11-25', '2026-11-18 01:42:00', '2026-11-18 01:42:00'),
(108, 61, 50, 1, '2026-11-25', '2026-11-18 01:42:00', '2026-11-18 01:42:00'),
(109, 62, 94, 1, '2026-11-27', '2026-11-20 01:43:00', '2026-11-20 01:43:00'),
(110, 63, 32, 1, '2026-11-28', '2026-11-21 01:25:00', '2026-11-21 01:25:00'),
(111, 64, 116, 1, '2026-11-29', '2026-11-22 01:59:00', '2026-11-22 01:59:00'),
(112, 65, 119, 1, '2026-11-30', '2026-11-23 01:24:00', '2026-11-23 01:24:00'),
(113, 65, 105, 1, '2026-11-30', '2026-11-23 01:24:00', '2026-11-23 01:24:00'),
(114, 66, 123, 1, '2026-12-01', '2026-11-24 01:17:00', '2026-11-24 01:17:00'),
(115, 66, 36, 1, '2026-12-01', '2026-11-24 01:17:00', '2026-11-24 01:17:00'),
(116, 66, 27, 1, '2026-12-01', '2026-11-24 01:17:00', '2026-11-24 01:17:00'),
(117, 67, 112, 1, '2026-12-02', '2026-11-25 01:21:00', '2026-11-25 01:21:00'),
(118, 67, 61, 1, '2026-12-02', '2026-11-25 01:21:00', '2026-11-25 01:21:00'),
(119, 68, 75, 1, '2026-12-05', '2026-11-28 01:44:00', '2026-11-28 01:44:00'),
(120, 69, 114, 1, '2026-12-06', '2026-11-29 01:32:00', '2026-11-29 01:32:00'),
(121, 69, 80, 1, '2026-12-06', '2026-11-29 01:32:00', '2026-11-29 01:32:00');

-- --------------------------------------------------------

--
-- Struktur dari tabel `eksemplar`
--

CREATE TABLE `eksemplar` (
  `id_eksemplar` bigint(20) UNSIGNED NOT NULL,
  `id_buku` bigint(20) UNSIGNED NOT NULL,
  `kode_barcode` varchar(30) NOT NULL,
  `kondisi` enum('Baik','Rusak Ringan','Rusak Berat') NOT NULL DEFAULT 'Baik' COMMENT 'Kondisi fisik',
  `status` enum('Tersedia','Dipinjam','Dalam Perbaikan','Hilang') NOT NULL DEFAULT 'Tersedia' COMMENT 'Status ketersediaan (Dipinjam disimpan demi performa)',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Satu baris = satu buku fisik';

--
-- Dumping data untuk tabel `eksemplar`
--

INSERT INTO `eksemplar` (`id_eksemplar`, `id_buku`, `kode_barcode`, `kondisi`, `status`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 'B000001-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 1, 'B000001-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 1, 'B000001-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 1, 'B000001-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 2, 'B000002-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 2, 'B000002-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(7, 2, 'B000002-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(8, 2, 'B000002-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(9, 3, 'B000003-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(10, 4, 'B000004-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(11, 4, 'B000004-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(12, 5, 'B000005-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(13, 5, 'B000005-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(14, 5, 'B000005-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(15, 5, 'B000005-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(16, 6, 'B000006-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(17, 6, 'B000006-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(18, 6, 'B000006-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(19, 6, 'B000006-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(20, 7, 'B000007-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(21, 8, 'B000008-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(22, 9, 'B000009-01', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(23, 9, 'B000009-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(24, 9, 'B000009-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(25, 10, 'B000010-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(26, 10, 'B000010-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(27, 10, 'B000010-03', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(28, 11, 'B000011-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(29, 11, 'B000011-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(30, 11, 'B000011-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(31, 12, 'B000012-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(32, 12, 'B000012-02', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(33, 12, 'B000012-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(34, 13, 'B000013-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(35, 13, 'B000013-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(36, 13, 'B000013-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(37, 14, 'B000014-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(38, 14, 'B000014-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(39, 14, 'B000014-03', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(40, 14, 'B000014-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(41, 15, 'B000015-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(42, 15, 'B000015-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(43, 15, 'B000015-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(44, 15, 'B000015-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(45, 16, 'B000016-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(46, 16, 'B000016-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(47, 16, 'B000016-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(48, 16, 'B000016-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(49, 17, 'B000017-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(50, 17, 'B000017-02', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(51, 17, 'B000017-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(52, 17, 'B000017-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(53, 18, 'B000018-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(54, 19, 'B000019-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(55, 20, 'B000020-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(56, 20, 'B000020-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(57, 20, 'B000020-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(58, 20, 'B000020-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(59, 21, 'B000021-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(60, 21, 'B000021-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(61, 21, 'B000021-03', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(62, 21, 'B000021-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(63, 22, 'B000022-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(64, 22, 'B000022-02', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(65, 22, 'B000022-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(66, 22, 'B000022-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(67, 23, 'B000023-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(68, 23, 'B000023-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(69, 23, 'B000023-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(70, 23, 'B000023-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(71, 24, 'B000024-01', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(72, 24, 'B000024-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(73, 25, 'B000025-01', 'Rusak Berat', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(74, 25, 'B000025-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(75, 25, 'B000025-03', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(76, 25, 'B000025-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(77, 26, 'B000026-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(78, 26, 'B000026-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(79, 27, 'B000027-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(80, 27, 'B000027-02', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(81, 27, 'B000027-03', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(82, 27, 'B000027-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(83, 28, 'B000028-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(84, 28, 'B000028-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(85, 28, 'B000028-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(86, 28, 'B000028-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(87, 29, 'B000029-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(88, 29, 'B000029-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(89, 29, 'B000029-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(90, 29, 'B000029-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(91, 30, 'B000030-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(92, 30, 'B000030-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(93, 30, 'B000030-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(94, 30, 'B000030-04', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(95, 31, 'B000031-01', 'Baik', 'Hilang', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(96, 31, 'B000031-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(97, 31, 'B000031-03', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(98, 31, 'B000031-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(99, 32, 'B000032-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(100, 32, 'B000032-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(101, 32, 'B000032-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(102, 32, 'B000032-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(103, 33, 'B000033-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(104, 33, 'B000033-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(105, 33, 'B000033-03', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(106, 33, 'B000033-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(107, 34, 'B000034-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(108, 34, 'B000034-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(109, 34, 'B000034-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(110, 34, 'B000034-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(111, 35, 'B000035-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(112, 35, 'B000035-02', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(113, 35, 'B000035-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(114, 35, 'B000035-04', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(115, 36, 'B000036-01', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(116, 36, 'B000036-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(117, 36, 'B000036-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(118, 36, 'B000036-04', 'Rusak Berat', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(119, 37, 'B000037-01', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(120, 37, 'B000037-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(121, 37, 'B000037-03', 'Rusak Ringan', 'Dalam Perbaikan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(122, 37, 'B000037-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(123, 38, 'B000038-01', 'Baik', 'Dipinjam', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(124, 38, 'B000038-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(125, 38, 'B000038-03', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(126, 38, 'B000038-04', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(127, 39, 'B000039-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(128, 39, 'B000039-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(129, 40, 'B000040-01', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(130, 40, 'B000040-02', 'Baik', 'Tersedia', '2026-11-27 03:01:10', '2026-11-27 03:01:10');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Jenis koleksi & apakah boleh dipinjam';

--
-- Dumping data untuk tabel `jenis_koleksi`
--

INSERT INTO `jenis_koleksi` (`id_jenis_koleksi`, `nama_jenis`, `dapat_dipinjam`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'Buku Teks Pelajaran', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 'Buku Pengayaan', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 'Buku Fiksi', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 'Buku Panduan Guru', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 'Buku Referensi', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 'Majalah dan Jurnal', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kategori`
--

CREATE TABLE `kategori` (
  `id_kategori` bigint(20) UNSIGNED NOT NULL,
  `kode_kategori` varchar(20) NOT NULL,
  `nama_kategori` varchar(100) NOT NULL,
  `kode_klasifikasi` varchar(20) DEFAULT NULL COMMENT 'Nomor DDC',
  `rak` varchar(30) DEFAULT NULL COMMENT 'Lokasi rak fisik, mis. Rak B (NULL = belum ada rak)',
  `keterangan` text DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Kategori/mata pelajaran buku, termasuk lokasi rak';

--
-- Dumping data untuk tabel `kategori`
--

INSERT INTO `kategori` (`id_kategori`, `kode_kategori`, `nama_kategori`, `kode_klasifikasi`, `rak`, `keterangan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'KTG001', 'Matematika', '510', 'Rak B', 'Buku pelajaran Matematika.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 'KTG002', 'Bahasa Indonesia', '410', 'Rak C', 'Buku pelajaran Bahasa Indonesia.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 'KTG003', 'Bahasa Inggris', '420', 'Rak D', 'Buku pelajaran Bahasa Inggris.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 'KTG004', 'Fisika', '530', 'Rak E', 'Buku pelajaran Fisika.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 'KTG005', 'Kimia', '540', 'Rak F', 'Buku pelajaran Kimia.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 'KTG006', 'Biologi', '570', 'Rak G', 'Buku pelajaran Biologi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(7, 'KTG007', 'Informatika', '004', 'Rak H', 'Buku pelajaran Informatika.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(8, 'KTG008', 'Sejarah', '900', 'Rak I', 'Buku pelajaran Sejarah.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(9, 'KTG009', 'Geografi', '910', 'Rak J', 'Buku pelajaran Geografi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(10, 'KTG010', 'Ekonomi', '330', 'Rak K', 'Buku pelajaran Ekonomi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(11, 'KTG011', 'Sosiologi', '300', 'Rak L', 'Buku pelajaran Sosiologi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(12, 'KTG012', 'Pendidikan Pancasila', '320', 'Rak M', 'Pendidikan kewarganegaraan dan Pancasila.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(13, 'KTG013', 'Pendidikan Agama Islam', '297', 'Rak N', 'Pendidikan agama Islam dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(14, 'KTG014', 'Pendidikan Agama Kristen', '230', 'Rak O', 'Pendidikan agama Kristen dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(15, 'KTG015', 'Pendidikan Agama Katolik', '282', 'Rak P', 'Pendidikan agama Katolik dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(16, 'KTG016', 'Pendidikan Agama Hindu', '294.5', 'Rak Q', 'Pendidikan agama Hindu dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(17, 'KTG017', 'Pendidikan Agama Buddha', '294.3', 'Rak R', 'Pendidikan agama Buddha dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(18, 'KTG018', 'Pendidikan Agama Khonghucu', '299.512', 'Rak S', 'Pendidikan agama Khonghucu dan budi pekerti.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(19, 'KTG019', 'PJOK', '796', 'Rak T', 'Pendidikan jasmani, olahraga, dan kesehatan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(20, 'KTG020', 'Seni Rupa', '700', 'Rak U', 'Pendidikan seni rupa.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(21, 'KTG021', 'Seni Musik', '780', 'Rak V', 'Pendidikan seni musik.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(22, 'KTG022', 'Seni Tari', '793.3', 'Rak W', 'Pendidikan seni tari.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(23, 'KTG023', 'Seni Teater', '792', 'Rak X', 'Pendidikan seni teater.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(24, 'KTG024', 'Prakarya dan Kewirausahaan', '658.11', 'Rak Y', 'Prakarya dan kewirausahaan.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(25, 'KTG025', 'Antropologi', '301', NULL, 'Buku pelajaran Antropologi.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(26, 'KTG026', 'Bahasa Arab', '492.7', NULL, 'Buku pelajaran Bahasa Arab.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(27, 'KTG027', 'Bahasa Jepang', '495.6', NULL, 'Buku pelajaran Bahasa Jepang.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(28, 'KTG028', 'Bahasa Mandarin', '495.1', NULL, 'Buku pelajaran Bahasa Mandarin.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(29, 'KTG029', 'Bahasa Jerman', '430', NULL, 'Buku pelajaran Bahasa Jerman.', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(30, 'KTG030', 'Bimbingan Konseling', '371.4', NULL, 'Bimbingan dan konseling siswa.', '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `keanggotaan`
--

CREATE TABLE `keanggotaan` (
  `id_keanggotaan` bigint(20) UNSIGNED NOT NULL,
  `id_anggota` bigint(20) UNSIGNED NOT NULL,
  `id_kelas` bigint(20) UNSIGNED NOT NULL COMMENT 'Tahun ajaran diambil lewat kelas',
  `nomor_kartu` varchar(30) NOT NULL,
  `status` enum('Aktif','Nonaktif','Lulus') NOT NULL DEFAULT 'Aktif',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Keanggotaan perpustakaan per tahun ajaran (lewat kelas)';

--
-- Dumping data untuk tabel `keanggotaan`
--

INSERT INTO `keanggotaan` (`id_keanggotaan`, `id_anggota`, `id_kelas`, `nomor_kartu`, `status`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 1, 'KRT-2026-0001', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(2, 2, 1, 'KRT-2026-0002', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(3, 3, 2, 'KRT-2026-0003', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(4, 4, 2, 'KRT-2026-0004', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(5, 5, 3, 'KRT-2026-0005', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(6, 6, 3, 'KRT-2026-0006', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(7, 7, 4, 'KRT-2026-0007', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(8, 8, 4, 'KRT-2026-0008', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(9, 9, 5, 'KRT-2026-0009', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(10, 10, 5, 'KRT-2026-0010', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(11, 11, 6, 'KRT-2026-0011', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(12, 12, 6, 'KRT-2026-0012', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(13, 13, 7, 'KRT-2026-0013', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(14, 14, 7, 'KRT-2026-0014', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(15, 15, 8, 'KRT-2026-0015', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(16, 16, 8, 'KRT-2026-0016', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(17, 17, 9, 'KRT-2026-0017', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(18, 18, 9, 'KRT-2026-0018', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(19, 19, 10, 'KRT-2026-0019', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(20, 20, 10, 'KRT-2026-0020', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(21, 21, 11, 'KRT-2026-0021', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(22, 22, 11, 'KRT-2026-0022', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(23, 23, 12, 'KRT-2026-0023', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(24, 24, 12, 'KRT-2026-0024', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(25, 25, 13, 'KRT-2026-0025', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(26, 26, 13, 'KRT-2026-0026', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(27, 27, 14, 'KRT-2026-0027', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(28, 28, 14, 'KRT-2026-0028', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(29, 29, 15, 'KRT-2026-0029', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(30, 30, 15, 'KRT-2026-0030', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(31, 31, 16, 'KRT-2026-0031', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(32, 32, 16, 'KRT-2026-0032', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(33, 33, 17, 'KRT-2026-0033', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(34, 34, 17, 'KRT-2026-0034', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(35, 35, 18, 'KRT-2026-0035', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(36, 36, 18, 'KRT-2026-0036', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(37, 37, 19, 'KRT-2026-0037', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(38, 38, 19, 'KRT-2026-0038', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(39, 39, 20, 'KRT-2026-0039', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(40, 40, 20, 'KRT-2026-0040', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(41, 41, 21, 'KRT-2026-0041', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(42, 42, 21, 'KRT-2026-0042', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(43, 43, 22, 'KRT-2026-0043', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(44, 44, 22, 'KRT-2026-0044', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(45, 45, 23, 'KRT-2026-0045', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(46, 46, 23, 'KRT-2026-0046', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(47, 47, 24, 'KRT-2026-0047', 'Aktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(48, 48, 24, 'KRT-2026-0048', 'Nonaktif', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(49, 49, 41, 'KRT-2025-0049', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(50, 50, 42, 'KRT-2025-0050', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(51, 51, 43, 'KRT-2025-0051', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(52, 52, 44, 'KRT-2025-0052', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(53, 53, 45, 'KRT-2025-0053', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(54, 54, 46, 'KRT-2025-0054', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(55, 55, 47, 'KRT-2025-0055', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11'),
(56, 56, 48, 'KRT-2025-0056', 'Lulus', '2026-11-27 03:01:11', '2026-11-27 03:01:11');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kelas`
--

CREATE TABLE `kelas` (
  `id_kelas` bigint(20) UNSIGNED NOT NULL,
  `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL,
  `tingkat` enum('X','XI','XII') NOT NULL,
  `jurusan` enum('IPA','IPS') NOT NULL COMMENT 'Kode jurusan; nama lengkap tidak disimpan',
  `nomor_rombel` tinyint(3) UNSIGNED NOT NULL COMMENT 'Angka di belakang nama kelas',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Rombel per tahun ajaran; nama "XI IPA 2" dibentuk di v_kelas';

--
-- Dumping data untuk tabel `kelas`
--

INSERT INTO `kelas` (`id_kelas`, `id_tahun_ajaran`, `tingkat`, `jurusan`, `nomor_rombel`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 5, 'X', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 5, 'X', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 5, 'X', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 5, 'X', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 5, 'X', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 5, 'X', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(7, 5, 'X', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(8, 5, 'X', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(9, 5, 'XI', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(10, 5, 'XI', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(11, 5, 'XI', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(12, 5, 'XI', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(13, 5, 'XI', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(14, 5, 'XI', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(15, 5, 'XI', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(16, 5, 'XI', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(17, 5, 'XII', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(18, 5, 'XII', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(19, 5, 'XII', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(20, 5, 'XII', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(21, 5, 'XII', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(22, 5, 'XII', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(23, 5, 'XII', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(24, 5, 'XII', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(25, 4, 'X', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(26, 4, 'X', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(27, 4, 'X', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(28, 4, 'X', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(29, 4, 'X', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(30, 4, 'X', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(31, 4, 'X', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(32, 4, 'X', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(33, 4, 'XI', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(34, 4, 'XI', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(35, 4, 'XI', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(36, 4, 'XI', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(37, 4, 'XI', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(38, 4, 'XI', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(39, 4, 'XI', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(40, 4, 'XI', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(41, 4, 'XII', 'IPA', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(42, 4, 'XII', 'IPA', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(43, 4, 'XII', 'IPA', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(44, 4, 'XII', 'IPA', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(45, 4, 'XII', 'IPS', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(46, 4, 'XII', 'IPS', 2, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(47, 4, 'XII', 'IPS', 3, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(48, 4, 'XII', 'IPS', 4, '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `peminjaman`
--

CREATE TABLE `peminjaman` (
  `id_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `kode_peminjaman` varchar(30) NOT NULL,
  `id_keanggotaan` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED NOT NULL COMMENT 'Petugas yang melayani',
  `tanggal_pinjam` date NOT NULL,
  `catatan` varchar(255) DEFAULT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Header transaksi peminjaman';

--
-- Dumping data untuk tabel `peminjaman`
--

INSERT INTO `peminjaman` (`id_peminjaman`, `kode_peminjaman`, `id_keanggotaan`, `id_user`, `tanggal_pinjam`, `catatan`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'PJM260901J15J6', 34, 4, '2026-09-01', NULL, '2026-09-01 01:16:00', '2026-09-01 01:16:00'),
(2, 'PJM2609023OL38', 1, 3, '2026-09-02', 'Untuk persiapan ulangan harian', '2026-09-02 01:54:00', '2026-09-02 01:54:00'),
(3, 'PJM260903VL5W3', 10, 4, '2026-09-03', NULL, '2026-09-03 01:08:00', '2026-09-03 01:08:00'),
(4, 'PJM26090407M6K', 31, 2, '2026-09-04', 'Referensi tugas mata pelajaran', '2026-09-04 01:12:00', '2026-09-04 01:12:00'),
(5, 'PJM260906489RK', 47, 4, '2026-09-06', NULL, '2026-09-06 01:08:00', '2026-09-06 01:08:00'),
(6, 'PJM260907AE8J7', 4, 4, '2026-09-07', NULL, '2026-09-07 01:50:00', '2026-09-07 01:50:00'),
(7, 'PJM260909O7ZTC', 34, 4, '2026-09-09', 'Referensi tugas mata pelajaran', '2026-09-09 01:48:00', '2026-09-09 01:48:00'),
(8, 'PJM260910EWX7I', 7, 4, '2026-09-10', NULL, '2026-09-10 01:47:00', '2026-09-10 01:47:00'),
(9, 'PJM260911NOE26', 29, 2, '2026-09-11', 'Pinjam untuk belajar mandiri', '2026-09-11 01:40:00', '2026-09-11 01:40:00'),
(10, 'PJM260913F1O7H', 25, 3, '2026-09-13', 'Untuk persiapan ulangan harian', '2026-09-13 01:31:00', '2026-09-13 01:31:00'),
(11, 'PJM260915LE749', 22, 2, '2026-09-15', NULL, '2026-09-15 01:30:00', '2026-09-15 01:30:00'),
(12, 'PJM260916NPXRR', 29, 4, '2026-09-16', 'Untuk persiapan ulangan harian', '2026-09-16 01:10:00', '2026-09-16 01:10:00'),
(13, 'PJM260917O2OC6', 40, 3, '2026-09-17', NULL, '2026-09-17 01:00:00', '2026-09-17 01:00:00'),
(14, 'PJM260919P9WSU', 36, 4, '2026-09-19', 'Untuk persiapan ulangan harian', '2026-09-19 01:25:00', '2026-09-19 01:25:00'),
(15, 'PJM260920FHR5V', 46, 2, '2026-09-20', NULL, '2026-09-20 01:45:00', '2026-09-20 01:45:00'),
(16, 'PJM260922OJDP3', 13, 4, '2026-09-22', 'Untuk persiapan ulangan harian', '2026-09-22 01:07:00', '2026-09-22 01:07:00'),
(17, 'PJM260924OA6JT', 36, 2, '2026-09-24', NULL, '2026-09-24 01:37:00', '2026-09-24 01:37:00'),
(18, 'PJM260925BON41', 4, 3, '2026-09-25', 'Pinjam untuk tugas kelompok', '2026-09-25 01:36:00', '2026-09-25 01:36:00'),
(19, 'PJM2609266HO2H', 9, 3, '2026-09-26', NULL, '2026-09-26 01:08:00', '2026-09-26 01:08:00'),
(20, 'PJM2609278NKDE', 3, 2, '2026-09-27', 'Pinjam untuk tugas kelompok', '2026-09-27 01:03:00', '2026-09-27 01:03:00'),
(21, 'PJM260928XG78A', 38, 2, '2026-09-28', NULL, '2026-09-28 01:02:00', '2026-09-28 01:02:00'),
(22, 'PJM26100174IKF', 27, 4, '2026-10-01', NULL, '2026-10-01 01:33:00', '2026-10-01 01:33:00'),
(23, 'PJM261002EPRH6', 20, 2, '2026-10-02', NULL, '2026-10-02 01:47:00', '2026-10-02 01:47:00'),
(24, 'PJM26100337HIU', 19, 2, '2026-10-03', 'Untuk persiapan ulangan harian', '2026-10-03 01:21:00', '2026-10-03 01:21:00'),
(25, 'PJM261004H45UT', 41, 3, '2026-10-04', 'Pinjam untuk belajar mandiri', '2026-10-04 01:58:00', '2026-10-04 01:58:00'),
(26, 'PJM261005DOB0F', 1, 2, '2026-10-05', NULL, '2026-10-05 01:43:00', '2026-10-05 01:43:00'),
(27, 'PJM261006Y4KIO', 28, 3, '2026-10-06', NULL, '2026-10-06 01:14:00', '2026-10-06 01:14:00'),
(28, 'PJM261007ITB5V', 42, 4, '2026-10-07', NULL, '2026-10-07 01:53:00', '2026-10-07 01:53:00'),
(29, 'PJM2610090ODF6', 14, 3, '2026-10-09', 'Referensi tugas mata pelajaran', '2026-10-09 01:28:00', '2026-10-09 01:28:00'),
(30, 'PJM261010LHDHN', 14, 3, '2026-10-10', NULL, '2026-10-10 01:40:00', '2026-10-10 01:40:00'),
(31, 'PJM2610129OIDP', 15, 3, '2026-10-12', NULL, '2026-10-12 01:14:00', '2026-10-12 01:14:00'),
(32, 'PJM261015B987Q', 26, 4, '2026-10-15', NULL, '2026-10-15 01:04:00', '2026-10-15 01:04:00'),
(33, 'PJM261016ZS782', 34, 2, '2026-10-16', NULL, '2026-10-16 01:46:00', '2026-10-16 01:46:00'),
(34, 'PJM2610172ZKXD', 32, 2, '2026-10-17', NULL, '2026-10-17 01:32:00', '2026-10-17 01:32:00'),
(35, 'PJM261018W9ROD', 14, 3, '2026-10-18', 'Referensi tugas mata pelajaran', '2026-10-18 01:31:00', '2026-10-18 01:31:00'),
(36, 'PJM261020L3YM8', 45, 4, '2026-10-20', 'Referensi tugas mata pelajaran', '2026-10-20 01:45:00', '2026-10-20 01:45:00'),
(37, 'PJM261022CGUIY', 7, 2, '2026-10-22', 'Referensi tugas mata pelajaran', '2026-10-22 01:54:00', '2026-10-22 01:54:00'),
(38, 'PJM261023B6U4W', 32, 4, '2026-10-23', 'Pinjam untuk belajar mandiri', '2026-10-23 01:45:00', '2026-10-23 01:45:00'),
(39, 'PJM261024AXM76', 28, 4, '2026-10-24', NULL, '2026-10-24 01:42:00', '2026-10-24 01:42:00'),
(40, 'PJM261025A8LUL', 42, 4, '2026-10-25', NULL, '2026-10-25 01:47:00', '2026-10-25 01:47:00'),
(41, 'PJM261026X757M', 11, 3, '2026-10-26', 'Referensi tugas mata pelajaran', '2026-10-26 01:46:00', '2026-10-26 01:46:00'),
(42, 'PJM261027X2DTP', 44, 4, '2026-10-27', NULL, '2026-10-27 01:11:00', '2026-10-27 01:11:00'),
(43, 'PJM261028MA34W', 43, 4, '2026-10-28', NULL, '2026-10-28 01:36:00', '2026-10-28 01:36:00'),
(44, 'PJM261029XTTZV', 9, 4, '2026-10-29', NULL, '2026-10-29 01:45:00', '2026-10-29 01:45:00'),
(45, 'PJM261030TGIJ8', 3, 2, '2026-10-30', 'Pinjam untuk tugas kelompok', '2026-10-30 01:35:00', '2026-10-30 01:35:00'),
(46, 'PJM261031TH1A1', 17, 3, '2026-10-31', NULL, '2026-10-31 01:44:00', '2026-10-31 01:44:00'),
(47, 'PJM261101V7L71', 37, 3, '2026-11-01', NULL, '2026-11-01 01:06:00', '2026-11-01 01:06:00'),
(48, 'PJM261102OQEMT', 37, 2, '2026-11-02', 'Referensi tugas mata pelajaran', '2026-11-02 01:00:00', '2026-11-02 01:00:00'),
(49, 'PJM261104QHKTV', 17, 3, '2026-11-04', NULL, '2026-11-04 01:31:00', '2026-11-04 01:31:00'),
(50, 'PJM261105MMLB6', 32, 3, '2026-11-05', 'Pinjam untuk tugas kelompok', '2026-11-05 01:47:00', '2026-11-05 01:47:00'),
(51, 'PJM261106ZCUAK', 36, 2, '2026-11-06', NULL, '2026-11-06 01:08:00', '2026-11-06 01:08:00'),
(52, 'PJM261107V3WR5', 12, 2, '2026-11-07', 'Pinjam untuk belajar mandiri', '2026-11-07 01:08:00', '2026-11-07 01:08:00'),
(53, 'PJM26110879SG7', 30, 4, '2026-11-08', NULL, '2026-11-08 01:14:00', '2026-11-08 01:14:00'),
(54, 'PJM261109LOYK7', 10, 2, '2026-11-09', 'Pinjam untuk tugas kelompok', '2026-11-09 01:12:00', '2026-11-09 01:12:00'),
(55, 'PJM261111RAPQR', 16, 3, '2026-11-11', NULL, '2026-11-11 01:40:00', '2026-11-11 01:40:00'),
(56, 'PJM2611138SDL3', 10, 3, '2026-11-13', NULL, '2026-11-13 01:17:00', '2026-11-13 01:17:00'),
(57, 'PJM261114KKM4H', 15, 2, '2026-11-14', NULL, '2026-11-14 01:47:00', '2026-11-14 01:47:00'),
(58, 'PJM261115LA66E', 16, 4, '2026-11-15', NULL, '2026-11-15 01:01:00', '2026-11-15 01:01:00'),
(59, 'PJM261116IZ1FK', 41, 4, '2026-11-16', NULL, '2026-11-16 01:05:00', '2026-11-16 01:05:00'),
(60, 'PJM261117ZXJCQ', 10, 2, '2026-11-17', 'Untuk persiapan ulangan harian', '2026-11-17 01:02:00', '2026-11-17 01:02:00'),
(61, 'PJM2611184HHOQ', 34, 2, '2026-11-18', 'Pinjam untuk belajar mandiri', '2026-11-18 01:42:00', '2026-11-18 01:42:00'),
(62, 'PJM2611201MEDY', 11, 2, '2026-11-20', 'Referensi tugas mata pelajaran', '2026-11-20 01:43:00', '2026-11-20 01:43:00'),
(63, 'PJM261121S6A1X', 34, 4, '2026-11-21', NULL, '2026-11-21 01:25:00', '2026-11-21 01:25:00'),
(64, 'PJM261122LZQDU', 17, 2, '2026-11-22', 'Pinjam untuk belajar mandiri', '2026-11-22 01:59:00', '2026-11-22 01:59:00'),
(65, 'PJM2611239IQBX', 18, 3, '2026-11-23', 'Pinjam untuk belajar mandiri', '2026-11-23 01:24:00', '2026-11-23 01:24:00'),
(66, 'PJM261124UE4T9', 30, 4, '2026-11-24', 'Untuk persiapan ulangan harian', '2026-11-24 01:17:00', '2026-11-24 01:17:00'),
(67, 'PJM261125YO1EN', 8, 2, '2026-11-25', NULL, '2026-11-25 01:21:00', '2026-11-25 01:21:00'),
(68, 'PJM261128EDK10', 8, 2, '2026-11-28', NULL, '2026-11-28 01:44:00', '2026-11-28 01:44:00'),
(69, 'PJM261129CVEB5', 32, 3, '2026-11-29', NULL, '2026-11-29 01:32:00', '2026-11-29 01:32:00');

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
(1, 'Penerbit Nusa Cendekia', 'Jakarta', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 'CV. Mentari Edukasi', 'Yogyakarta', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 'Penerbit Bintang Ilmu', 'Bandung', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 'Penerbit Samudra Pustaka', 'Surabaya', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 'Penerbit Cakrawala Nusantara', 'Jakarta', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 'Penerbit Sinar Pelajar', 'Bandung', '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengarang`
--

CREATE TABLE `pengarang` (
  `id_pengarang` bigint(20) UNSIGNED NOT NULL,
  `nama_pengarang` varchar(150) NOT NULL COMMENT 'Satu baris = satu orang/tim',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `pengarang`
--

INSERT INTO `pengarang` (`id_pengarang`, `nama_pengarang`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'Dwi Anggraini', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, 'Hendra Wijaya', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, 'Yoga Prasetya', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, 'Siti Rohmawati', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 'Agus Setiawan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(6, 'Tim Penyusun', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(7, 'Maya Kusuma', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(8, 'Ratna Dewi', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(9, 'Fajar Nugroho', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(10, 'Nur Aisyah', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(11, 'Ridwan Lubis', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(12, 'Mega Oktavia', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(13, 'Lestari Harahap', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(14, 'Bambang Sutrisno', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(15, 'Rudi Hartono', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(16, 'Taufik Hidayat', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(17, 'Andi Saputra', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(18, 'Desi Kartika', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(19, 'Eko Purnomo', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(20, 'Indah Lestari', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(21, 'Surya Darmawan', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(22, 'Wulan Sari', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(23, 'Putri Anindya', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(24, 'Ahmad Fauzi', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(25, 'Yohanes Simanjuntak', '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(26, 'Tim Redaksi', '2026-11-27 03:01:10', '2026-11-27 03:01:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pengembalian`
--

CREATE TABLE `pengembalian` (
  `id_pengembalian` bigint(20) UNSIGNED NOT NULL,
  `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL,
  `id_user` bigint(20) UNSIGNED NOT NULL COMMENT 'Petugas yang menerima',
  `tanggal_kembali` date NOT NULL,
  `kondisi_kembali` enum('Baik','Rusak Ringan','Rusak Berat','Hilang') NOT NULL DEFAULT 'Baik',
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hari terlambat dihitung di v_pengembalian';

--
-- Dumping data untuk tabel `pengembalian`
--

INSERT INTO `pengembalian` (`id_pengembalian`, `id_detail_peminjaman`, `id_user`, `tanggal_kembali`, `kondisi_kembali`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 1, 2, '2026-09-11', 'Baik', '2026-09-11 06:12:00', '2026-09-11 06:12:00'),
(2, 2, 3, '2026-09-17', 'Baik', '2026-09-17 06:54:00', '2026-09-17 06:54:00'),
(3, 3, 4, '2026-09-18', 'Baik', '2026-09-18 06:45:00', '2026-09-18 06:45:00'),
(4, 4, 3, '2026-09-16', 'Baik', '2026-09-16 06:25:00', '2026-09-16 06:25:00'),
(5, 5, 3, '2026-09-19', 'Baik', '2026-09-19 06:47:00', '2026-09-19 06:47:00'),
(6, 6, 4, '2026-09-08', 'Baik', '2026-09-08 06:13:00', '2026-09-08 06:13:00'),
(7, 7, 4, '2026-09-12', 'Baik', '2026-09-12 06:15:00', '2026-09-12 06:15:00'),
(8, 8, 2, '2026-09-11', 'Baik', '2026-09-11 06:55:00', '2026-09-11 06:55:00'),
(9, 9, 3, '2026-09-14', 'Baik', '2026-09-14 06:00:00', '2026-09-14 06:00:00'),
(10, 10, 3, '2026-09-12', 'Baik', '2026-09-12 06:15:00', '2026-09-12 06:15:00'),
(11, 11, 3, '2026-09-18', 'Baik', '2026-09-18 06:55:00', '2026-09-18 06:55:00'),
(12, 12, 4, '2026-09-22', 'Baik', '2026-09-22 06:34:00', '2026-09-22 06:34:00'),
(13, 13, 3, '2026-09-18', 'Rusak Ringan', '2026-09-18 06:00:00', '2026-09-18 06:00:00'),
(14, 14, 3, '2026-09-27', 'Baik', '2026-09-27 06:04:00', '2026-09-27 06:04:00'),
(15, 15, 2, '2026-09-16', 'Baik', '2026-09-16 06:06:00', '2026-09-16 06:06:00'),
(16, 16, 4, '2026-09-28', 'Baik', '2026-09-28 06:39:00', '2026-09-28 06:39:00'),
(17, 17, 2, '2026-09-18', 'Baik', '2026-09-18 06:46:00', '2026-09-18 06:46:00'),
(18, 18, 2, '2026-09-28', 'Baik', '2026-09-28 06:50:00', '2026-09-28 06:50:00'),
(19, 19, 3, '2026-09-22', 'Baik', '2026-09-22 06:11:00', '2026-09-22 06:11:00'),
(20, 20, 2, '2026-09-20', 'Baik', '2026-09-20 06:28:00', '2026-09-20 06:28:00'),
(21, 21, 4, '2026-09-22', 'Baik', '2026-09-22 06:01:00', '2026-09-22 06:01:00'),
(22, 22, 4, '2026-09-24', 'Baik', '2026-09-24 06:43:00', '2026-09-24 06:43:00'),
(23, 23, 2, '2026-09-24', 'Baik', '2026-09-24 06:27:00', '2026-09-24 06:27:00'),
(24, 24, 2, '2026-09-27', 'Baik', '2026-09-27 06:21:00', '2026-09-27 06:21:00'),
(25, 25, 3, '2026-09-27', 'Baik', '2026-09-27 06:28:00', '2026-09-27 06:28:00'),
(26, 26, 3, '2026-09-29', 'Baik', '2026-09-29 06:05:00', '2026-09-29 06:05:00'),
(27, 27, 3, '2026-10-03', 'Baik', '2026-10-03 06:46:00', '2026-10-03 06:46:00'),
(28, 28, 4, '2026-10-05', 'Baik', '2026-10-05 06:11:00', '2026-10-05 06:11:00'),
(29, 29, 4, '2026-10-01', 'Baik', '2026-10-01 06:28:00', '2026-10-01 06:28:00'),
(30, 30, 2, '2026-09-30', 'Baik', '2026-09-30 06:36:00', '2026-09-30 06:36:00'),
(31, 31, 4, '2026-10-02', 'Baik', '2026-10-02 06:04:00', '2026-10-02 06:04:00'),
(32, 32, 2, '2026-10-02', 'Baik', '2026-10-02 06:29:00', '2026-10-02 06:29:00'),
(33, 33, 2, '2026-10-05', 'Baik', '2026-10-05 06:10:00', '2026-10-05 06:10:00'),
(34, 34, 2, '2026-10-02', 'Baik', '2026-10-02 06:08:00', '2026-10-02 06:08:00'),
(35, 35, 2, '2026-10-03', 'Baik', '2026-10-03 06:46:00', '2026-10-03 06:46:00'),
(36, 36, 2, '2026-10-08', 'Baik', '2026-10-08 06:49:00', '2026-10-08 06:49:00'),
(37, 37, 2, '2026-10-07', 'Baik', '2026-10-07 06:02:00', '2026-10-07 06:02:00'),
(38, 38, 4, '2026-10-06', 'Baik', '2026-10-06 06:42:00', '2026-10-06 06:42:00'),
(39, 39, 4, '2026-10-08', 'Baik', '2026-10-08 06:21:00', '2026-10-08 06:21:00'),
(40, 40, 3, '2026-10-10', 'Baik', '2026-10-10 06:31:00', '2026-10-10 06:31:00'),
(41, 41, 3, '2026-10-08', 'Baik', '2026-10-08 06:24:00', '2026-10-08 06:24:00'),
(42, 42, 2, '2026-10-08', 'Baik', '2026-10-08 06:54:00', '2026-10-08 06:54:00'),
(43, 43, 2, '2026-10-09', 'Baik', '2026-10-09 06:49:00', '2026-10-09 06:49:00'),
(44, 44, 3, '2026-10-15', 'Baik', '2026-10-15 06:13:00', '2026-10-15 06:13:00'),
(45, 45, 3, '2026-10-10', 'Baik', '2026-10-10 06:54:00', '2026-10-10 06:54:00'),
(46, 46, 4, '2026-10-13', 'Baik', '2026-10-13 06:03:00', '2026-10-13 06:03:00'),
(47, 47, 4, '2026-10-21', 'Baik', '2026-10-21 06:24:00', '2026-10-21 06:24:00'),
(48, 48, 2, '2026-10-20', 'Baik', '2026-10-20 06:30:00', '2026-10-20 06:30:00'),
(49, 49, 4, '2026-10-22', 'Baik', '2026-10-22 06:25:00', '2026-10-22 06:25:00'),
(50, 50, 4, '2026-10-13', 'Baik', '2026-10-13 06:04:00', '2026-10-13 06:04:00'),
(51, 51, 3, '2026-10-15', 'Baik', '2026-10-15 06:46:00', '2026-10-15 06:46:00'),
(52, 52, 4, '2026-10-16', 'Baik', '2026-10-16 06:16:00', '2026-10-16 06:16:00'),
(53, 53, 2, '2026-10-17', 'Rusak Berat', '2026-10-17 06:05:00', '2026-10-17 06:05:00'),
(54, 54, 2, '2026-10-26', 'Baik', '2026-10-26 06:50:00', '2026-10-26 06:50:00'),
(55, 55, 4, '2026-10-26', 'Rusak Ringan', '2026-10-26 06:50:00', '2026-10-26 06:50:00'),
(56, 56, 2, '2026-10-22', 'Baik', '2026-10-22 06:57:00', '2026-10-22 06:57:00'),
(57, 57, 4, '2026-10-30', 'Baik', '2026-10-30 06:03:00', '2026-10-30 06:03:00'),
(58, 58, 4, '2026-10-20', 'Baik', '2026-10-20 06:02:00', '2026-10-20 06:02:00'),
(59, 59, 2, '2026-10-27', 'Baik', '2026-10-27 06:58:00', '2026-10-27 06:58:00'),
(60, 60, 3, '2026-10-30', 'Baik', '2026-10-30 06:52:00', '2026-10-30 06:52:00'),
(61, 61, 2, '2026-10-24', 'Baik', '2026-10-24 06:06:00', '2026-10-24 06:06:00'),
(62, 62, 2, '2026-10-23', 'Baik', '2026-10-23 06:21:00', '2026-10-23 06:21:00'),
(63, 63, 3, '2026-11-05', 'Baik', '2026-11-05 06:43:00', '2026-11-05 06:43:00'),
(64, 64, 2, '2026-10-26', 'Baik', '2026-10-26 06:54:00', '2026-10-26 06:54:00'),
(65, 65, 3, '2026-11-05', 'Baik', '2026-11-05 06:57:00', '2026-11-05 06:57:00'),
(66, 66, 2, '2026-11-05', 'Baik', '2026-11-05 06:50:00', '2026-11-05 06:50:00'),
(67, 67, 4, '2026-10-28', 'Baik', '2026-10-28 06:42:00', '2026-10-28 06:42:00'),
(68, 68, 3, '2026-10-30', 'Rusak Ringan', '2026-10-30 06:12:00', '2026-10-30 06:12:00'),
(69, 69, 2, '2026-10-29', 'Baik', '2026-10-29 06:40:00', '2026-10-29 06:40:00'),
(70, 70, 4, '2026-11-05', 'Rusak Ringan', '2026-11-05 06:59:00', '2026-11-05 06:59:00'),
(71, 71, 3, '2026-10-31', 'Baik', '2026-10-31 06:47:00', '2026-10-31 06:47:00'),
(72, 72, 4, '2026-11-02', 'Baik', '2026-11-02 06:12:00', '2026-11-02 06:12:00'),
(73, 73, 3, '2026-10-30', 'Baik', '2026-10-30 06:04:00', '2026-10-30 06:04:00'),
(74, 74, 4, '2026-11-02', 'Rusak Berat', '2026-11-02 06:28:00', '2026-11-02 06:28:00'),
(75, 75, 3, '2026-11-01', 'Baik', '2026-11-01 06:05:00', '2026-11-01 06:05:00'),
(76, 76, 3, '2026-11-02', 'Baik', '2026-11-02 06:04:00', '2026-11-02 06:04:00'),
(77, 77, 4, '2026-10-31', 'Baik', '2026-10-31 06:57:00', '2026-10-31 06:57:00'),
(78, 78, 3, '2026-10-31', 'Rusak Ringan', '2026-10-31 06:38:00', '2026-10-31 06:38:00'),
(79, 79, 2, '2026-11-01', 'Baik', '2026-11-01 06:16:00', '2026-11-01 06:16:00'),
(80, 80, 2, '2026-11-03', 'Baik', '2026-11-03 06:57:00', '2026-11-03 06:57:00'),
(81, 81, 3, '2026-11-08', 'Baik', '2026-11-08 06:02:00', '2026-11-08 06:02:00'),
(82, 82, 4, '2026-11-06', 'Baik', '2026-11-06 06:38:00', '2026-11-06 06:38:00'),
(83, 83, 4, '2026-11-05', 'Baik', '2026-11-05 06:54:00', '2026-11-05 06:54:00'),
(84, 84, 3, '2026-11-12', 'Baik', '2026-11-12 06:02:00', '2026-11-12 06:02:00'),
(85, 85, 4, '2026-11-04', 'Baik', '2026-11-04 06:01:00', '2026-11-04 06:01:00'),
(86, 86, 2, '2026-11-17', 'Baik', '2026-11-17 06:50:00', '2026-11-17 06:50:00'),
(87, 87, 3, '2026-11-10', 'Baik', '2026-11-10 06:09:00', '2026-11-10 06:09:00'),
(88, 88, 3, '2026-11-09', 'Baik', '2026-11-09 06:42:00', '2026-11-09 06:42:00'),
(89, 89, 2, '2026-11-18', 'Baik', '2026-11-18 06:33:00', '2026-11-18 06:33:00'),
(90, 90, 4, '2026-11-12', 'Baik', '2026-11-12 06:53:00', '2026-11-12 06:53:00'),
(91, 91, 3, '2026-11-20', 'Baik', '2026-11-20 06:34:00', '2026-11-20 06:34:00'),
(92, 92, 4, '2026-11-17', 'Baik', '2026-11-17 06:02:00', '2026-11-17 06:02:00'),
(93, 93, 3, '2026-11-11', 'Baik', '2026-11-11 06:37:00', '2026-11-11 06:37:00'),
(94, 94, 2, '2026-11-13', 'Baik', '2026-11-13 06:01:00', '2026-11-13 06:01:00'),
(95, 95, 3, '2026-11-16', 'Baik', '2026-11-16 06:27:00', '2026-11-16 06:27:00'),
(96, 96, 4, '2026-11-15', 'Baik', '2026-11-15 06:13:00', '2026-11-15 06:13:00'),
(97, 97, 3, '2026-11-15', 'Baik', '2026-11-15 06:42:00', '2026-11-15 06:42:00'),
(98, 98, 4, '2026-11-25', 'Rusak Ringan', '2026-11-25 06:42:00', '2026-11-25 06:42:00'),
(99, 99, 3, '2026-11-23', 'Baik', '2026-11-23 06:59:00', '2026-11-23 06:59:00'),
(100, 100, 4, '2026-11-19', 'Baik', '2026-11-19 06:49:00', '2026-11-19 06:49:00'),
(101, 101, 2, '2026-11-21', 'Baik', '2026-11-21 06:13:00', '2026-11-21 06:13:00'),
(102, 102, 2, '2026-11-20', 'Baik', '2026-11-20 06:42:00', '2026-11-20 06:42:00'),
(103, 103, 4, '2026-11-22', 'Baik', '2026-11-22 06:20:00', '2026-11-22 06:20:00'),
(104, 104, 3, '2026-11-26', 'Baik', '2026-11-26 06:57:00', '2026-11-26 06:57:00'),
(105, 105, 4, '2026-11-21', 'Hilang', '2026-11-21 06:46:00', '2026-11-21 06:46:00'),
(106, 106, 2, '2026-11-21', 'Baik', '2026-11-21 06:20:00', '2026-11-21 06:20:00'),
(107, 107, 2, '2026-11-25', 'Baik', '2026-11-25 06:59:00', '2026-11-25 06:59:00'),
(108, 111, 3, '2026-11-27', 'Baik', '2026-11-27 06:19:00', '2026-11-27 06:19:00'),
(109, 115, 2, '2026-11-30', 'Baik', '2026-11-30 06:29:00', '2026-11-30 06:29:00');

-- --------------------------------------------------------

--
-- Struktur dari tabel `peran`
--

CREATE TABLE `peran` (
  `id_peran` bigint(20) UNSIGNED NOT NULL,
  `kode_peran` varchar(20) NOT NULL COMMENT 'ADMIN / KEPALA / SISWA',
  `nama_peran` varchar(60) NOT NULL,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Peran/hak akses pengguna';

--
-- Dumping data untuk tabel `peran`
--

INSERT INTO `peran` (`id_peran`, `kode_peran`, `nama_peran`, `dibuat_pada`, `diubah_pada`) VALUES
(1, 'ADMIN', 'Admin Perpustakaan', '2026-11-27 03:01:08', '2026-11-27 03:01:08'),
(2, 'KEPALA', 'Kepala Perpustakaan', '2026-11-27 03:01:08', '2026-11-27 03:01:08'),
(3, 'SISWA', 'Siswa', '2026-11-27 03:01:08', '2026-11-27 03:01:08');

-- --------------------------------------------------------

--
-- Struktur dari tabel `tahun_ajaran`
--

CREATE TABLE `tahun_ajaran` (
  `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL,
  `kode_tahun_ajaran` varchar(20) NOT NULL COMMENT 'mis. 2026/2027',
  `tanggal_mulai` date NOT NULL,
  `tanggal_selesai` date NOT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT 0,
  `dibuat_pada` timestamp NULL DEFAULT NULL,
  `diubah_pada` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `tahun_ajaran`
--

INSERT INTO `tahun_ajaran` (`id_tahun_ajaran`, `kode_tahun_ajaran`, `tanggal_mulai`, `tanggal_selesai`, `aktif`, `dibuat_pada`, `diubah_pada`) VALUES
(1, '2022/2023', '2022-07-15', '2023-06-30', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(2, '2023/2024', '2023-07-15', '2024-06-30', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(3, '2024/2025', '2024-07-15', '2025-06-30', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(4, '2025/2026', '2025-07-15', '2026-06-30', 0, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, '2026/2027', '2026-07-15', '2027-06-30', 1, '2026-11-27 03:01:10', '2026-11-27 03:01:10');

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Akun login (nama kolom mengikuti konvensi Laravel)';

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `id_peran`, `name`, `email`, `no_hp`, `password`, `aktif`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 2, 'Kepala Perpustakaan', 'kepala@perpus.test', '081234567800', '$2y$12$FtRbKtTMIe8.2OLnH/i2jeGblQUWU.Wx0C2HOO6pqcggXxjbHxzyW', 1, NULL, '2026-11-27 03:01:09', '2026-11-27 03:01:09'),
(2, 1, 'Admin Perpustakaan', 'admin@perpus.test', '081234567801', '$2y$12$r2jFf6aEkrx6fN49HYzeM.QZTJ.xBI8DiwpHYg3tkdmZYomxVZO.e', 1, NULL, '2026-11-27 03:01:09', '2026-11-27 03:01:09'),
(3, 1, 'Nadia Puspitasari', 'nadia.puspitasari@perpus.test', '081234567802', '$2y$12$du.7HnHmiZcW5v9eNYOzC.Nqp9NwhxHtF7LVGk9JIEJMnW9HsUKeK', 1, NULL, '2026-11-27 03:01:09', '2026-11-27 03:01:09'),
(4, 1, 'Rizal Firmansyah', 'rizal.firmansyah@perpus.test', '081234567803', '$2y$12$HZbRqrWxfSIFBXo6duZV7e70UA6cQ3wT8E/jtVuCXGRqS6vZzZDFa', 1, NULL, '2026-11-27 03:01:10', '2026-11-27 03:01:10'),
(5, 3, 'Alya Putri Maharani', 'siswa1@perpus.test', '08127000001', '$2y$12$lMxIZaZwm0gbJ0y/a0X83eicGirPql7Tmhx5hViuyDAY3kaM0SSC2', 1, NULL, '2026-11-27 03:01:12', '2026-11-27 03:01:12'),
(6, 3, 'Bagas Pratama', 'siswa2@perpus.test', '08127000002', '$2y$12$cyCllGnOyn..Mx0bo5QEV.3pLCrE9QVQvqANcbj4ACm4iKqDLl24e', 1, NULL, '2026-11-27 03:01:12', '2026-11-27 03:01:12'),
(7, 3, 'Citra Lestari', 'siswa3@perpus.test', '08127000003', '$2y$12$mxqUM1ESWEy6g5znL4rpvOqvNTvP1d8EOsT7BIFSMv6LRmWLzkrhq', 1, NULL, '2026-11-27 03:01:12', '2026-11-27 03:01:12');

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_eksemplar`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_eksemplar` (
`id_eksemplar` bigint(20) unsigned
,`kode_barcode` varchar(30)
,`kondisi` enum('Baik','Rusak Ringan','Rusak Berat')
,`status` enum('Tersedia','Dipinjam','Dalam Perbaikan','Hilang')
,`id_buku` bigint(20) unsigned
,`judul` varchar(255)
,`nomor_panggil` varchar(40)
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
,`status` enum('Aktif','Nonaktif','Lulus')
,`id_anggota` bigint(20) unsigned
,`kode_anggota` varchar(20)
,`nis` varchar(20)
,`nama` varchar(120)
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
-- Stand-in struktur untuk tampilan `v_peminjaman_aktif`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_peminjaman_aktif` (
`id_peminjaman` bigint(20) unsigned
,`kode_peminjaman` varchar(30)
,`tanggal_pinjam` date
,`id_detail_peminjaman` bigint(20) unsigned
,`tanggal_jatuh_tempo` date
,`kode_barcode` varchar(30)
,`judul` varchar(255)
,`nama` varchar(120)
,`nama_kelas` varchar(11)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_pengembalian`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_pengembalian` (
`id_pengembalian` bigint(20) unsigned
,`id_detail_peminjaman` bigint(20) unsigned
,`tanggal_kembali` date
,`kondisi_kembali` enum('Baik','Rusak Ringan','Rusak Berat','Hilang')
,`tanggal_jatuh_tempo` date
,`hari_terlambat` int(8)
,`estimasi_denda_terlambat` bigint(17) unsigned
);

-- --------------------------------------------------------

--
-- Struktur untuk view `v_eksemplar`
--
DROP TABLE IF EXISTS `v_eksemplar`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_eksemplar`  AS SELECT `e`.`id_eksemplar` AS `id_eksemplar`, `e`.`kode_barcode` AS `kode_barcode`, `e`.`kondisi` AS `kondisi`, `e`.`status` AS `status`, `b`.`id_buku` AS `id_buku`, `b`.`judul` AS `judul`, `b`.`nomor_panggil` AS `nomor_panggil`, `k`.`nama_kategori` AS `nama_kategori`, `k`.`rak` AS `kode_rak` FROM ((`eksemplar` `e` join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) join `kategori` `k` on(`k`.`id_kategori` = `b`.`id_kategori`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_keanggotaan`
--
DROP TABLE IF EXISTS `v_keanggotaan`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_keanggotaan`  AS SELECT `ka`.`id_keanggotaan` AS `id_keanggotaan`, `ka`.`nomor_kartu` AS `nomor_kartu`, `ka`.`status` AS `status`, `a`.`id_anggota` AS `id_anggota`, `a`.`kode_anggota` AS `kode_anggota`, `a`.`nis` AS `nis`, `a`.`nama` AS `nama`, `vk`.`id_kelas` AS `id_kelas`, `vk`.`nama_kelas` AS `nama_kelas`, `vk`.`id_tahun_ajaran` AS `id_tahun_ajaran`, `vk`.`kode_tahun_ajaran` AS `kode_tahun_ajaran` FROM ((`keanggotaan` `ka` join `anggota` `a` on(`a`.`id_anggota` = `ka`.`id_anggota`)) join `v_kelas` `vk` on(`vk`.`id_kelas` = `ka`.`id_kelas`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_kelas`
--
DROP TABLE IF EXISTS `v_kelas`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_kelas`  AS SELECT `k`.`id_kelas` AS `id_kelas`, `k`.`id_tahun_ajaran` AS `id_tahun_ajaran`, `ta`.`kode_tahun_ajaran` AS `kode_tahun_ajaran`, `k`.`tingkat` AS `tingkat`, `k`.`jurusan` AS `kode_jurusan`, `k`.`nomor_rombel` AS `nomor_rombel`, concat(`k`.`tingkat`,' ',`k`.`jurusan`,' ',`k`.`nomor_rombel`) AS `nama_kelas` FROM (`kelas` `k` join `tahun_ajaran` `ta` on(`ta`.`id_tahun_ajaran` = `k`.`id_tahun_ajaran`)) ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_peminjaman_aktif`
--
DROP TABLE IF EXISTS `v_peminjaman_aktif`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_peminjaman_aktif`  AS SELECT `p`.`id_peminjaman` AS `id_peminjaman`, `p`.`kode_peminjaman` AS `kode_peminjaman`, `p`.`tanggal_pinjam` AS `tanggal_pinjam`, `dp`.`id_detail_peminjaman` AS `id_detail_peminjaman`, `dp`.`tanggal_jatuh_tempo` AS `tanggal_jatuh_tempo`, `e`.`kode_barcode` AS `kode_barcode`, `b`.`judul` AS `judul`, `va`.`nama` AS `nama`, `va`.`nama_kelas` AS `nama_kelas` FROM (((((`detail_peminjaman` `dp` join `peminjaman` `p` on(`p`.`id_peminjaman` = `dp`.`id_peminjaman`)) join `eksemplar` `e` on(`e`.`id_eksemplar` = `dp`.`id_eksemplar`)) join `buku` `b` on(`b`.`id_buku` = `e`.`id_buku`)) join `v_keanggotaan` `va` on(`va`.`id_keanggotaan` = `p`.`id_keanggotaan`)) left join `pengembalian` `pg` on(`pg`.`id_detail_peminjaman` = `dp`.`id_detail_peminjaman`)) WHERE `pg`.`id_pengembalian` is null ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_pengembalian`
--
DROP TABLE IF EXISTS `v_pengembalian`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_pengembalian`  AS SELECT `pg`.`id_pengembalian` AS `id_pengembalian`, `pg`.`id_detail_peminjaman` AS `id_detail_peminjaman`, `pg`.`tanggal_kembali` AS `tanggal_kembali`, `pg`.`kondisi_kembali` AS `kondisi_kembali`, `dp`.`tanggal_jatuh_tempo` AS `tanggal_jatuh_tempo`, greatest(to_days(`pg`.`tanggal_kembali`) - to_days(`dp`.`tanggal_jatuh_tempo`) - cast(`ats`.`hari_toleransi` as signed),0) AS `hari_terlambat`, least(greatest(to_days(`pg`.`tanggal_kembali`) - to_days(`dp`.`tanggal_jatuh_tempo`) - cast(`ats`.`hari_toleransi` as signed),0) * `ats`.`tarif_denda_per_hari`,`ats`.`denda_maksimal`) AS `estimasi_denda_terlambat` FROM ((`pengembalian` `pg` join `detail_peminjaman` `dp` on(`dp`.`id_detail_peminjaman` = `pg`.`id_detail_peminjaman`)) join `aturan_sirkulasi` `ats` on(`ats`.`id_aturan_sirkulasi` = `dp`.`id_aturan_sirkulasi`)) ;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `anggota`
--
ALTER TABLE `anggota`
  ADD PRIMARY KEY (`id_anggota`),
  ADD UNIQUE KEY `uq_anggota_kode` (`kode_anggota`),
  ADD UNIQUE KEY `uq_anggota_nis` (`nis`),
  ADD UNIQUE KEY `uq_anggota_user` (`id_user`);

--
-- Indeks untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  ADD PRIMARY KEY (`id_aturan_sirkulasi`),
  ADD KEY `fk_aturan_user` (`id_user`);

--
-- Indeks untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`id_audit_log`),
  ADD KEY `fk_audit_user` (`id_user`),
  ADD KEY `idx_audit_aksi` (`aksi`);

--
-- Indeks untuk tabel `buku`
--
ALTER TABLE `buku`
  ADD PRIMARY KEY (`id_buku`),
  ADD UNIQUE KEY `uq_buku_isbn` (`isbn`),
  ADD KEY `fk_buku_kategori` (`id_kategori`),
  ADD KEY `fk_buku_penerbit` (`id_penerbit`),
  ADD KEY `fk_buku_jenis_koleksi` (`id_jenis_koleksi`),
  ADD KEY `idx_buku_judul` (`judul`);

--
-- Indeks untuk tabel `buku_pengarang`
--
ALTER TABLE `buku_pengarang`
  ADD PRIMARY KEY (`id_buku`,`id_pengarang`),
  ADD KEY `fk_bp_pengarang` (`id_pengarang`);

--
-- Indeks untuk tabel `denda`
--
ALTER TABLE `denda`
  ADD PRIMARY KEY (`id_denda`),
  ADD UNIQUE KEY `uq_denda_jenis` (`id_pengembalian`,`jenis_denda`),
  ADD KEY `fk_denda_user` (`id_user`),
  ADD KEY `idx_denda_status` (`status_bayar`);

--
-- Indeks untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  ADD PRIMARY KEY (`id_detail_peminjaman`),
  ADD UNIQUE KEY `uq_detail_peminjaman` (`id_peminjaman`,`id_eksemplar`),
  ADD KEY `fk_detail_eksemplar` (`id_eksemplar`),
  ADD KEY `fk_detail_aturan` (`id_aturan_sirkulasi`);

--
-- Indeks untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  ADD PRIMARY KEY (`id_eksemplar`),
  ADD UNIQUE KEY `uq_eksemplar_barcode` (`kode_barcode`),
  ADD KEY `fk_eksemplar_buku` (`id_buku`),
  ADD KEY `idx_eksemplar_status` (`status`);

--
-- Indeks untuk tabel `jenis_koleksi`
--
ALTER TABLE `jenis_koleksi`
  ADD PRIMARY KEY (`id_jenis_koleksi`),
  ADD UNIQUE KEY `uq_jenis_koleksi_nama` (`nama_jenis`);

--
-- Indeks untuk tabel `kategori`
--
ALTER TABLE `kategori`
  ADD PRIMARY KEY (`id_kategori`),
  ADD UNIQUE KEY `uq_kategori_kode` (`kode_kategori`),
  ADD UNIQUE KEY `uq_kategori_nama` (`nama_kategori`);

--
-- Indeks untuk tabel `keanggotaan`
--
ALTER TABLE `keanggotaan`
  ADD PRIMARY KEY (`id_keanggotaan`),
  ADD UNIQUE KEY `uq_keanggotaan_kartu` (`nomor_kartu`),
  ADD UNIQUE KEY `uq_keanggotaan_anggota_kelas` (`id_anggota`,`id_kelas`),
  ADD KEY `fk_keanggotaan_kelas` (`id_kelas`);

--
-- Indeks untuk tabel `kelas`
--
ALTER TABLE `kelas`
  ADD PRIMARY KEY (`id_kelas`),
  ADD UNIQUE KEY `uq_kelas` (`id_tahun_ajaran`,`tingkat`,`jurusan`,`nomor_rombel`);

--
-- Indeks untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD PRIMARY KEY (`id_peminjaman`),
  ADD UNIQUE KEY `uq_peminjaman_kode` (`kode_peminjaman`),
  ADD KEY `fk_peminjaman_keanggotaan` (`id_keanggotaan`),
  ADD KEY `fk_peminjaman_user` (`id_user`),
  ADD KEY `idx_peminjaman_tanggal` (`tanggal_pinjam`);

--
-- Indeks untuk tabel `penerbit`
--
ALTER TABLE `penerbit`
  ADD PRIMARY KEY (`id_penerbit`),
  ADD UNIQUE KEY `uq_penerbit_nama` (`nama_penerbit`);

--
-- Indeks untuk tabel `pengarang`
--
ALTER TABLE `pengarang`
  ADD PRIMARY KEY (`id_pengarang`),
  ADD UNIQUE KEY `uq_pengarang_nama` (`nama_pengarang`);

--
-- Indeks untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  ADD PRIMARY KEY (`id_pengembalian`),
  ADD UNIQUE KEY `uq_pengembalian_detail` (`id_detail_peminjaman`),
  ADD KEY `fk_pengembalian_user` (`id_user`),
  ADD KEY `idx_pengembalian_tanggal` (`tanggal_kembali`);

--
-- Indeks untuk tabel `peran`
--
ALTER TABLE `peran`
  ADD PRIMARY KEY (`id_peran`),
  ADD UNIQUE KEY `uq_peran_kode` (`kode_peran`);

--
-- Indeks untuk tabel `tahun_ajaran`
--
ALTER TABLE `tahun_ajaran`
  ADD PRIMARY KEY (`id_tahun_ajaran`),
  ADD UNIQUE KEY `uq_tahun_ajaran_kode` (`kode_tahun_ajaran`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`),
  ADD KEY `fk_users_peran` (`id_peran`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `anggota`
--
ALTER TABLE `anggota`
  MODIFY `id_anggota` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;

--
-- AUTO_INCREMENT untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  MODIFY `id_aturan_sirkulasi` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `id_audit_log` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=43;

--
-- AUTO_INCREMENT untuk tabel `buku`
--
ALTER TABLE `buku`
  MODIFY `id_buku` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT untuk tabel `denda`
--
ALTER TABLE `denda`
  MODIFY `id_denda` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  MODIFY `id_detail_peminjaman` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=122;

--
-- AUTO_INCREMENT untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  MODIFY `id_eksemplar` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=131;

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
  MODIFY `id_keanggotaan` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;

--
-- AUTO_INCREMENT untuk tabel `kelas`
--
ALTER TABLE `kelas`
  MODIFY `id_kelas` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=49;

--
-- AUTO_INCREMENT untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  MODIFY `id_peminjaman` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=70;

--
-- AUTO_INCREMENT untuk tabel `penerbit`
--
ALTER TABLE `penerbit`
  MODIFY `id_penerbit` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `pengarang`
--
ALTER TABLE `pengarang`
  MODIFY `id_pengarang` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  MODIFY `id_pengembalian` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=110;

--
-- AUTO_INCREMENT untuk tabel `peran`
--
ALTER TABLE `peran`
  MODIFY `id_peran` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `tahun_ajaran`
--
ALTER TABLE `tahun_ajaran`
  MODIFY `id_tahun_ajaran` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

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
  ADD CONSTRAINT `fk_anggota_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `aturan_sirkulasi`
--
ALTER TABLE `aturan_sirkulasi`
  ADD CONSTRAINT `fk_aturan_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `buku`
--
ALTER TABLE `buku`
  ADD CONSTRAINT `fk_buku_jenis_koleksi` FOREIGN KEY (`id_jenis_koleksi`) REFERENCES `jenis_koleksi` (`id_jenis_koleksi`),
  ADD CONSTRAINT `fk_buku_kategori` FOREIGN KEY (`id_kategori`) REFERENCES `kategori` (`id_kategori`),
  ADD CONSTRAINT `fk_buku_penerbit` FOREIGN KEY (`id_penerbit`) REFERENCES `penerbit` (`id_penerbit`);

--
-- Ketidakleluasaan untuk tabel `buku_pengarang`
--
ALTER TABLE `buku_pengarang`
  ADD CONSTRAINT `fk_bp_buku` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_bp_pengarang` FOREIGN KEY (`id_pengarang`) REFERENCES `pengarang` (`id_pengarang`);

--
-- Ketidakleluasaan untuk tabel `denda`
--
ALTER TABLE `denda`
  ADD CONSTRAINT `fk_denda_pengembalian` FOREIGN KEY (`id_pengembalian`) REFERENCES `pengembalian` (`id_pengembalian`),
  ADD CONSTRAINT `fk_denda_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `detail_peminjaman`
--
ALTER TABLE `detail_peminjaman`
  ADD CONSTRAINT `fk_detail_aturan` FOREIGN KEY (`id_aturan_sirkulasi`) REFERENCES `aturan_sirkulasi` (`id_aturan_sirkulasi`),
  ADD CONSTRAINT `fk_detail_eksemplar` FOREIGN KEY (`id_eksemplar`) REFERENCES `eksemplar` (`id_eksemplar`),
  ADD CONSTRAINT `fk_detail_peminjaman` FOREIGN KEY (`id_peminjaman`) REFERENCES `peminjaman` (`id_peminjaman`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `eksemplar`
--
ALTER TABLE `eksemplar`
  ADD CONSTRAINT `fk_eksemplar_buku` FOREIGN KEY (`id_buku`) REFERENCES `buku` (`id_buku`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `keanggotaan`
--
ALTER TABLE `keanggotaan`
  ADD CONSTRAINT `fk_keanggotaan_anggota` FOREIGN KEY (`id_anggota`) REFERENCES `anggota` (`id_anggota`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_keanggotaan_kelas` FOREIGN KEY (`id_kelas`) REFERENCES `kelas` (`id_kelas`);

--
-- Ketidakleluasaan untuk tabel `kelas`
--
ALTER TABLE `kelas`
  ADD CONSTRAINT `fk_kelas_tahun_ajaran` FOREIGN KEY (`id_tahun_ajaran`) REFERENCES `tahun_ajaran` (`id_tahun_ajaran`);

--
-- Ketidakleluasaan untuk tabel `peminjaman`
--
ALTER TABLE `peminjaman`
  ADD CONSTRAINT `fk_peminjaman_keanggotaan` FOREIGN KEY (`id_keanggotaan`) REFERENCES `keanggotaan` (`id_keanggotaan`),
  ADD CONSTRAINT `fk_peminjaman_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `pengembalian`
--
ALTER TABLE `pengembalian`
  ADD CONSTRAINT `fk_pengembalian_detail` FOREIGN KEY (`id_detail_peminjaman`) REFERENCES `detail_peminjaman` (`id_detail_peminjaman`),
  ADD CONSTRAINT `fk_pengembalian_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_peran` FOREIGN KEY (`id_peran`) REFERENCES `peran` (`id_peran`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
