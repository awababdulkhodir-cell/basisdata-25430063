# Dokumen Skema Logis dan Kamus Data Fisik — Proyek Toko Daring Niaga AAK

- **Nama:** Awab Abdul Khodir
- **NIM:** 25430063
- **Parameter Personal ($P$):** $P = (63 \bmod 9) + 1 = 1$ (Batas item/pesanan $= 3$, Diskon/denda $= 1\%$, Volume harian $= 45$ pesanan)
- **Organisasi Proyek:** Toko Daring Niaga AAK
- **Rujukan Berkas:** `p02_kebutuhan_data_25430063.md`, `p03_erd_25430063.drawio`

---

## 1. Pembuktian Normalisasi (UNF $\rightarrow$ 3NF) Proyek Toko Daring

### A. Bentuk Tidak Ternormalisasi (UNF)
Jika seluruh data transaksi pesanan daring dicatat dalam satu formulir faktur datar, muncul grup berulang item produk beserta redundansi data pelanggan, pembayaran, dan pengiriman:

`faktur_pesanan_unf(no_pesanan, waktu_pesanan, kode_pelanggan, nama_pelanggan, email_pelanggan, no_hp_pelanggan, alamat_pelanggan, alamat_tujuan_pesanan, ongkir_pesanan, diskon_pesanan, status_pesanan, kode_pembayaran, waktu_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran, kode_admin_bayar, nama_admin_bayar, no_resi_pengiriman, kurir_pengiriman, waktu_kirim_pengiriman, waktu_terima_pengiriman, status_pengiriman, kode_admin_kirim, nama_admin_kirim, {sku_produk, nama_produk, kategori_produk, harga_produk, harga_satuan_detail_pesanan, qty_detail_pesanan})`

### B. Bentuk Normal Pertama (1NF)
Grup berulang item produk dipecah menjadi baris tunggal sehingga setiap atribut bersifat atomik dengan kunci primer komposit `(no_pesanan, sku_produk)`:

`pesanan_1nf(`**`no_pesanan`**, **`sku_produk`**, `waktu_pesanan, kode_pelanggan, nama_pelanggan, email_pelanggan, no_hp_pelanggan, alamat_pelanggan, alamat_tujuan_pesanan, ongkir_pesanan, diskon_pesanan, status_pesanan, kode_pembayaran, waktu_pembayaran, metode_pembayaran, jumlah_pembayaran, status_pembayaran, kode_admin_bayar, nama_admin_bayar, no_resi_pengiriman, kurir_pengiriman, waktu_kirim_pengiriman, waktu_terima_pengiriman, status_pengiriman, kode_admin_kirim, nama_admin_kirim, nama_produk, kategori_produk, harga_produk, harga_satuan_detail_pesanan, qty_detail_pesanan)`

### C. Bentuk Normal Kedua (2NF)
Menghilangkan ketergantungan fungsional parsial pada kunci komposit `(no_pesanan, sku_produk)`:
- Atribut katalog yang hanya bergantung pada `sku_produk` dipisahkan ke tabel **`produk`**.
- Atribut kepala transaksi yang hanya bergantung pada `no_pesanan` dipisahkan ke tabel **`pesanan`** (beserta rincian **`pembayaran`** dan **`pengiriman`**).
- Atribut yang bergantung penuh pada kombinasi pesanan dan produk (`qty_detail_pesanan`, `harga_satuan_detail_pesanan`) disimpan di tabel **`detail_pesanan`**.

### D. Bentuk Normal Ketiga (3NF)
Menghilangkan seluruh ketergantungan transitif antar-atribut non-kunci:
1. Atribut profil pelanggan (`nama_pelanggan`, `email_pelanggan`, `no_hp_pelanggan`, `alamat_pelanggan`) bergantung pada `kode_pelanggan`, sehingga dipisahkan ke tabel **`pelanggan`**. (Catatan: `alamat_tujuan_pesanan` tetap dipertahankan di `pesanan` sebagai arsip alamat pengiriman historis saat transaksi dibuat).
2. Atribut `nama_admin` dan `peran_admin` bergantung pada `kode_admin`, sehingga dipisahkan ke tabel **`admin`** yang dirujuk oleh `pembayaran` dan `pengiriman`.
3. Entitas **`pembayaran`** dan **`pengiriman`** dipisahkan dari `pesanan` (relasi `1` ke `0..1`) karena kedua kejadian tersebut bersifat opsional pada saat pesanan baru dibuat (`status_pesanan = 'menunggu_bayar'`) sehingga menghindari nilai `NULL` berlebih pada tabel `pesanan`.

