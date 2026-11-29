<?php
/**
 * Praktikum Basis Data - Pertemuan 12 (Demo Integrasi End-to-End Proyek Akhir)
 * Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
 * Nama           : Awab Abdul Khodir
 * NIM            : 25430063
 */

require_once __DIR__ . '/p12_koneksi_25430063.php';

echo "====================================================================\n";
echo " SISTEM TERINTEGRASI TOKO DARING NIAGA AAK (DB: toko_063 | P = 1)\n";
echo " Mahasiswa : Awab Abdul Khodir | NIM : 25430063 | Kelas : C\n";
echo "====================================================================\n\n";

try {
    $pdo = buatKoneksiToko063();

    // 1. Konsumsi VIEW KI-01: Daftar Produk Stok Kritis (Modul 7 & 9)
    echo "[1] LAPORAN STOK KRITIS (VIEW: v_produk_stok_kritis)\n";
    $stmtStok = $pdo->query("SELECT sku_produk, nama_produk, stok_produk, stok_min_produk FROM v_produk_stok_kritis");
    foreach ($stmtStok as $row) {
        echo " - {$row['sku_produk']} | {$row['nama_produk']} (Stok: {$row['stok_produk']} / Min: {$row['stok_min_produk']})\n";
    }
    echo "\n";

    // 2. Pemanggilan Stored Function Diskon P = 1% via Prepared Statement (Modul 10)
    $nominalUji = 350000.00;
    $stmtFn = $pdo->prepare("SELECT fn_hitung_diskon_p1(:total) AS diskon");
    $stmtFn->execute(['total' => $nominalUji]);
    $hasilDiskon = $stmtFn->fetch()['diskon'];
    echo "[2] SIMULASI DISKON PARAMETER P=1 (FUNCTION: fn_hitung_diskon_p1)\n";
    echo " - Total Belanja : Rp " . number_format($nominalUji, 2, ',', '.') . "\n";
    echo " - Diskon (1%)   : Rp " . number_format((float)$hasilDiskon, 2, ',', '.') . "\n\n";

    // 3. Konsumsi VIEW Dashboard Pesanan, Pembayaran, & Pengiriman (Modul 8 & 9)
    echo "[3] DASHBOARD MONITORING PESANAN (VIEW: v_monitoring_pesanan)\n";
    $stmtMon = $pdo->query("SELECT no_pesanan, nama_pelanggan, status_pesanan, status_pembayaran, no_resi_pengiriman FROM v_monitoring_pesanan");
    foreach ($stmtMon as $row) {
        echo " - {$row['no_pesanan']} | {$row['nama_pelanggan']} | Pesanan: {$row['status_pesanan']} | Bayar: {$row['status_pembayaran']} | Resi: {$row['no_resi_pengiriman']}\n";
    }
    echo "\n";

    // 4. Pengujian Penangkapan Eksepsi Trigger AB-02 (Batas Maksimal 3 Item/Pesanan)
    echo "[4] UJI PENEGAKAN ATURAN BISNIS AB-02 VIA TRIGGER & PDO EXCEPTION\n";
    try {
        $stmtInsert = $pdo->prepare(
            "INSERT INTO detail_pesanan (id_pesanan, id_produk, qty_detail_pesanan, harga_satuan_detail_pesanan)
             VALUES (:id_pesanan, :id_produk, :qty, :harga)"
        );
        // Mencoba menyisipkan item ke-4 pada pesanan ID 3 (ORD-2611-0003)
        $stmtInsert->execute([
            'id_pesanan' => 3,
            'id_produk'  => 5,
            'qty'        => 1,
            'harga'      => 185000.00
        ]);
    } catch (PDOException $e) {
        echo " - [TERBLOKIR OTOMATIS] Database menolak transaksi: " . $e->getMessage() . "\n";
    }

} catch (PDOException $e) {
    echo "Koneksi atau eksekusi gagal: " . $e->getMessage() . "\n";
}