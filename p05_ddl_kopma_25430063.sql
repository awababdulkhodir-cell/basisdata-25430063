-- ============================================================================
-- Praktikum Basis Data - Pertemuan 05 (Data Definition Language)
-- Studi Kasus : Koperasi Mahasiswa Sejahtera (Kopma)
-- Nama        : Awab Abdul Khodir
-- NIM         : 25430063
-- Database    : kopma_063
-- ============================================================================

DROP DATABASE IF EXISTS kopma_063;
CREATE DATABASE kopma_063
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE kopma_063;

-- ----------------------------------------------------------------------------
-- 1. Tabel Master: petugas
-- ----------------------------------------------------------------------------
CREATE TABLE petugas (
    id_petugas INT UNSIGNED AUTO_INCREMENT,
    kode_petugas VARCHAR(15) NOT NULL,
    nama_petugas VARCHAR(100) NOT NULL,
    peran_petugas ENUM('ketua', 'kasir', 'gudang') NOT NULL,
    status_petugas ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    CONSTRAINT pk_petugas PRIMARY KEY (id_petugas),
    CONSTRAINT uq_petugas_kode UNIQUE (kode_petugas)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Tabel Master: anggota
-- ----------------------------------------------------------------------------
CREATE TABLE anggota (
    id_anggota INT UNSIGNED AUTO_INCREMENT,
    no_anggota VARCHAR(20) NOT NULL,
    nim_anggota VARCHAR(15) NOT NULL,
    nama_anggota VARCHAR(100) NOT NULL,
    prodi_anggota VARCHAR(60) NOT NULL,
    no_hp_anggota VARCHAR(15) NOT NULL,
    tanggal_daftar_anggota DATE NOT NULL,
    status_anggota ENUM('aktif', 'nonaktif') NOT NULL DEFAULT 'aktif',
    CONSTRAINT pk_anggota PRIMARY KEY (id_anggota),
    CONSTRAINT uq_anggota_no UNIQUE (no_anggota),
    CONSTRAINT uq_anggota_nim UNIQUE (nim_anggota)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Tabel Master: pemasok
-- ----------------------------------------------------------------------------
CREATE TABLE pemasok (
    id_pemasok INT UNSIGNED AUTO_INCREMENT,
    kode_pemasok VARCHAR(15) NOT NULL,
    nama_pemasok VARCHAR(100) NOT NULL,
    alamat_pemasok TEXT NOT NULL,
    no_hp_pemasok VARCHAR(15) NOT NULL,
    CONSTRAINT pk_pemasok PRIMARY KEY (id_pemasok),
    CONSTRAINT uq_pemasok_kode UNIQUE (kode_pemasok)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. Tabel Master: barang
-- ----------------------------------------------------------------------------
CREATE TABLE barang (
    id_barang INT UNSIGNED AUTO_INCREMENT,
    kode_barang VARCHAR(20) NOT NULL,
    nama_barang VARCHAR(120) NOT NULL,
    kategori_barang VARCHAR(50) NOT NULL,
    satuan_barang VARCHAR(20) NOT NULL,
    harga_beli_barang DECIMAL(12,2) NOT NULL,
    harga_jual_barang DECIMAL(12,2) NOT NULL,
    stok_barang INT NOT NULL DEFAULT 0,
    stok_min_barang INT NOT NULL DEFAULT 5,
    CONSTRAINT pk_barang PRIMARY KEY (id_barang),
    CONSTRAINT uq_barang_kode UNIQUE (kode_barang),
    CONSTRAINT chk_barang_harga_beli CHECK (harga_beli_barang >= 0),
    CONSTRAINT chk_barang_harga_jual CHECK (harga_jual_barang >= 0),
    CONSTRAINT chk_barang_stok CHECK (stok_barang >= 0),
    CONSTRAINT chk_barang_stok_min CHECK (stok_min_barang >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. Tabel Transaksi Induk: penjualan
-- ----------------------------------------------------------------------------
CREATE TABLE penjualan (
    id_penjualan INT UNSIGNED AUTO_INCREMENT,
    no_nota_penjualan VARCHAR(25) NOT NULL,
    waktu_penjualan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_anggota INT UNSIGNED NULL,
    id_petugas INT UNSIGNED NOT NULL,
    metode_bayar_penjualan ENUM('tunai', 'qris', 'transfer') NOT NULL,
    bayar_penjualan DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_penjualan PRIMARY KEY (id_penjualan),
    CONSTRAINT uq_penjualan_nota UNIQUE (no_nota_penjualan),
    CONSTRAINT chk_penjualan_bayar CHECK (bayar_penjualan >= 0),
    CONSTRAINT fk_penjualan_anggota FOREIGN KEY (id_anggota)
        REFERENCES anggota (id_anggota)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_penjualan_petugas FOREIGN KEY (id_petugas)
        REFERENCES petugas (id_petugas)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. Tabel Transaksi Anak (Asosiatif): detail_penjualan
-- ----------------------------------------------------------------------------
CREATE TABLE detail_penjualan (
    id_penjualan INT UNSIGNED NOT NULL,
    id_barang INT UNSIGNED NOT NULL,
    qty_detail_penjualan INT NOT NULL,
    harga_satuan_detail_penjualan DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_penjualan PRIMARY KEY (id_penjualan, id_barang),
    CONSTRAINT chk_detail_penjualan_qty CHECK (qty_detail_penjualan > 0),
    CONSTRAINT chk_detail_penjualan_harga CHECK (harga_satuan_detail_penjualan >= 0),
    CONSTRAINT fk_detail_penjualan_penjualan FOREIGN KEY (id_penjualan)
        REFERENCES penjualan (id_penjualan)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_penjualan_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. Tabel Transaksi Induk: pembelian
-- ----------------------------------------------------------------------------
CREATE TABLE pembelian (
    id_pembelian INT UNSIGNED AUTO_INCREMENT,
    no_faktur_pembelian VARCHAR(30) NOT NULL,
    tanggal_pembelian DATE NOT NULL,
    id_pemasok INT UNSIGNED NOT NULL,
    id_petugas INT UNSIGNED NOT NULL,
    status_pembelian ENUM('draf', 'diterima', 'batal') NOT NULL DEFAULT 'diterima',
    CONSTRAINT pk_pembelian PRIMARY KEY (id_pembelian),
    CONSTRAINT uq_pembelian_faktur UNIQUE (no_faktur_pembelian),
    CONSTRAINT fk_pembelian_pemasok FOREIGN KEY (id_pemasok)
        REFERENCES pemasok (id_pemasok)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_pembelian_petugas FOREIGN KEY (id_petugas)
        REFERENCES petugas (id_petugas)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 8. Tabel Transaksi Anak (Asosiatif): detail_pembelian
-- ----------------------------------------------------------------------------
CREATE TABLE detail_pembelian (
    id_pembelian INT UNSIGNED NOT NULL,
    id_barang INT UNSIGNED NOT NULL,
    qty_detail_pembelian INT NOT NULL,
    harga_beli_detail_pembelian DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_detail_pembelian PRIMARY KEY (id_pembelian, id_barang),
    CONSTRAINT chk_detail_pembelian_qty CHECK (qty_detail_pembelian > 0),
    CONSTRAINT chk_detail_pembelian_harga CHECK (harga_beli_detail_pembelian >= 0),
    CONSTRAINT fk_detail_pembelian_pembelian FOREIGN KEY (id_pembelian)
        REFERENCES pembelian (id_pembelian)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detail_pembelian_barang FOREIGN KEY (id_barang)
        REFERENCES barang (id_barang)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;