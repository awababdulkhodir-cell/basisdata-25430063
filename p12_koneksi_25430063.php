<?php
/**
 * Praktikum Basis Data - Pertemuan 12 (Integrasi Aplikasi PHP PDO)
 * Proyek Mandiri : Toko Daring Niaga AAK (Parameter P = 1)
 * Nama           : Awab Abdul Khodir
 * NIM            : 25430063
 */

function buatKoneksiToko063(string $user = 'root', string $pass = '23'): PDO
{
    $host = '127.0.0.1';
    $db   = 'toko_063';
    $charset = 'utf8mb4';

    $dsn = "mysql:host=$host;dbname=$db;charset=$charset";
    $opsi = [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ];

    return new PDO($dsn, $user, $pass, $opsi);
}