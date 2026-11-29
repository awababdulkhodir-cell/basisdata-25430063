-- ============================================================================
-- Praktikum Basis Data - Pertemuan 06 (Data Manipulation Language)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

USE toko_063;

-- Bersihkan data lama secara berurutan (anak -> induk) agar skrip idempoten
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE pengiriman;
TRUNCATE TABLE pembayaran;
TRUNCATE TABLE detail_pesanan;
TRUNCATE TABLE pesanan;
TRUNCATE TABLE produk;
TRUNCATE TABLE admin;
TRUNCATE TABLE pelanggan;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. INSERT Data Master: pelanggan, admin, produk
-- ----------------------------------------------------------------------------
INSERT INTO pelanggan (kode_pelanggan, nama_pelanggan, email_pelanggan, no_hp_pelanggan, alamat_pelanggan, tanggal_daftar_pelanggan, status_pelanggan) VALUES
('PLG-0001', 'Awab Abdul Khodir', 'awab.063@niagaaak.id', '081234560063', 'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro', '2026-09-01', 'aktif'),
('PLG-0002', 'Alya Rahmadani', 'alya.rahm@email.id', '081369001122', 'Jl. Soekarno-Hatta No. 88, Labuhan Ratu, Bandar Lampung', '2026-09-04', 'aktif'),
('PLG-0003', 'Rizky Maulana', 'rizky.maulana@email.id', '082177889900', 'Jl. Ahmad Yani No. 24, Yosodadi, Kota Metro', '2026-09-07', 'aktif'),
('PLG-0004', 'Dina Kartika', 'dina.kartika@email.id', '085266554433', 'Jl. Raya Pekalongan No. 10, Lampung Timur', '2026-09-10', 'aktif'),
('PLG-0005', 'Hendra Wijaya', 'hendra.w@email.id', '089611223344', 'Jl. Teuku Umar No. 5, Kedaton, Bandar Lampung', '2026-09-12', 'nonaktif');

INSERT INTO admin (kode_admin, nama_admin, peran_admin, status_admin) VALUES
('ADM-01', 'Awab Abdul Khodir', 'superadmin', 'aktif'),
('ADM-02', 'Nisa Fadilah', 'keuangan', 'aktif'),
('ADM-03', 'Galih Permana', 'logistik', 'aktif');

INSERT INTO produk (sku_produk, nama_produk, kategori_produk, harga_produk, stok_produk, stok_min_produk, status_produk) VALUES
('SKU-ELK-001', 'Mouse Wireless Silent Ergonomic', 'Elektronik', 125000.00, 15, 5, 'aktif'),
('SKU-ELK-002', 'Keyboard Mechanical Compact 75%', 'Elektronik', 350000.00, 2, 4, 'aktif'),
('SKU-ELK-003', 'Kabel Data USB-C Fast Charging 33W', 'Aksesoris', 45000.00, 30, 8, 'aktif'),
('SKU-KMP-001', 'Stand Laptop Aluminium Lipat Minimalis', 'Aksesoris', 95000.00, 3, 5, 'aktif'),
('SKU-KMP-002', 'Tas Ransel Laptop 15.6 Inch Anti Air', 'Fashion', 185000.00, 12, 4, 'aktif'),
('SKU-OLD-001', 'Earphone Kabel Jack 3.5mm (Model Lama)', 'Aksesoris', 35000.00, 0, 3, 'arsip');

