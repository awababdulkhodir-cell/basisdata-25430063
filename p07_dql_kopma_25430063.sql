-- ============================================================================
-- Praktikum Basis Data - Pertemuan 07 (Data Query Language: Agregasi & Filter)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

USE kopma_063;

-- ----------------------------------------------------------------------------
-- 1. Proyeksi Kolom & Kalkulasi Aritmatika (Margin Keuntungan per Barang)
-- ----------------------------------------------------------------------------
SELECT
    kode_barang,
    nama_barang,
    kategori_barang,
    harga_beli_barang,
    harga_jual_barang,
    (harga_jual_barang - harga_beli_barang) AS margin_satuan,
    stok_barang
FROM barang
ORDER BY margin_satuan DESC;

-- ----------------------------------------------------------------------------
-- 2. Filtering Kondisi Majemuk (Peringatan Stok Kritis: stok_barang <= stok_min_barang)
-- ----------------------------------------------------------------------------
SELECT
    kode_barang,
    nama_barang,
    kategori_barang,
    stok_barang,
    stok_min_barang
FROM barang
WHERE stok_barang <= stok_min_barang
ORDER BY stok_barang ASC;

-- ----------------------------------------------------------------------------
-- 3. Filtering Pola (LIKE), Rentang (BETWEEN), & Nilai Kosong (IS NULL)
-- ----------------------------------------------------------------------------
-- 3a. Anggota aktif dari program studi berakhiran 'Informatika' atau 'Komputer'
SELECT
    no_anggota,
    nim_anggota,
    nama_anggota,
    prodi_anggota,
    status_anggota
FROM anggota
WHERE status_anggota = 'aktif'
  AND (prodi_anggota LIKE '%Komputer%' OR prodi_anggota LIKE '%Informatika%');

-- 3b. Transaksi penjualan dari pembeli non-anggota (umum)
SELECT
    no_nota_penjualan,
    waktu_penjualan,
    metode_bayar_penjualan,
    bayar_penjualan
FROM penjualan
WHERE id_anggota IS NULL;

-- ----------------------------------------------------------------------------
-- 4. Fungsi Agregasi & Pengelompokan (GROUP BY)
-- ----------------------------------------------------------------------------
-- 4a. Ringkasan jumlah item, total stok, dan rata-rata harga jual per kategori
SELECT
    kategori_barang,
    COUNT(*) AS jumlah_jenis_barang,
    SUM(stok_barang) AS total_unit_stok,
    ROUND(AVG(harga_jual_barang), 2) AS rata_rata_harga_jual,
    MIN(harga_jual_barang) AS harga_termurah,
    MAX(harga_jual_barang) AS harga_termahal
FROM barang
GROUP BY kategori_barang
ORDER BY total_unit_stok DESC;

-- 4b. Rekapitulasi omzet dan frekuensi transaksi per metode pembayaran
SELECT
    metode_bayar_penjualan,
    COUNT(id_penjualan) AS jumlah_transaksi,
    SUM(bayar_penjualan) AS total_uang_diterima,
    ROUND(AVG(bayar_penjualan), 2) AS rata_rata_pembayaran
FROM penjualan
GROUP BY metode_bayar_penjualan;

-- ----------------------------------------------------------------------------
-- 5. Penyaringan Kelompok dengan HAVING (Kategori dengan Total Stok >= 15)
-- ----------------------------------------------------------------------------
SELECT
    kategori_barang,
    COUNT(*) AS jumlah_jenis_barang,
    SUM(stok_barang) AS total_unit_stok
FROM barang
GROUP BY kategori_barang
HAVING SUM(stok_barang) >= 15
ORDER BY total_unit_stok DESC;