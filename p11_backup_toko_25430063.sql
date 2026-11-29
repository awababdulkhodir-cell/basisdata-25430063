-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: toko_063
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `admin` (
  `id_admin` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `kode_admin` varchar(15) NOT NULL,
  `nama_admin` varchar(100) NOT NULL,
  `peran_admin` enum('superadmin','keuangan','logistik') NOT NULL,
  `status_admin` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (`id_admin`),
  UNIQUE KEY `uq_admin_kode` (`kode_admin`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (1,'ADM-01','Awab Abdul Khodir','superadmin','aktif'),(2,'ADM-02','Nisa Fadilah','keuangan','aktif'),(3,'ADM-03','Galih Permana','logistik','aktif');
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `detail_pesanan`
--

DROP TABLE IF EXISTS `detail_pesanan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `detail_pesanan` (
  `id_pesanan` int(10) unsigned NOT NULL,
  `id_produk` int(10) unsigned NOT NULL,
  `qty_detail_pesanan` int(11) NOT NULL,
  `harga_satuan_detail_pesanan` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id_pesanan`,`id_produk`),
  KEY `fk_detail_pesanan_produk` (`id_produk`),
  CONSTRAINT `fk_detail_pesanan_pesanan` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_detail_pesanan_produk` FOREIGN KEY (`id_produk`) REFERENCES `produk` (`id_produk`) ON UPDATE CASCADE,
  CONSTRAINT `chk_detail_pesanan_qty` CHECK (`qty_detail_pesanan` > 0),
  CONSTRAINT `chk_detail_pesanan_harga` CHECK (`harga_satuan_detail_pesanan` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `detail_pesanan`
--

LOCK TABLES `detail_pesanan` WRITE;
/*!40000 ALTER TABLE `detail_pesanan` DISABLE KEYS */;
INSERT INTO `detail_pesanan` VALUES (1,1,1,125000.00),(1,4,1,95000.00),(2,2,1,350000.00),(3,1,1,125000.00),(3,3,2,45000.00),(3,4,1,95000.00),(4,5,1,185000.00),(5,3,1,45000.00);
/*!40000 ALTER TABLE `detail_pesanan` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER trg_validasi_dan_potong_stok
BEFORE INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    DECLARE v_jumlah_item INT;
    DECLARE v_stok_tersedia INT;

    
    SELECT COUNT(*) INTO v_jumlah_item
    FROM detail_pesanan
    WHERE id_pesanan = NEW.id_pesanan;

    IF v_jumlah_item >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AB-02: Satu pesanan maksimal memuat 3 jenis produk (P + 2)';
    END IF;

    
    SELECT stok_produk INTO v_stok_tersedia
    FROM produk
    WHERE id_produk = NEW.id_produk AND status_produk = 'aktif';

    IF v_stok_tersedia IS NULL OR v_stok_tersedia < NEW.qty_detail_pesanan THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'AB-03: Stok produk tidak mencukupi atau produk diarsipkan';
    END IF;

    
    UPDATE produk
    SET stok_produk = stok_produk - NEW.qty_detail_pesanan
    WHERE id_produk = NEW.id_produk;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `pelanggan`
--

DROP TABLE IF EXISTS `pelanggan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pelanggan` (
  `id_pelanggan` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `kode_pelanggan` varchar(15) NOT NULL,
  `nama_pelanggan` varchar(100) NOT NULL,
  `email_pelanggan` varchar(100) NOT NULL,
  `no_hp_pelanggan` varchar(15) NOT NULL,
  `alamat_pelanggan` text NOT NULL,
  `tanggal_daftar_pelanggan` date NOT NULL,
  `status_pelanggan` enum('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (`id_pelanggan`),
  UNIQUE KEY `uq_pelanggan_kode` (`kode_pelanggan`),
  UNIQUE KEY `uq_pelanggan_email` (`email_pelanggan`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pelanggan`
--

LOCK TABLES `pelanggan` WRITE;
/*!40000 ALTER TABLE `pelanggan` DISABLE KEYS */;
INSERT INTO `pelanggan` VALUES (1,'PLG-0001','Awab Abdul Khodir','awab.063@niagaaak.id','081234560063','Jl. Ki Hajar Dewantara No. 15B, Metro Timur, Kota Metro','2026-09-01','aktif'),(2,'PLG-0002','Alya Rahmadani','alya.rahm@email.id','081369001122','Jl. Soekarno-Hatta No. 88, Labuhan Ratu, Bandar Lampung','2026-09-04','aktif'),(3,'PLG-0003','Rizky Maulana','rizky.maulana@email.id','082177889900','Jl. Ahmad Yani No. 24, Yosodadi, Kota Metro','2026-09-07','aktif'),(4,'PLG-0004','Dina Kartika','dina.kartika@email.id','085266554433','Jl. Raya Pekalongan No. 10, Lampung Timur','2026-09-10','aktif'),(5,'PLG-0005','Hendra Wijaya','hendra.w@email.id','089611223344','Jl. Teuku Umar No. 5, Kedaton, Bandar Lampung','2026-09-12','nonaktif');
/*!40000 ALTER TABLE `pelanggan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pembayaran`
--

DROP TABLE IF EXISTS `pembayaran`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pembayaran` (
  `id_pembayaran` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `kode_pembayaran` varchar(25) NOT NULL,
  `id_pesanan` int(10) unsigned NOT NULL,
  `waktu_pembayaran` datetime NOT NULL DEFAULT current_timestamp(),
  `metode_pembayaran` enum('transfer_bank','qris','ewallet') NOT NULL,
  `jumlah_pembayaran` decimal(12,2) NOT NULL,
  `status_pembayaran` enum('menunggu','terverifikasi','ditolak') NOT NULL DEFAULT 'menunggu',
  `id_admin` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id_pembayaran`),
  UNIQUE KEY `uq_pembayaran_kode` (`kode_pembayaran`),
  UNIQUE KEY `uq_pembayaran_pesanan` (`id_pesanan`),
  KEY `fk_pembayaran_admin` (`id_admin`),
  KEY `idx_pembayaran_status` (`status_pembayaran`),
  CONSTRAINT `fk_pembayaran_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pembayaran_pesanan` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON UPDATE CASCADE,
  CONSTRAINT `chk_pembayaran_jumlah` CHECK (`jumlah_pembayaran` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pembayaran`
--

LOCK TABLES `pembayaran` WRITE;
/*!40000 ALTER TABLE `pembayaran` DISABLE KEYS */;
INSERT INTO `pembayaran` VALUES (1,'PAY-2611-0001',1,'2026-11-20 08:45:00','qris',227800.00,'terverifikasi',2),(2,'PAY-2611-0002',2,'2026-11-22 11:30:00','transfer_bank',361500.00,'terverifikasi',2),(3,'PAY-2611-0003',3,'2026-11-25 14:55:00','ewallet',320000.00,'terverifikasi',2),(4,'PAY-2611-0004',4,'2026-11-27 16:35:00','qris',195150.00,'terverifikasi',2);
/*!40000 ALTER TABLE `pembayaran` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pengiriman`
--

DROP TABLE IF EXISTS `pengiriman`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pengiriman` (
  `id_pengiriman` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `no_resi_pengiriman` varchar(35) NOT NULL,
  `id_pesanan` int(10) unsigned NOT NULL,
  `kurir_pengiriman` enum('jne','jnt','sicepat') NOT NULL,
  `waktu_kirim_pengiriman` datetime NOT NULL DEFAULT current_timestamp(),
  `waktu_terima_pengiriman` datetime DEFAULT NULL,
  `status_pengiriman` enum('dikemas','dalam_perjalanan','terkirim') NOT NULL DEFAULT 'dikemas',
  `id_admin` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id_pengiriman`),
  UNIQUE KEY `uq_pengiriman_resi` (`no_resi_pengiriman`),
  UNIQUE KEY `uq_pengiriman_pesanan` (`id_pesanan`),
  KEY `fk_pengiriman_admin` (`id_admin`),
  CONSTRAINT `fk_pengiriman_admin` FOREIGN KEY (`id_admin`) REFERENCES `admin` (`id_admin`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_pengiriman_pesanan` FOREIGN KEY (`id_pesanan`) REFERENCES `pesanan` (`id_pesanan`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pengiriman`
--

LOCK TABLES `pengiriman` WRITE;
/*!40000 ALTER TABLE `pengiriman` DISABLE KEYS */;
INSERT INTO `pengiriman` VALUES (1,'JNE-063-2611001',1,'jne','2026-11-20 15:00:00','2026-11-21 13:20:00','terkirim',3),(2,'JNT-063-2611002',2,'jnt','2026-11-23 10:15:00',NULL,'dalam_perjalanan',3);
/*!40000 ALTER TABLE `pengiriman` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pesanan`
--

DROP TABLE IF EXISTS `pesanan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pesanan` (
  `id_pesanan` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `no_pesanan` varchar(25) NOT NULL,
  `waktu_pesanan` datetime NOT NULL DEFAULT current_timestamp(),
  `id_pelanggan` int(10) unsigned NOT NULL,
  `alamat_tujuan_pesanan` text NOT NULL,
  `ongkir_pesanan` decimal(12,2) NOT NULL DEFAULT 0.00,
  `diskon_pesanan` decimal(12,2) NOT NULL DEFAULT 0.00,
  `status_pesanan` enum('menunggu_bayar','diproses','dikirim','selesai','batal') NOT NULL DEFAULT 'menunggu_bayar',
  PRIMARY KEY (`id_pesanan`),
  UNIQUE KEY `uq_pesanan_no` (`no_pesanan`),
  KEY `fk_pesanan_pelanggan` (`id_pelanggan`),
  KEY `idx_pesanan_status_waktu` (`status_pesanan`,`waktu_pesanan`),
  CONSTRAINT `fk_pesanan_pelanggan` FOREIGN KEY (`id_pelanggan`) REFERENCES `pelanggan` (`id_pelanggan`) ON UPDATE CASCADE,
  CONSTRAINT `chk_pesanan_ongkir` CHECK (`ongkir_pesanan` >= 0),
  CONSTRAINT `chk_pesanan_diskon` CHECK (`diskon_pesanan` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pesanan`
--

LOCK TABLES `pesanan` WRITE;
/*!40000 ALTER TABLE `pesanan` DISABLE KEYS */;
INSERT INTO `pesanan` VALUES (1,'ORD-2611-0001','2026-11-20 08:30:00',1,'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro',10000.00,2200.00,'selesai'),(2,'ORD-2611-0002','2026-11-22 11:15:00',2,'Jl. Soekarno-Hatta No. 88, Labuhan Ratu, Bandar Lampung',15000.00,3500.00,'dikirim'),(3,'ORD-2611-0003','2026-11-25 14:40:00',3,'Jl. Ahmad Yani No. 24, Yosodadi, Kota Metro',10000.00,0.00,'diproses'),(4,'ORD-2611-0004','2026-11-27 16:20:00',4,'Jl. Raya Pekalongan No. 10, Lampung Timur',12000.00,1850.00,'diproses'),(5,'ORD-2611-0005','2026-11-28 09:05:00',1,'Jl. Ki Hajar Dewantara No. 15, Metro Timur, Kota Metro',10000.00,0.00,'batal');
/*!40000 ALTER TABLE `pesanan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `produk`
--

DROP TABLE IF EXISTS `produk`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `produk` (
  `id_produk` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `sku_produk` varchar(25) NOT NULL,
  `nama_produk` varchar(120) NOT NULL,
  `kategori_produk` varchar(50) NOT NULL,
  `harga_produk` decimal(12,2) NOT NULL,
  `stok_produk` int(11) NOT NULL DEFAULT 0,
  `stok_min_produk` int(11) NOT NULL DEFAULT 3,
  `status_produk` enum('aktif','arsip') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (`id_produk`),
  UNIQUE KEY `uq_produk_sku` (`sku_produk`),
  KEY `idx_produk_kategori_status` (`kategori_produk`,`status_produk`),
  CONSTRAINT `chk_produk_harga` CHECK (`harga_produk` >= 0),
  CONSTRAINT `chk_produk_stok` CHECK (`stok_produk` >= 0),
  CONSTRAINT `chk_produk_stok_min` CHECK (`stok_min_produk` >= 0)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `produk`
--

LOCK TABLES `produk` WRITE;
/*!40000 ALTER TABLE `produk` DISABLE KEYS */;
INSERT INTO `produk` VALUES (1,'SKU-ELK-001','Mouse Wireless Silent Ergonomic','Elektronik',130000.00,15,5,'aktif'),(2,'SKU-ELK-002','Keyboard Mechanical Compact 75%','Elektronik',350000.00,2,4,'aktif'),(3,'SKU-ELK-003','Kabel Data USB-C Fast Charging 33W','Aksesoris',45000.00,30,8,'aktif'),(4,'SKU-KMP-001','Stand Laptop Aluminium Lipat Minimalis','Aksesoris',95000.00,3,5,'aktif'),(5,'SKU-KMP-002','Tas Ransel Laptop 15.6 Inch Anti Air','Fashion',185000.00,12,4,'aktif'),(6,'SKU-OLD-001','Earphone Kabel Jack 3.5mm (Model Lama)','Aksesoris',35000.00,0,3,'arsip');
/*!40000 ALTER TABLE `produk` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary table structure for view `v_monitoring_pesanan`
--

DROP TABLE IF EXISTS `v_monitoring_pesanan`;
/*!50001 DROP VIEW IF EXISTS `v_monitoring_pesanan`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_monitoring_pesanan` AS SELECT
 1 AS `id_pesanan`,
  1 AS `no_pesanan`,
  1 AS `waktu_pesanan`,
  1 AS `kode_pelanggan`,
  1 AS `nama_pelanggan`,
  1 AS `ongkir_pesanan`,
  1 AS `diskon_pesanan`,
  1 AS `status_pesanan`,
  1 AS `kode_pembayaran`,
  1 AS `status_pembayaran`,
  1 AS `verifikator_keuangan`,
  1 AS `no_resi_pengiriman`,
  1 AS `status_pengiriman` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_produk_stok_kritis`
--

DROP TABLE IF EXISTS `v_produk_stok_kritis`;
/*!50001 DROP VIEW IF EXISTS `v_produk_stok_kritis`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_produk_stok_kritis` AS SELECT
 1 AS `id_produk`,
  1 AS `sku_produk`,
  1 AS `nama_produk`,
  1 AS `kategori_produk`,
  1 AS `harga_produk`,
  1 AS `stok_produk`,
  1 AS `stok_min_produk` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_produk_terlaris`
--

DROP TABLE IF EXISTS `v_produk_terlaris`;
/*!50001 DROP VIEW IF EXISTS `v_produk_terlaris`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_produk_terlaris` AS SELECT
 1 AS `sku_produk`,
  1 AS `nama_produk`,
  1 AS `kategori_produk`,
  1 AS `total_unit_terjual`,
  1 AS `total_omzet` */;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'toko_063'
--
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_hitung_diskon_p1` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_hitung_diskon_p1`(p_total_belanja DECIMAL(12,2)) RETURNS decimal(12,2)
    DETERMINISTIC
BEGIN
    IF p_total_belanja >= 200000.00 THEN
        RETURN ROUND(p_total_belanja * 0.01, 2);
    ELSE
        RETURN 0.00;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_verifikasi_pembayaran` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = cp850 */ ;
/*!50003 SET character_set_results = cp850 */ ;
/*!50003 SET collation_connection  = cp850_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_verifikasi_pembayaran`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `v_monitoring_pesanan`
--

/*!50001 DROP VIEW IF EXISTS `v_monitoring_pesanan`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_monitoring_pesanan` AS select `ps`.`id_pesanan` AS `id_pesanan`,`ps`.`no_pesanan` AS `no_pesanan`,`ps`.`waktu_pesanan` AS `waktu_pesanan`,`pl`.`kode_pelanggan` AS `kode_pelanggan`,`pl`.`nama_pelanggan` AS `nama_pelanggan`,`ps`.`ongkir_pesanan` AS `ongkir_pesanan`,`ps`.`diskon_pesanan` AS `diskon_pesanan`,`ps`.`status_pesanan` AS `status_pesanan`,coalesce(`pb`.`kode_pembayaran`,'BELUM BAYAR') AS `kode_pembayaran`,coalesce(`pb`.`status_pembayaran`,'-') AS `status_pembayaran`,coalesce(`adm`.`nama_admin`,'Belum Diverifikasi') AS `verifikator_keuangan`,coalesce(`pg`.`no_resi_pengiriman`,'BELUM DIKIRIM') AS `no_resi_pengiriman`,coalesce(`pg`.`status_pengiriman`,'-') AS `status_pengiriman` from ((((`pesanan` `ps` join `pelanggan` `pl` on(`ps`.`id_pelanggan` = `pl`.`id_pelanggan`)) left join `pembayaran` `pb` on(`ps`.`id_pesanan` = `pb`.`id_pesanan`)) left join `admin` `adm` on(`pb`.`id_admin` = `adm`.`id_admin`)) left join `pengiriman` `pg` on(`ps`.`id_pesanan` = `pg`.`id_pesanan`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_produk_stok_kritis`
--

/*!50001 DROP VIEW IF EXISTS `v_produk_stok_kritis`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_produk_stok_kritis` AS select `produk`.`id_produk` AS `id_produk`,`produk`.`sku_produk` AS `sku_produk`,`produk`.`nama_produk` AS `nama_produk`,`produk`.`kategori_produk` AS `kategori_produk`,`produk`.`harga_produk` AS `harga_produk`,`produk`.`stok_produk` AS `stok_produk`,`produk`.`stok_min_produk` AS `stok_min_produk` from `produk` where `produk`.`status_produk` = 'aktif' and `produk`.`stok_produk` <= `produk`.`stok_min_produk` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_produk_terlaris`
--

/*!50001 DROP VIEW IF EXISTS `v_produk_terlaris`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = cp850 */;
/*!50001 SET character_set_results     = cp850 */;
/*!50001 SET collation_connection      = cp850_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_produk_terlaris` AS select `pr`.`sku_produk` AS `sku_produk`,`pr`.`nama_produk` AS `nama_produk`,`pr`.`kategori_produk` AS `kategori_produk`,coalesce(sum(`dp`.`qty_detail_pesanan`),0) AS `total_unit_terjual`,coalesce(sum(`dp`.`qty_detail_pesanan` * `dp`.`harga_satuan_detail_pesanan`),0.00) AS `total_omzet` from ((`produk` `pr` left join `detail_pesanan` `dp` on(`pr`.`id_produk` = `dp`.`id_produk`)) left join `pesanan` `ps` on(`dp`.`id_pesanan` = `ps`.`id_pesanan` and `ps`.`status_pesanan` <> 'batal')) where `pr`.`status_produk` = 'aktif' group by `pr`.`id_produk`,`pr`.`sku_produk`,`pr`.`nama_produk`,`pr`.`kategori_produk` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 14:12:17
