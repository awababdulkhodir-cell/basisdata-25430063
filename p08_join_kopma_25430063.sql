-- ============================================================================
-- Praktikum Basis Data - Pertemuan 08 (Multi-Table Query: JOIN & SUBQUERY)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

USE kopma_063;

-- ----------------------------------------------------------------------------
-- 1. INNER JOIN Multi-Tabel (Rincian Nota Penjualan, Barang, & Kasir)
-- ----------------------------------------------------------------------------
SELECT
    p.no_nota_penjualan,
    p.waktu_penjualan,
    pt.nama_petugas AS kasir,
    b.kode_barang,
    b.nama_barang,
    dp.qty_detail_penjualan AS qty,
    dp.harga_satuan_detail_penjualan AS harga_satuan,
    (dp.qty_detail_penjualan * dp.harga_satuan_detail_penjualan) AS subtotal
FROM penjualan p
INNER JOIN petugas pt ON p.id_petugas = pt.id_petugas
INNER JOIN detail_penjualan dp ON p.id_penjualan = dp.id_penjualan
INNER JOIN barang b ON dp.id_barang = b.id_barang
ORDER BY p.no_nota_penjualan ASC, b.kode_barang ASC;

-- ----------------------------------------------------------------------------
-- 2. LEFT JOIN (Menampilkan Seluruh Transaksi Penjualan Termasuk Pembeli Umum)
-- ----------------------------------------------------------------------------
SELECT
    p.no_nota_penjualan,
    p.waktu_penjualan,
    COALESCE(a.nama_anggota, 'Pembeli Umum (Non-Anggota)') AS nama_pembeli,
    a.nim_anggota,
    p.metode_bayar_penjualan,
    p.bayar_penjualan
FROM penjualan p
LEFT JOIN anggota a ON p.id_anggota = a.id_anggota
ORDER BY p.waktu_penjualan ASC;

-- ----------------------------------------------------------------------------
-- 3. LEFT JOIN + IS NULL (Mendeteksi Anggota yang Belum Pernah Bertransaksi)
-- ----------------------------------------------------------------------------
SELECT
    a.no_anggota,
    a.nim_anggota,
    a.nama_anggota,
    a.prodi_anggota,
    a.status_anggota
FROM anggota a
LEFT JOIN penjualan p ON a.id_anggota = p.id_anggota
WHERE p.id_penjualan IS NULL;

-- ----------------------------------------------------------------------------
-- 4. SUBQUERY Non-Korelasi (Barang dengan Harga Jual di Atas Rata-Rata)
-- ----------------------------------------------------------------------------
SELECT
    kode_barang,
    nama_barang,
    kategori_barang,
    harga_jual_barang
FROM barang
WHERE harga_jual_barang > (
    SELECT AVG(harga_jual_barang)
    FROM barang
)
ORDER BY harga_jual_barang DESC;

-- ----------------------------------------------------------------------------
-- 5. SUBQUERY dengan IN (Barang yang Pernah Dibeli dari Pemasok)
-- ----------------------------------------------------------------------------
SELECT
    kode_barang,
    nama_barang,
    stok_barang
FROM barang
WHERE id_barang IN (
    SELECT DISTINCT id_barang
    FROM detail_pembelian
);