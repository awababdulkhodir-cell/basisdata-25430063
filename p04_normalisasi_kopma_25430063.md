# Dokumen Normalisasi dan Skema Logis — Studi Kasus Kopma

- **Nama:** Awab Abdul Khodir
- **NIM:** 25430063
- **Organisasi:** Koperasi Mahasiswa Sejahtera (Kopma)
- **Rujukan Berkas:** `p02_kebutuhan_data_kopma_25430063.md`, `p03_erd_kopma_25430063.drawio`

---

## 1. Sumber Data Mentah & Bentuk Tidak Ternormalisasi (UNF)

Berdasarkan dokumen sumber nota penjualan **`PJ-2609-0142`** dan catatan penerimaan barang dari pemasok, bentuk tidak ternormalisasi (*Unnormalized Form* / UNF) memiliki grup berulang (*repeating group*) untuk daftar item barang dalam satu transaksi:

**Skema UNF:**
`nota_penjualan_unf(no_nota_penjualan, waktu_penjualan, no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, kode_petugas, nama_petugas, peran_petugas, metode_bayar_penjualan, bayar_penjualan, {kode_barang, nama_barang, kategori_barang, satuan_barang, harga_jual_barang, harga_satuan_detail_penjualan, qty_detail_penjualan})`

**Contoh Anomali pada UNF:**
1. **Anomali Penyisipan (*Insert Anomaly*):** Data barang baru atau anggota baru tidak dapat dicatat sebelum terjadi transaksi penjualan.
2. **Anomali Pembaruan (*Update Anomaly*):** Jika nomor HP anggota atau nama petugas berubah, perubahan harus dilakukan pada seluruh baris nota lama tempat nama tersebut muncul.
3. **Anomali Penghapusan (*Delete Anomaly*):** Menghapus satu-satunya transaksi penjualan seorang anggota akan menghilangkan seluruh informasi profil anggota tersebut.

---

## 2. Tahap Normalisasi (1NF $\rightarrow$ 2NF $\rightarrow$ 3NF)

### A. Bentuk Normal Pertama (1NF)
Grup berulang dihilangkan dengan memecah setiap item barang menjadi baris terpisah sehingga seluruh atribut bernilai atomik (tunggal), serta menetapkan kunci primer komposit `(no_nota_penjualan, kode_barang)`:

- `penjualan_1nf(`**`no_nota_penjualan`**, **`kode_barang`**, `waktu_penjualan, no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, kode_petugas, nama_petugas, peran_petugas, metode_bayar_penjualan, bayar_penjualan, nama_barang, kategori_barang, satuan_barang, harga_jual_barang, harga_satuan_detail_penjualan, qty_detail_penjualan)`

### B. Bentuk Normal Kedua (2NF)
Menghilangkan **ketergantungan fungsional parsial** (*partial dependency*), yaitu atribut non-kunci yang hanya bergantung pada sebagian kunci primer komposit:
- Atribut yang hanya bergantung pada `no_nota_penjualan` dipisahkan ke relasi **`penjualan`**.
- Atribut yang hanya bergantung pada `kode_barang` dipisahkan ke relasi **`barang`**.
- Atribut yang bergantung penuh pada kedua kunci (`no_nota_penjualan`, `kode_barang`) tetap berada di relasi **`detail_penjualan`**.

**Hasil 2NF (dengan penerapan kunci pengganti / *surrogate key* `id_<tabel>`):**
- `penjualan(`**`id_penjualan`**, `no_nota_penjualan, waktu_penjualan, no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, kode_petugas, nama_petugas, peran_petugas, metode_bayar_penjualan, bayar_penjualan)`
- `barang(`**`id_barang`**, `kode_barang, nama_barang, kategori_barang, satuan_barang, harga_beli_barang, harga_jual_barang, stok_barang, stok_min_barang)`
- `detail_penjualan(`**`id_penjualan (FK)`**, **`id_barang (FK)`**, `qty_detail_penjualan, harga_satuan_detail_penjualan)`

### C. Bentuk Normal Ketiga (3NF)
Menghilangkan **ketergantungan transitif** (*transitive dependency*), yaitu atribut non-kunci yang bergantung pada atribut non-kunci lainnya:
1. Pada relasi `penjualan`, atribut `nim_anggota`, `nama_anggota`, `prodi_anggota`, dan `no_hp_anggota` bergantung pada `no_anggota` (bukan langsung pada `id_penjualan`), sehingga dipisahkan ke relasi **`anggota`**.
2. Pada relasi `penjualan`, atribut `nama_petugas` dan `peran_petugas` bergantung pada `kode_petugas`, sehingga dipisahkan ke relasi **`petugas`**.
3. Menerapkan pola 1NF–3NF yang sama pada siklus pengadaan barang menghasilkan relasi **`pemasok`**, **`pembelian`**, dan **`detail_pembelian`**.