-- ----------------------------------------------------------------------------
-- 2. INSERT Data Transaksi: pesanan & detail_pesanan (Maks. 3 item/pesanan, P=1)
-- ----------------------------------------------------------------------------
INSERT INTO pesanan (no_pesanan, waktu_pesanan, id_pelanggan, alamat_tujuan_pesanan, ongkir_pesanan, diskon_pesanan, status_pesanan) VALUES
('ORD-2611-0001', '2026-11-20 08:30:00', 1, 'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro', 10000.00, 2200.00, 'selesai'),
('ORD-2611-0002', '2026-11-22 11:15:00', 2, 'Jl. Soekarno-Hatta No. 88, Labuhan Ratu, Bandar Lampung', 15000.00, 3500.00, 'dikirim'),
('ORD-2611-0003', '2026-11-25 14:40:00', 3, 'Jl. Ahmad Yani No. 24, Yosodadi, Kota Metro', 10000.00, 0.00, 'diproses'),
('ORD-2611-0004', '2026-11-27 16:20:00', 4, 'Jl. Raya Pekalongan No. 10, Lampung Timur', 12000.00, 1850.00, 'menunggu_bayar'),
('ORD-2611-0005', '2026-11-28 09:05:00', 1, 'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro', 10000.00, 0.00, 'batal');

INSERT INTO detail_pesanan (id_pesanan, id_produk, qty_detail_pesanan, harga_satuan_detail_pesanan) VALUES
-- Pesanan 1: 2 jenis produk (<= 3 batas P+2)
(1, 1, 1, 125000.00),
(1, 4, 1, 95000.00),
-- Pesanan 2: 1 jenis produk
(2, 2, 1, 350000.00),
-- Pesanan 3: 3 jenis produk (batas maksimal P+2 = 3)
(3, 3, 2, 45000.00),
(3, 1, 1, 125000.00),
(3, 4, 1, 95000.00),
-- Pesanan 4: 1 jenis produk (menunggu verifikasi bayar)
(4, 5, 1, 185000.00),
-- Pesanan 5: 1 jenis produk (pesanan batal)
(5, 3, 1, 45000.00);

-- ----------------------------------------------------------------------------
-- 3. INSERT Data Pendukung (0..1): pembayaran & pengiriman
-- ----------------------------------------------------------------------------
INSERT INTO pembayaran (kode_pembayaran, id_pesanan, waktu_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran, id_admin) VALUES
('PAY-2611-0001', 1, '2026-11-20 08:45:00', 'qris', 227800.00, 'terverifikasi', 2),
('PAY-2611-0002', 2, '2026-11-22 11:30:00', 'transfer_bank', 361500.00, 'terverifikasi', 2),
('PAY-2611-0003', 3, '2026-11-25 14:55:00', 'ewallet', 320000.00, 'terverifikasi', 2),
('PAY-2611-0004', 4, '2026-11-27 16:35:00', 'qris', 195150.00, 'menunggu', NULL);

INSERT INTO pengiriman (no_resi_pengiriman, id_pesanan, kurir_pengiriman, waktu_kirim_pengiriman, waktu_terima_pengiriman, status_pengiriman, id_admin) VALUES
('JNE-063-2611001', 1, 'jne', '2026-11-20 15:00:00', '2026-11-21 13:20:00', 'terkirim', 3),
('JNT-063-2611002', 2, 'jnt', '2026-11-23 10:15:00', NULL, 'dalam_perjalanan', 3);

-- ----------------------------------------------------------------------------
-- 4. UPDATE Data Bersyarat (Simulasi Pembaruan Harga Katalog & Status)
-- ----------------------------------------------------------------------------
UPDATE produk
SET harga_produk = 130000.00
WHERE sku_produk = 'SKU-ELK-001';

UPDATE pelanggan
SET alamat_pelanggan = 'Jl. Ki Hajar Dewantara No. 15B, Metro Timur, Kota Metro'
WHERE kode_pelanggan = 'PLG-0001';

-- ----------------------------------------------------------------------------
-- 5. DELETE Data Bersyarat (Hapus Draf Pesanan Uji Tanpa Pembayaran)
-- ----------------------------------------------------------------------------
INSERT INTO pesanan (no_pesanan, id_pelanggan, alamat_tujuan_pesanan, status_pesanan)
VALUES ('ORD-2611-TEMP', 3, 'Alamat Uji Sementara', 'batal');

DELETE FROM pesanan
WHERE no_pesanan = 'ORD-2611-TEMP' AND status_pesanan = 'batal';