-- ============================================================================
-- Praktikum Basis Data - Pertemuan 10 (FUNCTION, STORED PROCEDURE, & TRIGGER)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

USE kopma_063;

DROP FUNCTION IF EXISTS fn_hitung_subtotal_kopma;
DROP PROCEDURE IF EXISTS sp_restok_barang_kopma;
DROP TRIGGER IF EXISTS trg_potong_stok_penjualan;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. STORED FUNCTION: Menghitung Subtotal Item Penjualan
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_hitung_subtotal_kopma(p_qty INT, p_harga DECIMAL(12,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    RETURN p_qty * p_harga;
END$$

-- ----------------------------------------------------------------------------
-- 2. TRIGGER: Otomatis Memotong Stok Barang Saat Detail Penjualan Ditambahkan
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_potong_stok_penjualan
AFTER INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
    UPDATE barang
    SET stok_barang = stok_barang - NEW.qty_detail_penjualan
    WHERE id_barang = NEW.id_barang;
END$$

-- ----------------------------------------------------------------------------
-- 3. STORED PROCEDURE: Menambah Stok Barang Masuk dari Pemasok
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_restok_barang_kopma(
    IN p_kode_barang VARCHAR(20),
    IN p_jumlah_masuk INT
)
BEGIN
    IF p_jumlah_masuk <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Jumlah barang masuk harus lebih besar dari 0';
    END IF;

    UPDATE barang
    SET stok_barang = stok_barang + p_jumlah_masuk
    WHERE kode_barang = p_kode_barang;
END$$

DELIMITER ;

-- ----------------------------------------------------------------------------
-- 4. Pengujian FUNCTION dan STORED PROCEDURE
-- ----------------------------------------------------------------------------
SELECT
    no_nota_penjualan,
    id_barang,
    qty_detail_penjualan,
    harga_satuan_detail_penjualan,
    fn_hitung_subtotal_kopma(qty_detail_penjualan, harga_satuan_detail_penjualan) AS subtotal_fn
FROM detail_penjualan dp
INNER JOIN penjualan p ON dp.id_penjualan = p.id_penjualan
LIMIT 3;

SELECT kode_barang, nama_barang, stok_barang FROM barang WHERE kode_barang = 'BRG-004';
CALL sp_restok_barang_kopma('BRG-004', 12);
SELECT kode_barang, nama_barang, stok_barang FROM barang WHERE kode_barang = 'BRG-004';