---

## 3. Skema Relasional Akhir (8 Entitas Kanonik — 3NF)

1. **`petugas`** (`id_petugas` [PK], `kode_petugas` [UQ], `nama_petugas`, `peran_petugas`, `status_petugas`)
2. **`anggota`** (`id_anggota` [PK], `no_anggota` [UQ], `nim_anggota` [UQ], `nama_anggota`, `prodi_anggota`, `no_hp_anggota`, `tanggal_daftar_anggota`, `status_anggota`)
3. **`pemasok`** (`id_pemasok` [PK], `kode_pemasok` [UQ], `nama_pemasok`, `alamat_pemasok`, `no_hp_pemasok`)
4. **`barang`** (`id_barang` [PK], `kode_barang` [UQ], `nama_barang`, `kategori_barang`, `satuan_barang`, `harga_beli_barang`, `harga_jual_barang`, `stok_barang`, `stok_min_barang`)
5. **`penjualan`** (`id_penjualan` [PK], `no_nota_penjualan` [UQ], `waktu_penjualan`, `id_anggota` [FK $\rightarrow$ `anggota`], `id_petugas` [FK $\rightarrow$ `petugas`], `metode_bayar_penjualan`, `bayar_penjualan`)
6. **`detail_penjualan`** (`id_penjualan` [PK, FK $\rightarrow$ `penjualan`], `id_barang` [PK, FK $\rightarrow$ `barang`], `qty_detail_penjualan`, `harga_satuan_detail_penjualan`)
7. **`pembelian`** (`id_pembelian` [PK], `no_faktur_pembelian` [UQ], `tanggal_pembelian`, `id_pemasok` [FK $\rightarrow$ `pemasok`], `id_petugas` [FK $\rightarrow$ `petugas`], `status_pembelian`)
8. **`detail_pembelian`** (`id_pembelian` [PK, FK $\rightarrow$ `pembelian`], `id_barang` [PK, FK $\rightarrow$ `barang`], `qty_detail_pembelian`, `harga_beli_detail_pembelian`)

---

## 4. Kamus Data Logis & Konstrain Integritas Kopma

