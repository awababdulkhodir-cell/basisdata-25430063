-- ============================================================================
-- Praktikum Basis Data - Pertemuan 06 (Data Manipulation Language)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

USE kopma_063;

-- Bersihkan data lama secara berurutan (anak -> induk) agar skrip idempoten
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE detail_pembelian;
TRUNCATE TABLE pembelian;
TRUNCATE TABLE detail_penjualan;
TRUNCATE TABLE penjualan;
TRUNCATE TABLE barang;
TRUNCATE TABLE pemasok;
TRUNCATE TABLE anggota;
TRUNCATE TABLE petugas;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. INSERT Data Master (Induk)
-- ----------------------------------------------------------------------------
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas, status_petugas) VALUES
('PTG-01', 'Rina Marlina', 'ketua', 'aktif'),
('PTG-02', 'Dimas Pratama', 'kasir', 'aktif'),
('PTG-03', 'Fajar Nugroho', 'gudang', 'aktif');

INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tanggal_daftar_anggota, status_anggota) VALUES
('KOP-2026-001', '25430063', 'Awab Abdul Khodir', 'Ilmu Komputer', '081234560063', '2026-09-01', 'aktif'),
('KOP-2026-002', '25430014', 'Siti Rahmawati', 'Sistem Informasi', '081234560014', '2026-09-02', 'aktif'),
('KOP-2026-003', '25430029', 'Budi Santoso', 'Teknik Informatika', '081234560029', '2026-09-03', 'aktif'),
('KOP-2026-004', '25430041', 'Nadia Putri', 'Manajemen', '081234560041', '2026-09-05', 'nonaktif');

INSERT INTO pemasok (kode_pemasok, nama_pemasok, alamat_pemasok, no_hp_pemasok) VALUES
('SUP-01', 'CV Sumber Pustaka Lampung', 'Jl. ZA Pagar Alam No. 45, Bandar Lampung', '0721701122'),
('SUP-02', 'PT Tirta Segar Nusantara', 'Jl. Soekarno-Hatta Km. 8, Metro', '0725418899'),
('SUP-03', 'UD Mitra Kampus Jaya', 'Jl. Jenderal Sudirman No. 12, Metro', '0725423344');

INSERT INTO barang (kode_barang, nama_barang, kategori_barang, satuan_barang, harga_beli_barang, harga_jual_barang, stok_barang, stok_min_barang) VALUES
('BRG-001', 'Buku Tulis Sinar Dunia 58 Lembar', 'ATK', 'pcs', 3500.00, 5000.00, 40, 10),
('BRG-002', 'Pulpen Gel Hitam 0.5mm', 'ATK', 'pcs', 2000.00, 3500.00, 60, 15),
('BRG-003', 'Air Mineral Botol 600ml', 'Minuman', 'botol', 2200.00, 3500.00, 48, 12),
('BRG-004', 'Roti Cokelat Keju Kemasan', 'Makanan', 'bungkus', 4500.00, 6500.00, 8, 10),
('BRG-005', 'Kertas HVS A4 80gsm (1 Rim)', 'ATK', 'rim', 44000.00, 52000.00, 4, 5);

-- ----------------------------------------------------------------------------
-- 2. INSERT Data Transaksi Pembelian & Detail Pembelian
-- ----------------------------------------------------------------------------
INSERT INTO pembelian (no_faktur_pembelian, tanggal_pembelian, id_pemasok, id_petugas, status_pembelian) VALUES
('PB-2609-0011', '2026-09-10', 1, 3, 'diterima'),
('PB-2609-0012', '2026-09-12', 2, 3, 'diterima');

INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian) VALUES
(1, 1, 20, 3500.00),
(1, 2, 30, 2000.00),
(2, 3, 24, 2200.00);

-- ----------------------------------------------------------------------------
-- 3. INSERT Data Transaksi Penjualan (Anggota & Pembeli Umum)
-- ----------------------------------------------------------------------------
INSERT INTO penjualan (no_nota_penjualan, waktu_penjualan, id_anggota, id_petugas, metode_bayar_penjualan, bayar_penjualan) VALUES
('PJ-2609-0142', '2026-09-15 09:15:00', 1, 2, 'qris', 20000.00),
('PJ-2609-0143', '2026-09-15 10:30:00', NULL, 2, 'tunai', 15000.00),
('PJ-2609-0144', '2026-09-16 13:45:00', 2, 2, 'transfer', 58500.00);

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES
(1, 1, 2, 5000.00),
(1, 3, 2, 3500.00),
(2, 2, 2, 3500.00),
(2, 4, 1, 6500.00),
(3, 5, 1, 52000.00),
(3, 4, 1, 6500.00);

-- ----------------------------------------------------------------------------
-- 4. UPDATE Data Bersyarat (Penyesuaian Harga & Stok Pasca-Penjualan)
-- ----------------------------------------------------------------------------
UPDATE barang
SET harga_jual_barang = 5500.00
WHERE kode_barang = 'BRG-001';

UPDATE barang
SET stok_barang = stok_barang - 2
WHERE id_barang = 1;

-- ----------------------------------------------------------------------------
-- 5. DELETE Data Bersyarat (Hapus Draf Pembelian Uji)
-- ----------------------------------------------------------------------------
INSERT INTO pembelian (no_faktur_pembelian, tanggal_pembelian, id_pemasok, id_petugas, status_pembelian)
VALUES ('PB-2609-DRAF', '2026-09-20', 3, 3, 'draf');

DELETE FROM pembelian
WHERE no_faktur_pembelian = 'PB-2609-DRAF' AND status_pembelian = 'draf';