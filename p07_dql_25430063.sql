-- ============================================================================
-- Praktikum Basis Data - Pertemuan 07 (Data Query Language: Agregasi & Filter)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

USE toko_063;

-- ----------------------------------------------------------------------------
-- 1. KI-01: Daftar Produk Aktif dengan Stok Kritis (stok_produk <= stok_min_produk)
-- ----------------------------------------------------------------------------
SELECT
    sku_produk,
    nama_produk,
    kategori_produk,
    harga_produk,
    stok_produk,
    stok_min_produk
FROM produk
WHERE status_produk = 'aktif'
  AND stok_produk <= stok_min_produk
ORDER BY stok_produk ASC;

-- ----------------------------------------------------------------------------
-- 2. Rekapitulasi Katalog & Valuasi Aset Stok per Kategori Produk
-- ----------------------------------------------------------------------------
SELECT
    kategori_produk,
    COUNT(*) AS jumlah_sku,
    SUM(stok_produk) AS total_stok,
    SUM(harga_produk * stok_produk) AS total_nilai_aset_stok,
    ROUND(AVG(harga_produk), 2) AS rata_rata_harga
FROM produk
WHERE status_produk = 'aktif'
GROUP BY kategori_produk
ORDER BY total_nilai_aset_stok DESC;

-- ----------------------------------------------------------------------------
-- 3. KI-02: Rekapitulasi Jumlah Pesanan, Total Ongkir, & Diskon per Status
-- ----------------------------------------------------------------------------
SELECT
    status_pesanan,
    COUNT(id_pesanan) AS jumlah_pesanan,
    SUM(ongkir_pesanan) AS total_ongkir,
    SUM(diskon_pesanan) AS total_potongan_diskon
FROM pesanan
GROUP BY status_pesanan
ORDER BY jumlah_pesanan DESC;

-- ----------------------------------------------------------------------------
-- 4. KI-04: Monitoring Pembayaran per Metode & Penyaringan HAVING
-- ----------------------------------------------------------------------------
SELECT
    metode_pembayaran,
    status_pembayaran,
    COUNT(id_pembayaran) AS jumlah_transaksi,
    SUM(jumlah_pembayaran) AS total_nominal
FROM pembayaran
GROUP BY metode_pembayaran, status_pembayaran
HAVING SUM(jumlah_pembayaran) >= 150000
ORDER BY total_nominal DESC;

-- ----------------------------------------------------------------------------
-- 5. Analisis Item Terlaris pada Detail Pesanan (Filter HAVING Total Qty >= 2)
-- ----------------------------------------------------------------------------
SELECT
    id_produk,
    COUNT(DISTINCT id_pesanan) AS muncul_di_pesanan,
    SUM(qty_detail_pesanan) AS total_unit_terjual,
    SUM(qty_detail_pesanan * harga_satuan_detail_pesanan) AS total_omzet_kotor
FROM detail_pesanan
GROUP BY id_produk
HAVING SUM(qty_detail_pesanan) >= 2
ORDER BY total_unit_terjual DESC;