---

## 2. Skema Relasional Akhir (7 Tabel — 3NF)

1. **`pelanggan`** (`id_pelanggan` [PK], `kode_pelanggan` [UQ], `nama_pelanggan`, `email_pelanggan` [UQ], `no_hp_pelanggan`, `alamat_pelanggan`, `tanggal_daftar_pelanggan`, `status_pelanggan`)
2. **`admin`** (`id_admin` [PK], `kode_admin` [UQ], `nama_admin`, `peran_admin`, `status_admin`)
3. **`produk`** (`id_produk` [PK], `sku_produk` [UQ], `nama_produk`, `kategori_produk`, `harga_produk`, `stok_produk`, `stok_min_produk`, `status_produk`)
4. **`pesanan`** (`id_pesanan` [PK], `no_pesanan` [UQ], `waktu_pesanan`, `id_pelanggan` [FK $\rightarrow$ `pelanggan`], `alamat_tujuan_pesanan`, `ongkir_pesanan`, `diskon_pesanan`, `status_pesanan`)
5. **`detail_pesanan`** (`id_pesanan` [PK, FK $\rightarrow$ `pesanan`], `id_produk` [PK, FK $\rightarrow$ `produk`], `qty_detail_pesanan`, `harga_satuan_detail_pesanan`)
6. **`pembayaran`** (`id_pembayaran` [PK], `kode_pembayaran` [UQ], `id_pesanan` [FK, UQ $\rightarrow$ `pesanan`], `waktu_pembayaran`, `metode_pembayaran`, `jumlah_pembayaran`, `status_pembayaran`, `id_admin` [FK $\rightarrow$ `admin`])
7. **`pengiriman`** (`id_pengiriman` [PK], `no_resi_pengiriman` [UQ], `id_pesanan` [FK, UQ $\rightarrow$ `pesanan`], `kurir_pengiriman`, `waktu_kirim_pengiriman`, `waktu_terima_pengiriman`, `status_pengiriman`, `id_admin` [FK $\rightarrow$ `admin`])

---

## 3. Kamus Data Fisik & Konstrain Integritas Proyek

