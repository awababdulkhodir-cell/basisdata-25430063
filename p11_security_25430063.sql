-- ============================================================================
-- Praktikum Basis Data - Pertemuan 11 (Keamanan & Hak Akses: GRANT & REVOKE)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Pembuatan Akun Peran Admin Proyek Ber-NIM
-- ----------------------------------------------------------------------------
DROP USER IF EXISTS 'adm_keuangan_063'@'localhost';
DROP USER IF EXISTS 'adm_logistik_063'@'localhost';

CREATE USER 'adm_keuangan_063'@'localhost' IDENTIFIED BY 'KeuanganNiaga#063';
CREATE USER 'adm_logistik_063'@'localhost' IDENTIFIED BY 'LogistikNiaga#063';

-- ----------------------------------------------------------------------------
-- 2. Pemberian Hak Akses Spesifik Peran (Matriks CRUD Modul 2)
-- ----------------------------------------------------------------------------
-- Peran Keuangan: Verifikasi pembayaran & pantau dashboard pesanan
GRANT SELECT, UPDATE (status_pembayaran, id_admin) ON toko_063.pembayaran TO 'adm_keuangan_063'@'localhost';
GRANT SELECT, UPDATE (status_pesanan) ON toko_063.pesanan TO 'adm_keuangan_063'@'localhost';
GRANT SELECT ON toko_063.v_monitoring_pesanan TO 'adm_keuangan_063'@'localhost';
GRANT EXECUTE ON PROCEDURE toko_063.sp_verifikasi_pembayaran TO 'adm_keuangan_063'@'localhost';

-- Peran Logistik: Kelola pengiriman, resi, & pantau stok kritis produk
GRANT SELECT, INSERT, UPDATE ON toko_063.pengiriman TO 'adm_logistik_063'@'localhost';
GRANT SELECT, UPDATE (status_pesanan) ON toko_063.pesanan TO 'adm_logistik_063'@'localhost';
GRANT SELECT ON toko_063.v_produk_stok_kritis TO 'adm_logistik_063'@'localhost';
GRANT SELECT ON toko_063.v_monitoring_pesanan TO 'adm_logistik_063'@'localhost';

FLUSH PRIVILEGES;

-- ----------------------------------------------------------------------------
-- 3. Verifikasi & Simulasi REVOKE
-- ----------------------------------------------------------------------------
SHOW GRANTS FOR 'adm_keuangan_063'@'localhost';
SHOW GRANTS FOR 'adm_logistik_063'@'localhost';