| Tabel | Kolom | Tipe Data SQL | Kunci & Konstrain | Keterangan |
| :--- | :--- | :--- | :--- | :--- |
| `petugas` | `id_petugas` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal petugas |
| `petugas` | `kode_petugas` | `VARCHAR(15)` | `NOT NULL, UNIQUE` | Kode unik petugas (mis. `PTG-01`) |
| `petugas` | `nama_petugas` | `VARCHAR(100)` | `NOT NULL` | Nama lengkap petugas |
| `petugas` | `peran_petugas` | `ENUM('ketua','kasir','gudang')` | `NOT NULL` | Hak akses operasional |
| `petugas` | `status_petugas` | `ENUM('aktif','nonaktif')` | `NOT NULL, DEFAULT 'aktif'` | Status keaktifan |
| `anggota` | `id_anggota` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal anggota |
| `anggota` | `no_anggota` | `VARCHAR(20)` | `NOT NULL, UNIQUE` | Nomor keanggotaan Kopma |
| `anggota` | `nim_anggota` | `VARCHAR(15)` | `NOT NULL, UNIQUE` | NIM mahasiswa aktif |
| `anggota` | `nama_anggota` | `VARCHAR(100)` | `NOT NULL` | Nama lengkap anggota |
| `anggota` | `prodi_anggota` | `VARCHAR(60)` | `NOT NULL` | Program studi |
| `anggota` | `no_hp_anggota` | `VARCHAR(15)` | `NOT NULL` | Kontak aktif (data pribadi) |
| `anggota` | `tanggal_daftar_anggota` | `DATE` | `NOT NULL` | Tanggal registrasi anggota |
| `anggota` | `status_anggota` | `ENUM('aktif','nonaktif')` | `NOT NULL, DEFAULT 'aktif'` | Status keanggotaan |
| `pemasok` | `id_pemasok` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pemasok |
| `pemasok` | `kode_pemasok` | `VARCHAR(15)` | `NOT NULL, UNIQUE` | Kode unik pemasok |
| `pemasok` | `nama_pemasok` | `VARCHAR(100)` | `NOT NULL` | Nama perusahaan/toko pemasok |
| `pemasok` | `alamat_pemasok` | `TEXT` | `NOT NULL` | Alamat lengkap pemasok |
| `pemasok` | `no_hp_pemasok` | `VARCHAR(15)` | `NOT NULL` | Nomor telepon pemasok |
| `barang` | `id_barang` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal barang |
| `barang` | `kode_barang` | `VARCHAR(20)` | `NOT NULL, UNIQUE` | Kode/barcode barang |
| `barang` | `nama_barang` | `VARCHAR(120)` | `NOT NULL` | Nama produk |
| `barang` | `kategori_barang` | `VARCHAR(50)` | `NOT NULL` | Kategori barang |
| `barang` | `satuan_barang` | `VARCHAR(20)` | `NOT NULL` | Satuan (pcs, rim, botol, dll.) |
| `barang` | `harga_beli_barang` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Harga beli terbaru |
| `barang` | `harga_jual_barang` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Harga jual katalog saat ini |
| `barang` | `stok_barang` | `INT` | `NOT NULL, DEFAULT 0, CHECK (>= 0)` | Jumlah stok tersedia |
| `barang` | `stok_min_barang` | `INT` | `NOT NULL, DEFAULT 5, CHECK (>= 0)` | Batas peringatan stok menipis |
| `penjualan` | `id_penjualan` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal penjualan |
| `penjualan` | `no_nota_penjualan` | `VARCHAR(25)` | `NOT NULL, UNIQUE` | Nomor nota (mis. `PJ-2609-0142`) |
| `penjualan` | `waktu_penjualan` | `DATETIME` | `NOT NULL` | Waktu transaksi dicatat |
| `penjualan` | `id_anggota` | `INT UNSIGNED` | `FK (anggota), NULL` | `NULL` jika pembeli non-anggota |
| `penjualan` | `id_petugas` | `INT UNSIGNED` | `FK (petugas), NOT NULL` | Kasir yang melayani transaksi |
| `penjualan` | `metode_bayar_penjualan` | `ENUM('tunai','qris','transfer')` | `NOT NULL` | Metode pembayaran |
| `penjualan` | `bayar_penjualan` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Nominal uang yang dibayarkan |
| `detail_penjualan` | `id_penjualan` | `INT UNSIGNED` | `PK, FK (penjualan)` | Merujuk ke nota penjualan |
| `detail_penjualan` | `id_barang` | `INT UNSIGNED` | `PK, FK (barang)` | Merujuk ke barang yang dibeli |
| `detail_penjualan` | `qty_detail_penjualan` | `INT` | `NOT NULL, CHECK (> 0)` | Kuantitas barang per baris |
| `detail_penjualan` | `harga_satuan_detail_penjualan` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Harga jual historis saat transaksi |
| `pembelian` | `id_pembelian` | `INT UNSIGNED` | `PK, AUTO_INCREMENT` | ID internal pembelian |
| `pembelian` | `no_faktur_pembelian` | `VARCHAR(30)` | `NOT NULL, UNIQUE` | Nomor faktur dari pemasok |
| `pembelian` | `tanggal_pembelian` | `DATE` | `NOT NULL` | Tanggal penerimaan barang |
| `pembelian` | `id_pemasok` | `INT UNSIGNED` | `FK (pemasok), NOT NULL` | Pemasok pengirim barang |
| `pembelian` | `id_petugas` | `INT UNSIGNED` | `FK (petugas), NOT NULL` | Petugas gudang penerima |
| `pembelian` | `status_pembelian` | `ENUM('draf','diterima','batal')` | `NOT NULL, DEFAULT 'diterima'` | Status faktur pembelian |
| `detail_pembelian` | `id_pembelian` | `INT UNSIGNED` | `PK, FK (pembelian)` | Merujuk ke faktur pembelian |
| `detail_pembelian` | `id_barang` | `INT UNSIGNED` | `PK, FK (barang)` | Merujuk ke barang yang dipasok |
| `detail_pembelian` | `qty_detail_pembelian` | `INT` | `NOT NULL, CHECK (> 0)` | Kuantitas barang diterima |
| `detail_pembelian` | `harga_beli_detail_pembelian` | `DECIMAL(12,2)` | `NOT NULL, CHECK (>= 0)` | Harga beli historis pada faktur |