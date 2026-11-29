-- ============================================================================
-- Praktikum Basis Data - Pertemuan 05 (Data Definition Language)
-- Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
-- Nama           : Awab Abdul Khodir
-- NIM            : 25430063
-- Database       : toko_063
-- ============================================================================

DROP DATABASE IF EXISTS toko_063;
CREATE DATABASE toko_063
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE toko_063;

-- ----------------------------------------------------------------------------
-- 1. Tabel Master: pelanggan
-- ----------------------------------------------------------------------------
CREATE TABLE pelanggan (
    id_pelanggan INT UNSIGNED AUTO_INCREMENT,
    kode_pelanggan VARCHAR(15) NOT NULL,
    nama_pelanggan VARCHAR(100) NOT NULL,
    email_pelanggan VARCHAR(100) NOT NULL,
    no_hp_pelanggan VARCHAR(15) NOT NULL,
    alamat_pelanggan TEXT NOT NULL,
    tanggal_daftar_pelanggan DATE NOT NULL,
    status_pelanggan ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    CONSTRAINT pk_pelanggan PRIMARY KEY (id_pelanggan),
    CONSTRAINT uq_pelanggan_kode UNIQUE (kode_pelanggan),
    CONSTRAINT uq_pelanggan_email UNIQUE (email_pelanggan)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Tabel Master: admin
-- ----------------------------------------------------------------------------
CREATE TABLE admin (
    id_admin INT UNSIGNED AUTO_INCREMENT,
    kode_admin VARCHAR(15) NOT NULL,
    nama_admin VARCHAR(100) NOT NULL,
    peran_admin ENUM('superadmin', 'keuangan', 'logistik') NOT NULL,
    status_admin ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    CONSTRAINT pk_admin PRIMARY KEY (id_admin),
    CONSTRAINT uq_admin_kode UNIQUE (kode_admin)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Tabel Master: produk
-- ----------------------------------------------------------------------------
CREATE TABLE produk (
    id_produk INT UNSIGNED AUTO_INCREMENT,
    sku_produk VARCHAR(25) NOT NULL,
    nama_produk VARCHAR(120) NOT NULL,
    kategori_produk VARCHAR(50) NOT NULL,
    harga_produk DECIMAL(12,2) NOT NULL,
    stok_produk INT NOT NULL DEFAULT 0,
    stok_min_produk INT NOT NULL DEFAULT 3,
    status_produk ENUM('aktif', 'arsip') NOT NULL DEFAULT 'aktif',
    CONSTRAINT pk_produk PRIMARY KEY (id_produk),
    CONSTRAINT uq_produk_sku UNIQUE (sku_produk),
    CONSTRAINT chk_produk_harga CHECK (harga_produk >= 0),
    CONSTRAINT chk_produk_stok CHECK (stok_produk >= 0),
    CONSTRAINT chk_produk_stok_min CHECK (stok_min_produk >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Tabel Transaksi Induk: pesanan
-- ----------------------------------------------------------------------------
CREATE TABLE pesanan (
    id_pesanan INT UNSIGNED AUTO_INCREMENT,
    no_pesanan VARCHAR(25) NOT NULL,
    waktu_pesanan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_pelanggan INT UNSIGNED NOT NULL,
    alamat_tujuan_pesanan TEXT NOT NULL,
    ongkir_pesanan DECIMAL(12,2) NOT NULL DEFAULT 0,
    diskon_pesanan DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_pesanan ENUM('menunggu_bayar', 'diproses', 'dikirim', 'selesai', 'batal') NOT NULL DEFAULT 'menunggu_bayar',
    CONSTRAINT pk_pesanan PRIMARY KEY (id_pesanan),
    CONSTRAINT uq_pesanan_no UNIQUE (no_pesanan),
    CONSTRAINT chk_pesanan_ongkir CHECK (ongkir_pesanan >= 0),
    CONSTRAINT chk_pesanan_diskon CHECK (diskon_pesanan >= 0),
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan (id_pelanggan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Tabel Transaksi Anak (Asosiatif): detail_pesanan
-- ----------------------------------------------------------------------------
CREATE TABLE detail_pesanan (
    id_pesanan INT UNSIGNED NOT NULL,
    id_produk INT UNSIGNED NOT NULL,
    qty_detail_pesanan INT NOT NULL,
    harga_satuan_detail_pesanan DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_pesanan PRIMARY KEY (id_pesanan, id_produk),
    CONSTRAINT chk_detail_pesanan_qty CHECK (qty_detail_pesanan > 0),
    CONSTRAINT chk_detail_pesanan_harga CHECK (harga_satuan_detail_pesanan >= 0),
    CONSTRAINT fk_detail_pesanan_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_pesanan_produk FOREIGN KEY (id_produk)
        REFERENCES produk (id_produk)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. Tabel Transaksi Pendukung (0..1): pembayaran
-- ----------------------------------------------------------------------------
CREATE TABLE pembayaran (
    id_pembayaran INT UNSIGNED AUTO_INCREMENT,
    kode_pembayaran VARCHAR(25) NOT NULL,
    id_pesanan INT UNSIGNED NOT NULL,
    waktu_pembayaran DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    metode_pembayaran ENUM('transfer_bank', 'qris', 'ewallet') NOT NULL,
    jumlah_pembayaran DECIMAL(12,2) NOT NULL,
    status_pembayaran ENUM('menunggu', 'terverifikasi', 'ditolak') NOT NULL DEFAULT 'menunggu',
    id_admin INT UNSIGNED NULL,
    CONSTRAINT pk_pembayaran PRIMARY KEY (id_pembayaran),
    CONSTRAINT uq_pembayaran_kode UNIQUE (kode_pembayaran),
    CONSTRAINT uq_pembayaran_pesanan UNIQUE (id_pesanan),
    CONSTRAINT chk_pembayaran_jumlah CHECK (jumlah_pembayaran > 0),
    CONSTRAINT fk_pembayaran_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pembayaran_admin FOREIGN KEY (id_admin)
        REFERENCES admin (id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. Tabel Transaksi Pendukung (0..1): pengiriman
-- ----------------------------------------------------------------------------
CREATE TABLE pengiriman (
    id_pengiriman INT UNSIGNED AUTO_INCREMENT,
    no_resi_pengiriman VARCHAR(35) NOT NULL,
    id_pesanan INT UNSIGNED NOT NULL,
    kurir_pengiriman ENUM('jne', 'jnt', 'sicepat') NOT NULL,
    waktu_kirim_pengiriman DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    waktu_terima_pengiriman DATETIME NULL,
    status_pengiriman ENUM('dikemas', 'dalam_perjalanan', 'terkirim') NOT NULL DEFAULT 'dikemas',
    id_admin INT UNSIGNED NULL,
    CONSTRAINT pk_pengiriman PRIMARY KEY (id_pengiriman),
    CONSTRAINT uq_pengiriman_resi UNIQUE (no_resi_pengiriman),
    CONSTRAINT uq_pengiriman_pesanan UNIQUE (id_pesanan),
    CONSTRAINT fk_pengiriman_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan (id_pesanan)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pengiriman_admin FOREIGN KEY (id_admin)
        REFERENCES admin (id_admin)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;