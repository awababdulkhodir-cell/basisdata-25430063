-- ============================================================================
-- Praktikum Basis Data - Pertemuan 11 (Keamanan & Hak Akses: GRANT & REVOKE)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Pembuatan Akun Peran Operasional Ber-NIM
-- ----------------------------------------------------------------------------
DROP USER IF EXISTS 'kasir_kopma_063'@'localhost';
DROP USER IF EXISTS 'gudang_kopma_063'@'localhost';

CREATE USER 'kasir_kopma_063'@'localhost' IDENTIFIED BY 'KasirKopma#063';
CREATE USER 'gudang_kopma_063'@'localhost' IDENTIFIED BY 'GudangKopma#063';

-- ----------------------------------------------------------------------------
-- 2. Pemberian Hak Akses Minimal (Principle of Least Privilege)
-- ----------------------------------------------------------------------------
-- Kasir: Boleh melihat barang & anggota, mencatat penjualan, serta membaca VIEW rekap
GRANT SELECT ON kopma_063.barang TO 'kasir_kopma_063'@'localhost';
GRANT SELECT ON kopma_063.anggota TO 'kasir_kopma_063'@'localhost';
GRANT SELECT, INSERT ON kopma_063.penjualan TO 'kasir_kopma_063'@'localhost';
GRANT SELECT, INSERT ON kopma_063.detail_penjualan TO 'kasir_kopma_063'@'localhost';
GRANT SELECT ON kopma_063.v_rekap_penjualan_kopma TO 'kasir_kopma_063'@'localhost';

-- Gudang: Boleh mengelola stok barang, pembelian, & memanggil prosedur restok
GRANT SELECT, UPDATE (stok_barang, stok_min_barang) ON kopma_063.barang TO 'gudang_kopma_063'@'localhost';
GRANT SELECT, INSERT ON kopma_063.pembelian TO 'gudang_kopma_063'@'localhost';
GRANT SELECT, INSERT ON kopma_063.detail_pembelian TO 'gudang_kopma_063'@'localhost';
GRANT EXECUTE ON PROCEDURE kopma_063.sp_restok_barang_kopma TO 'gudang_kopma_063'@'localhost';

FLUSH PRIVILEGES;

-- ----------------------------------------------------------------------------
-- 3. Verifikasi & Pencabutan Hak Akses (REVOKE)
-- ----------------------------------------------------------------------------
SHOW GRANTS FOR 'kasir_kopma_063'@'localhost';

-- Contoh pencabutan hak baca anggota jika kebijakan privasi diperketat
REVOKE SELECT ON kopma_063.anggota FROM 'kasir_kopma_063'@'localhost';
FLUSH PRIVILEGES;

SHOW GRANTS FOR 'kasir_kopma_063'@'localhost';