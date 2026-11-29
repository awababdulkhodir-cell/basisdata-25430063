-- ============================================================================
-- Praktikum Basis Data - Pertemuan 09 (VIEW, INDEX, & Optimasi EXPLAIN)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

USE toko_063;

-- ----------------------------------------------------------------------------
-- 1. VIEW KI-01: Daftar Produk Aktif dengan Stok Kritis
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_produk_stok_kritis AS
SELECT
    id_produk,
    sku_produk,
    nama_produk,
    kategori_produk,
    harga_produk,
    stok_produk,
    stok_min_produk
FROM produk
WHERE status_produk = 'aktif'
  AND stok_produk <= stok_min_produk;

-- ----------------------------------------------------------------------------
-- 2. VIEW KI-02, KI-03, & KI-04: Dashboard Monitoring Pesanan, Bayar, & Kirim
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_monitoring_pesanan AS
SELECT
    ps.id_pesanan,
    ps.no_pesanan,
    ps.waktu_pesanan,
    pl.kode_pelanggan,
    pl.nama_pelanggan,
    ps.ongkir_pesanan,
    ps.diskon_pesanan,
    ps.status_pesanan,
    COALESCE(pb.kode_pembayaran, 'BELUM BAYAR') AS kode_pembayaran,
    COALESCE(pb.status_pembayaran, '-') AS status_pembayaran,
    COALESCE(adm.nama_admin, 'Belum Diverifikasi') AS verifikator_keuangan,
    COALESCE(pg.no_resi_pengiriman, 'BELUM DIKIRIM') AS no_resi_pengiriman,
    COALESCE(pg.status_pengiriman, '-') AS status_pengiriman
FROM pesanan ps
INNER JOIN pelanggan pl ON ps.id_pelanggan = pl.id_pelanggan
LEFT JOIN pembayaran pb ON ps.id_pesanan = pb.id_pesanan
LEFT JOIN admin adm ON pb.id_admin = adm.id_admin
LEFT JOIN pengiriman pg ON ps.id_pesanan = pg.id_pesanan;

-- ----------------------------------------------------------------------------
-- 3. VIEW KI-05: Laporan Peringkat Produk Terlaris (Pesanan Non-Batal)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW v_produk_terlaris AS
SELECT
    pr.sku_produk,
    pr.nama_produk,
    pr.kategori_produk,
    COALESCE(SUM(dp.qty_detail_pesanan), 0) AS total_unit_terjual,
    COALESCE(SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail_pesanan), 0.00) AS total_omzet
FROM produk pr
LEFT JOIN detail_pesanan dp ON pr.id_produk = dp.id_produk
LEFT JOIN pesanan ps ON dp.id_pesanan = ps.id_pesanan AND ps.status_pesanan <> 'batal'
WHERE pr.status_produk = 'aktif'
GROUP BY pr.id_produk, pr.sku_produk, pr.nama_produk, pr.kategori_produk;

-- ----------------------------------------------------------------------------
-- 4. Pembuatan INDEX untuk Optimasi Pencarian Status & Kategori
-- ----------------------------------------------------------------------------
DROP INDEX IF EXISTS idx_produk_kategori_status ON produk;
CREATE INDEX idx_produk_kategori_status ON produk (kategori_produk, status_produk);

DROP INDEX IF EXISTS idx_pesanan_status_waktu ON pesanan;
CREATE INDEX idx_pesanan_status_waktu ON pesanan (status_pesanan, waktu_pesanan);

DROP INDEX IF EXISTS idx_pembayaran_status ON pembayaran;
CREATE INDEX idx_pembayaran_status ON pembayaran (status_pembayaran);

-- ----------------------------------------------------------------------------
-- 5. Pengujian VIEW & Analisis Rencana Eksekusi (EXPLAIN)
-- ----------------------------------------------------------------------------
SELECT * FROM v_produk_stok_kritis;
SELECT no_pesanan, nama_pelanggan, status_pesanan, status_pembayaran, no_resi_pengiriman FROM v_monitoring_pesanan;
SELECT * FROM v_produk_terlaris ORDER BY total_unit_terjual DESC;

EXPLAIN SELECT no_pesanan, waktu_pesanan, status_pesanan
FROM pesanan
WHERE status_pesanan = 'diproses';