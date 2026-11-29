-- ============================================================================
-- Praktikum Basis Data - Pertemuan 08 (Multi-Table Query: JOIN & SUBQUERY)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

USE toko_063;

-- ----------------------------------------------------------------------------
-- 1. KI-02: Laporan Rincian Pesanan Lengkap (INNER JOIN 4 Tabel)
-- ----------------------------------------------------------------------------
SELECT
    ps.no_pesanan,
    ps.waktu_pesanan,
    pl.nama_pelanggan,
    pr.sku_produk,
    pr.nama_produk,
    dp.qty_detail_pesanan AS qty,
    dp.harga_satuan_detail_pesanan AS harga_satuan,
    (dp.qty_detail_pesanan * dp.harga_satuan_detail_pesanan) AS subtotal_item,
    ps.status_pesanan
FROM pesanan ps
INNER JOIN pelanggan pl ON ps.id_pelanggan = pl.id_pelanggan
INNER JOIN detail_pesanan dp ON ps.id_pesanan = dp.id_pesanan
INNER JOIN produk pr ON dp.id_produk = pr.id_produk
ORDER BY ps.no_pesanan ASC, pr.sku_produk ASC;

-- ----------------------------------------------------------------------------
-- 2. KI-03 & KI-04: Pelacakan Pembayaran & Pengiriman Pesanan (LEFT JOIN)
--    Menampilkan pesanan meskipun belum memiliki catatan bayar atau resi kirim
-- ----------------------------------------------------------------------------
SELECT
    ps.no_pesanan,
    pl.nama_pelanggan,
    ps.status_pesanan,
    COALESCE(pb.kode_pembayaran, 'BELUM BAYAR') AS kode_bayar,
    COALESCE(pb.status_pembayaran, '-') AS status_bayar,
    COALESCE(adm.nama_admin, 'Belum Diverifikasi') AS verifikator_keuangan,
    COALESCE(pg.no_resi_pengiriman, 'BELUM DIKIRIM') AS no_resi,
    COALESCE(pg.status_pengiriman, '-') AS status_kirim
FROM pesanan ps
INNER JOIN pelanggan pl ON ps.id_pelanggan = pl.id_pelanggan
LEFT JOIN pembayaran pb ON ps.id_pesanan = pb.id_pesanan
LEFT JOIN admin adm ON pb.id_admin = adm.id_admin
LEFT JOIN pengiriman pg ON ps.id_pesanan = pg.id_pesanan
ORDER BY ps.waktu_pesanan ASC;

-- ----------------------------------------------------------------------------
-- 3. KI-05: Peringkat Produk Terlaris pada Pesanan Valid (Non-Batal)
-- ----------------------------------------------------------------------------
SELECT
    pr.sku_produk,
    pr.nama_produk,
    pr.kategori_produk,
    COALESCE(SUM(dp.qty_detail_pesanan), 0) AS total_terjual,
    COALESCE(SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail_pesanan), 0.00) AS total_pendapatan
FROM produk pr
LEFT JOIN detail_pesanan dp ON pr.id_produk = dp.id_produk
LEFT JOIN pesanan ps ON dp.id_pesanan = ps.id_pesanan AND ps.status_pesanan <> 'batal'
WHERE pr.status_produk = 'aktif'
GROUP BY pr.id_produk, pr.sku_produk, pr.nama_produk, pr.kategori_produk
ORDER BY total_terjual DESC, total_pendapatan DESC;

-- ----------------------------------------------------------------------------
-- 4. SUBQUERY: Pelanggan yang Memiliki Total Belanja di Atas Rata-Rata Pesanan
-- ----------------------------------------------------------------------------
SELECT
    pl.kode_pelanggan,
    pl.nama_pelanggan,
    ps.no_pesanan,
    pb.jumlah_pembayaran
FROM pelanggan pl
INNER JOIN pesanan ps ON pl.id_pelanggan = ps.id_pelanggan
INNER JOIN pembayaran pb ON ps.id_pesanan = pb.id_pesanan
WHERE pb.status_pembayaran = 'terverifikasi'
  AND pb.jumlah_pembayaran > (
      SELECT AVG(jumlah_pembayaran)
      FROM pembayaran
      WHERE status_pembayaran = 'terverifikasi'
  );