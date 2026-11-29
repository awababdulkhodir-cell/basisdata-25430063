-- ============================================================================
-- Praktikum Basis Data - Pertemuan 10 (FUNCTION, STORED PROCEDURE, & TRIGGER)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

USE toko_063;

DROP FUNCTION IF EXISTS fn_hitung_diskon_p1;
DROP PROCEDURE IF EXISTS sp_verifikasi_pembayaran;
DROP TRIGGER IF EXISTS trg_validasi_dan_potong_stok;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- 1. STORED FUNCTION: Kalkulasi Diskon Personal P = 1% (Belanja >= 200.000)
-- ----------------------------------------------------------------------------
CREATE FUNCTION fn_hitung_diskon_p1(p_total_belanja DECIMAL(12,2))
RETURNS DECIMAL(12,2)
DETERMINISTIC
BEGIN
    IF p_total_belanja >= 200000.00 THEN
        RETURN ROUND(p_total_belanja * 0.01, 2);
    ELSE
        RETURN 0.00;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- 2. TRIGGER BEFORE INSERT: Validasi Batas Maksimal 3 Item (P+2) & Potong Stok
-- ----------------------------------------------------------------------------
CREATE TRIGGER trg_validasi_dan_potong_stok
BEFORE INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    DECLARE v_jumlah_item INT;
    DECLARE v_stok_tersedia INT;

    -- Cek aturan bisnis AB-02: Maksimal P + 2 = 3 jenis item per pesanan
    SELECT COUNT(*) INTO v_jumlah_item
    FROM detail_pesanan
    WHERE id_pesanan = NEW.id_pesanan;

    IF v_jumlah_item >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AB-02: Satu pesanan maksimal memuat 3 jenis produk (P + 2)';
    END IF;

    -- Cek aturan bisnis AB-03: Stok produk aktif harus mencukupi
    SELECT stok_produk INTO v_stok_tersedia
    FROM produk
    WHERE id_produk = NEW.id_produk AND status_produk = 'aktif';

    IF v_stok_tersedia IS NULL OR v_stok_tersedia < NEW.qty_detail_pesanan THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AB-03: Stok produk tidak mencukupi atau produk diarsipkan';
    END IF;

    -- Potong stok produk secara otomatis
    UPDATE produk
    SET stok_produk = stok_produk - NEW.qty_detail_pesanan
    WHERE id_produk = NEW.id_produk;
END$$

-- ----------------------------------------------------------------------------
-- 3. STORED PROCEDURE: Verifikasi Pembayaran & Update Status Pesanan (AB-04)
-- ----------------------------------------------------------------------------
CREATE PROCEDURE sp_verifikasi_pembayaran(
    IN p_kode_pembayaran VARCHAR(25),
    IN p_id_admin INT UNSIGNED
)
BEGIN
    DECLARE v_id_pesanan INT UNSIGNED;

    SELECT id_pesanan INTO v_id_pesanan
    FROM pembayaran
    WHERE kode_pembayaran = p_kode_pembayaran AND status_pembayaran = 'menunggu';

    IF v_id_pesanan IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pembayaran tidak ditemukan atau sudah diverifikasi';
    END IF;

    START TRANSACTION;
        UPDATE pembayaran
        SET status_pembayaran = 'terverifikasi',
            id_admin = p_id_admin
        WHERE kode_pembayaran = p_kode_pembayaran;

        UPDATE pesanan
        SET status_pesanan = 'diproses'
        WHERE id_pesanan = v_id_pesanan;
    COMMIT;
END$$

DELIMITER ;