| Tabel | Kolom | Tipe Data SQL | Kunci & Konstrain | Keterangan & Aturan Bisnis |
| :--- | :--- | :--- | :--- | :--- |
| `pelanggan` | `id_pelanggan` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pelanggan |
| `pelanggan` | `kode_pelanggan` | `VARCHAR(15)` | `NOT NULL, UNIQUE` | Kode unik pelanggan (mis. `PLG-0001`) |
| `pelanggan` | `nama_pelanggan` | `VARCHAR(100)` | `NOT NULL` | Nama lengkap penerima/pelanggan |
| `pelanggan` | `email_pelanggan` | `VARCHAR(100)` | `NOT NULL, UNIQUE` | Email unik untuk akun & notifikasi |
| `pelanggan` | `no_hp_pelanggan` | `VARCHAR(15)` | `NOT NULL` | Nomor kontak aktif (data pribadi) |
| `pelanggan` | `alamat_pelanggan` | `TEXT` | `NOT NULL` | Alamat utama profil pelanggan |
| `pelanggan` | `tanggal_daftar_pelanggan` | `DATE` | `NOT NULL` | Tanggal registrasi akun |
| `pelanggan` | `status_pelanggan` | `ENUM('aktif','nonaktif')` | `NOT NULL, DEFAULT 'aktif'` | Hanya status `aktif` dapat memesan (`AB-01`) |
| `admin` | `id_admin` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal staf/admin |
| `admin` | `kode_admin` | `VARCHAR(15)` | `NOT NULL, UNIQUE` | Kode unik admin (mis. `ADM-01`) |
| `admin` | `nama_admin` | `VARCHAR(100)` | `NOT NULL` | Nama lengkap admin |
| `admin` | `peran_admin` | `ENUM('superadmin','keuangan','logistik')` | `NOT NULL` | Pemisahan hak verifikasi bayar & kirim |
| `admin` | `status_admin` | `ENUM('aktif','nonaktif')` | `NOT NULL, DEFAULT 'aktif'` | Status keaktifan staf |
| `produk` | `id_produk` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal produk |
| `produk` | `sku_produk` | `VARCHAR(25)` | `NOT NULL, UNIQUE` | *Stock Keeping Unit* unik katalog |
| `produk` | `nama_produk` | `VARCHAR(120)` | `NOT NULL` | Nama produk dagang |
| `produk` | `kategori_produk` | `VARCHAR(50)` | `NOT NULL` | Kategori etalase toko daring |
| `produk` | `harga_produk` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Harga jual katalog terkini |
| `produk` | `stok_produk` | `INT` | `NOT NULL, DEFAULT 0, CHECK (>= 0)` | Stok tersedia (`AB-03`: tidak boleh negatif) |
| `produk` | `stok_min_produk` | `INT` | `NOT NULL, DEFAULT 3, CHECK (>= 0)` | Ambang peringatan restok (`KI-01`) |
| `produk` | `status_produk` | `ENUM('aktif','arsip')` | `NOT NULL, DEFAULT 'aktif'` | Produk berstatus `arsip` tidak tampil di etalase |
| `pesanan` | `id_pesanan` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pesanan |
| `pesanan` | `no_pesanan` | `VARCHAR(25)` | `NOT NULL, UNIQUE` | Nomor invoice (mis. `ORD-2611-0001`) |
| `pesanan` | `waktu_pesanan` | `DATETIME` | `NOT NULL` | Waktu pesanan dibuat |
| `pesanan` | `id_pelanggan` | `INT UNSIGNED` | `FK (pelanggan), NOT NULL` | Pelanggan pembuat pesanan (`AB-01`) |
| `pesanan` | `alamat_tujuan_pesanan` | `TEXT` | `NOT NULL` | Salinan alamat kirim historis |
| `pesanan` | `ongkir_pesanan` | `DECIMAL(12,2)` | `NOT NULL, DEFAULT 0, CHECK (>= 0)` | Biaya pengiriman per pesanan |
| `pesanan` | `diskon_pesanan` | `DECIMAL(12,2)` | `NOT NULL, DEFAULT 0, CHECK (>= 0)` | Potongan diskon promo (parameter $P = 1\%$) |
| `pesanan` | `status_pesanan` | `ENUM('menunggu_bayar','diproses','dikirim','selesai','batal')` | `NOT NULL, DEFAULT 'menunggu_bayar'` | Siklus status pesanan |
| `detail_pesanan` | `id_pesanan` | `INT UNSIGNED` | `PK, FK (pesanan)` | Merujuk ke pesanan (maksimal $3$ baris/pesanan, $P+2=3$) |
| `detail_pesanan` | `id_produk` | `INT UNSIGNED` | `PK, FK (produk)` | Merujuk ke produk yang dipesan |
| `detail_pesanan` | `qty_detail_pesanan` | `INT` | `NOT NULL, CHECK (> 0)` | Jumlah unit produk yang dibeli |
| `detail_pesanan` | `harga_satuan_detail_pesanan` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Salinan harga satuan saat transaksi (`AB-04`) |
| `pembayaran` | `id_pembayaran` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pembayaran |
| `pembayaran` | `kode_pembayaran` | `VARCHAR(25)` | `NOT NULL, UNIQUE` | Kode referensi pembayaran |
| `pembayaran` | `id_pesanan` | `INT UNSIGNED` | `FK (pesanan), NOT NULL, UNIQUE` | Relasi `1` ke `0..1` dengan `pesanan` (`AB-05`) |
| `pembayaran` | `waktu_pembayaran` | `DATETIME` | `NOT NULL` | Waktu konfirmasi bayar oleh pelanggan |
| `pembayaran` | `metode_pembayaran` | `ENUM('transfer_bank','qris','ewallet')` | `NOT NULL` | Kanal pembayaran yang dipilih |
| `pembayaran` | `jumlah_pembayaran` | `DECIMAL(12,2)` | `NOT NULL, CHECK (> 0)` | Nominal uang yang ditransfer |
| `pembayaran` | `status_pembayaran` | `ENUM('menunggu','terverifikasi','ditolak')` | `NOT NULL, DEFAULT 'menunggu'` | Status verifikasi keuangan |
| `pembayaran` | `id_admin` | `INT UNSIGNED` | `FK (admin), NULL` | `NULL` sebelum diverifikasi admin (`0..1`) |
| `pengiriman` | `id_pengiriman` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pengiriman |
| `pengiriman` | `no_resi_pengiriman` | `VARCHAR(35)` | `NOT NULL, UNIQUE` | Nomor resi pelacakan ekspedisi |
| `pengiriman` | `id_pesanan` | `INT UNSIGNED` | `FK (pesanan), NOT NULL, UNIQUE` | Relasi `1` ke `0..1` dengan `pesanan` (`AB-06`) |
| `pengiriman` | `kurir_pengiriman` | `ENUM('jne','jnt','sicepat')` | `NOT NULL` | Ekspedisi pengiriman paket |
| `pengiriman` | `waktu_kirim_pengiriman` | `DATETIME` | `NOT NULL` | Waktu paket diserahkan ke kurir |
| `pengiriman` | `waktu_terima_pengiriman` | `DATETIME` | `NULL` | Diisi saat paket diterima pelanggan |
| `pengiriman` | `status_pengiriman` | `ENUM('dikemas','dalam_perjalanan','terkirim')` | `NOT NULL, DEFAULT 'dikemas'` | Status pelacakan logistik |
| `pengiriman` | `id_admin` | `INT UNSIGNED` | `FK (admin), NULL` | Admin logistik yang memproses pengiriman |

