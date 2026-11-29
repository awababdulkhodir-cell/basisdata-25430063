-- ============================================================================
-- Praktikum Basis Data - Pertemuan 09 (VIEW, INDEX, & Optimasi EXPLAIN)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

USE kopma_063;

-- ----------------------------------------------------------------------------
-- 1. Pembuatan VIEW Laporan (Tabel Virtual)
-- ----------------------------------------------------------------------------
-- 1a. VIEW Rekapitulasi Transaksi Penjualan Harian Lengkap
CREATE OR REPLACE VIEW v_rekap_penjualan_kopma AS
SELECT
    p.id_penjualan,
    p.no_nota_penjualan,
    p.waktu_penjualan,
    COALESCE(a.nama_anggota, 'Pembeli Umum') AS nama_pembeli,
    pt.nama_petugas AS kasir,
    p.metode_bayar_penjualan,
    SUM(dp.qty_detail_penjualan * dp.harga_satuan_detail_penjualan) AS total_belanja,
    p.bayar_penjualan
FROM penjualan p
LEFT JOIN anggota a ON p.id_anggota = a.id_anggota
INNER JOIN petugas pt ON p.id_petugas = pt.id_petugas
INNER JOIN detail_penjualan dp ON p.id_penjualan = dp.id_penjualan
GROUP BY
    p.id_penjualan, p.no_nota_penjualan, p.waktu_penjualan,
    a.nama_anggota, pt.nama_petugas, p.metode_bayar_penjualan, p.bayar_penjualan;

-- 1b. VIEW Peringatan Stok Kritis Barang Koperasi
CREATE OR REPLACE VIEW v_stok_kritis_kopma AS
SELECT
    kode_barang,
    nama_barang,
    kategori_barang,
    stok_barang,
    stok_min_barang,
    (stok_min_barang - stok_barang) AS kekurangan_stok
FROM barang
WHERE stok_barang <= stok_min_barang;

-- ----------------------------------------------------------------------------
-- 2. Pembuatan INDEX untuk Percepatan Pencarian & Filtering
-- ----------------------------------------------------------------------------
DROP INDEX IF EXISTS idx_barang_kategori ON barang;
CREATE INDEX idx_barang_kategori ON barang (kategori_barang);

DROP INDEX IF EXISTS idx_penjualan_waktu ON penjualan;
CREATE INDEX idx_penjualan_waktu ON penjualan (waktu_penjualan);

-- ----------------------------------------------------------------------------
-- 3. Pengujian VIEW dan Analisis Rencana Eksekusi (EXPLAIN)
-- ----------------------------------------------------------------------------
SELECT * FROM v_rekap_penjualan_kopma;
SELECT * FROM v_stok_kritis_kopma;

EXPLAIN SELECT kode_barang, nama_barang, stok_barang
FROM barang
WHERE kategori_barang = 'ATK';