---

## 4. Aturan Integritas Referensial (`FOREIGN KEY`)

1. **`pesanan.id_pelanggan` $\rightarrow$ `pelanggan.id_pelanggan`:** `ON UPDATE CASCADE ON DELETE RESTRICT` (mencegah penghapusan pelanggan yang sudah memiliki riwayat pesanan).
2. **`detail_pesanan.id_pesanan` $\rightarrow$ `pesanan.id_pesanan`:** `ON UPDATE CASCADE ON DELETE CASCADE` (jika draf pesanan dihapus sebelum diproses, rincian baris ikut terhapus).
3. **`detail_pesanan.id_produk` $\rightarrow$ `produk.id_produk`:** `ON UPDATE CASCADE ON DELETE RESTRICT` (produk yang pernah terjual tidak boleh dihapus permanen agar histori nota tetap utuh; gunakan perubahan `status_produk = 'arsip'`).
4. **`pembayaran.id_pesanan` $\rightarrow$ `pesanan.id_pesanan`:** `ON UPDATE CASCADE ON DELETE RESTRICT` (dengan konstrain `UNIQUE` pada `id_pesanan` untuk menegakkan kardinalitas `0..1`).
5. **`pembayaran.id_admin` $\rightarrow$ `admin.id_admin`:** `ON UPDATE CASCADE ON DELETE SET NULL` (jika akun admin dinonaktifkan/dihapus, riwayat verifikasi tetap tercatat).
6. **`pengiriman.id_pesanan` $\rightarrow$ `pesanan.id_pesanan`:** `ON UPDATE CASCADE ON DELETE RESTRICT` (dengan konstrain `UNIQUE` pada `id_pesanan` untuk menegakkan kardinalitas `0..1`).
7. **`pengiriman.id_admin` $\rightarrow$ `admin.id_admin`:** `ON UPDATE CASCADE ON DELETE SET NULL`.