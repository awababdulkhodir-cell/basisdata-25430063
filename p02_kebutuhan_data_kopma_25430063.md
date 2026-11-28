# Dokumen Kebutuhan Pengelolaan Data — Studi Kasus Kopma

* **Nama Mahasiswa** : Awab Abdul Khodir
* **NPM / Kelas** : `25430063` / Kelas C
* **Objek Sistem** : Koperasi Mahasiswa Sejahtera (Kopma)

---

## 1. Latar Belakang & Aktivitas Operasional
Koperasi Mahasiswa Sejahtera (Kopma) melayani penjualan alat tulis, makanan, dan minuman bagi mahasiswa serta civitas akademika. Pencatatan manual pada buku kas dan nota kertas menimbulkan kendala berupa perbedaan catatan stok fisik, keterlambatan rekap laporan bulanan Ketua, serta hilangnya jejak harga lama saat terjadi perubahan harga jual barang. Basis data terintegrasi dibutuhkan untuk mencatat keanggotaan, stok barang, pengadaan dari pemasok, dan transaksi penjualan harian secara akurat.

---

## 2. Aktor & Proses Bisnis (`PB-xx`)

| Kode | Nama Proses Bisnis | Aktor Utama | Ringkasan Aktivitas |
| :--- | :--- | :--- | :--- |
| **PB-01** | Pendaftaran Anggota Baru | Kasir, Anggota | Mencatat data identitas mahasiswa sebagai anggota aktif koperasi. |
| **PB-02** | Pengelolaan Master Barang | Petugas Gudang | Menambah item barang baru serta memperbarui harga beli, harga jual, dan stok minimum. |
| **PB-03** | Pengadaan Barang dari Pemasok | Petugas Gudang, Pemasok | Mencatat faktur pembelian barang masuk dan menambah kuantitas stok gudang. |
| **PB-04** | Transaksi Penjualan Harian | Kasir, Anggota | Mencatat nota penjualan, menerapkan diskon $5\%$ bagi anggota aktif, dan mengurangi stok barang. |
| **PB-05** | Pelaporan Keuangan & Stok | Ketua Kopma, Kasir | Menyusun rekapitulasi omzet penjualan, barang terlaris, dan daftar stok di bawah batas minimum. |
| **PB-06** | Pengelolaan Data Pemasok | Petugas Gudang | Mendaftarkan data pemasok baru dan memperbarui kontak pemasok. |
| **PB-07** | Pembaruan Status Keanggotaan | Ketua Kopma | Mengubah status anggota (`aktif` / `nonaktif`) saat evaluasi keanggotaan atau kelulusan. |

---

## 3. Pembedahan Dokumen Sumber (Nota Penjualan `PJ-2609-0142`)

| Elemen pada Nota | Status Penyimpanan | Keterangan / Alasan |
| :--- | :---: | :--- |
| `no_nota`, `tanggal_jual` | **Disimpan** | Identitas unik transaksi dan waktu kejadian pada entitas `penjualan`. |
| `id_petugas`, `id_anggota` | **Disimpan** | Referensi kasir yang melayani dan anggota pembeli (opsional jika pembeli umum). |
| `kode_barang`, `jumlah_jual`, `harga_jual_satuan` | **Disimpan** | Rincian item yang dibeli beserta harga satuan historis saat transaksi pada `detail_penjualan`. |
| `subtotal`, `diskon_5_persen`, `total_bayar`, `kembalian` | **Tidak Disimpan** | Nilai turunan yang dihitung otomatis dari kuantitas, harga satuan, dan status anggota. |

---

## 4. Entitas Kandidat
1. **`anggota`**: Menyimpan profil mahasiswa yang terdaftar sebagai anggota koperasi.
2. **`petugas`**: Menyimpan data pengelola koperasi (Ketua, Kasir, Petugas Gudang).
3. **`pemasok`**: Menyimpan identitas penyedia/supplier barang dagangan.
4. **`barang`**: Menyimpan katalog produk, harga modal, harga jual, dan jumlah stok terkini.
5. **`pembelian`**: Menyimpan kepala transaksi pengadaan barang dari pemasok.
6. **`detail_pembelian`**: Menyimpan rincian item, kuantitas, dan harga beli per faktur pembelian.
7. **`penjualan` & `detail_penjualan`**: Menyimpan kepala nota penjualan serta rincian barang yang dibeli.

---

## 5. Aturan Bisnis (`AB-xx`)

| Kode | Pernyataan Aturan Bisnis |
| :--- | :--- |
| **AB-01** | Setiap nota penjualan dan faktur pembelian memiliki nomor unik dan wajib memuat minimal $1$ baris item barang. |
| **AB-02** | Anggota berstatus `aktif` memperoleh potongan diskon sebesar $5\%$ dari total belanja. |
| **AB-03** | Jumlah `stok` barang tidak boleh bernilai negatif ($\ge 0$), serta harga beli dan harga jual harus lebih dari $0$. |
| **AB-04** | Harga satuan saat transaksi wajib disimpan pada `detail_penjualan` dan `detail_pembelian` agar riwayat nota lama tidak berubah saat harga master naik. |
| **AB-05** | Nomor Induk Mahasiswa (`nim`) pada entitas `anggota` bersifat unik dan tidak boleh didaftarkan ganda. |
| **AB-06** | Barang dengan `stok <= stok_minimum` wajib masuk ke daftar prioritas pengadaan ulang kepada pemasok. |

---

## 6. Kebutuhan Informasi (`KI-xx`)

| Kode | Pertanyaan / Laporan yang Dibutuhkan | Entitas Terkait |
| :--- | :--- | :--- |
| **KI-01** | Total omzet penjualan kotor dan bersih (setelah diskon) secara harian maupun bulanan. | `penjualan`, `detail_penjualan`, `anggota` |
| **KI-02** | Daftar $5$ barang terlaris berdasarkan total kuantitas terjual dalam periode tertentu. | `barang`, `detail_penjualan`, `penjualan` |
| **KI-03** | Daftar barang yang jumlah stoknya berada di bawah atau sama dengan batas `stok_minimum`. | `barang` |
| **KI-04** | Peringkat $10$ anggota aktif dengan akumulasi nilai transaksi belanja terbesar. | `anggota`, `penjualan`, `detail_penjualan` |

---

## 7. Matriks CRUD

| Kode | Proses Bisnis | `petugas` | `anggota` | `pemasok` | `barang` | `pembelian` | `detail_pembelian` | `penjualan` | `detail_penjualan` |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **PB-01** | Pendaftaran Anggota Baru | R | **C, R** | - | - | - | - | - | - |
| **PB-02** | Pengelolaan Master Barang | R | - | - | **C, R, U** | - | - | - | - |
| **PB-03** | Pengadaan Barang | R | - | R | R, **U** | **C, R** | **C, R** | - | - |
| **PB-04** | Transaksi Penjualan Harian | R | R | - | R, **U** | - | - | **C, R** | **C, R** |
| **PB-05** | Pelaporan Keuangan & Stok | R | R | R | R | R | R | R | R |
| **PB-06** | Pengelolaan Data Pemasok | R | - | **C, R, U** | - | - | - | - | - |
| **PB-07** | Pembaruan Status Anggota | R | R, **U** | - | - | - | - | - | - |

---

## 8. Kamus Data Awal

| Entitas | Nama Elemen | Arti & Tipe Data | Contoh Nilai | Aturan & Keterangan | Penanggung Jawab |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `petugas` | `id_petugas` | Kode unik petugas (`VARCHAR(10)`) | `PTG-01` | Primary Key (`PK`), wajib isi | Ketua Kopma |
| `petugas` | `nama_petugas` | Nama lengkap petugas (`VARCHAR(100)`) | `Rina Marlina` | Wajib isi (`NOT NULL`) | Ketua Kopma |
| `petugas` | `peran` | Jabatan operasional (`VARCHAR(30)`) | `Kasir` | `Ketua`, `Kasir`, `Petugas Gudang` | Ketua Kopma |
| `anggota` | `id_anggota` | Nomor induk anggota (`VARCHAR(12)`) | `ANG-2601` | Primary Key (`PK`), wajib isi | Kasir |
| `anggota` | `nim` | Nomor Induk Mahasiswa (`VARCHAR(15)`) | `25430063` | `UNIQUE`, wajib isi | Kasir |
| `anggota` | `nama_anggota` | Nama lengkap mahasiswa (`VARCHAR(100)`) | `Awab Abdul Khodir` | Wajib isi | Kasir |
| `anggota` | `no_hp_anggota` | Nomor telepon pribadi (`VARCHAR(15)`) | `081272001122` | Data pribadi, akses terbatas | Ketua Kopma |
| `anggota` | `status_aktif` | Status keanggotaan (`VARCHAR(10)`) | `aktif` | Nilai: `aktif` / `nonaktif` | Ketua Kopma |
| `pemasok` | `id_pemasok` | Kode unik pemasok (`VARCHAR(10)`) | `SUP-01` | Primary Key (`PK`), wajib isi | Petugas Gudang |
| `pemasok` | `nama_pemasok` | Nama instansi/toko pemasok (`VARCHAR(100)`) | `CV Sumber Jaya` | Wajib isi | Petugas Gudang |
| `pemasok` | `telepon_pemasok` | Kontak telepon pemasok (`VARCHAR(15)`) | `072541234` | Wajib isi | Petugas Gudang |
| `barang` | `kode_barang` | Kode SKU barang (`VARCHAR(12)`) | `BRG-001` | Primary Key (`PK`), wajib isi | Petugas Gudang |
| `barang` | `nama_barang` | Nama item produk (`VARCHAR(100)`) | `Buku Tulis 58 Lbr` | Wajib isi | Petugas Gudang |
| `barang` | `harga_beli` | Harga modal beli (`DECIMAL(12,2)`) | `4500.00` | Wajib $> 0$ | Petugas Gudang |
| `barang` | `harga_jual` | Harga jual eceran (`DECIMAL(12,2)`) | `5500.00` | Wajib $> 0$ | Petugas Gudang |
| `barang` | `stok` | Jumlah stok tersedia (`INT`) | `40` | Wajib $\ge 0$ | Petugas Gudang |
| `barang` | `stok_minimum` | Ambang batas stok aman (`INT`) | `10` | Wajib $\ge 0$ | Petugas Gudang |
| `pembelian` | `no_faktur_beli` | Nomor unik faktur beli (`VARCHAR(20)`) | `PB-2609-001` | Primary Key (`PK`), wajib isi | Petugas Gudang |
| `pembelian` | `tanggal_beli` | Waktu pengadaan (`DATETIME`) | `2026-09-10 09:00:00` | Wajib isi | Petugas Gudang |
| `detail_pembelian` | `jumlah_beli` | Kuantitas masuk (`INT`) | `50` | Wajib $\ge 1$ | Petugas Gudang |
| `detail_pembelian` | `harga_beli_satuan` | Harga beli saat transaksi (`DECIMAL(12,2)`) | `4500.00` | Wajib $> 0$ | Petugas Gudang |
| `penjualan` | `no_nota` | Nomor unik nota jual (`VARCHAR(20)`) | `PJ-2609-0142` | Primary Key (`PK`), wajib isi | Kasir |
| `penjualan` | `tanggal_jual` | Waktu transaksi (`DATETIME`) | `2026-09-12 13:20:00` | Wajib isi | Kasir |
| `detail_penjualan` | `jumlah_jual` | Kuantitas terjual (`INT`) | `2` | Wajib $\ge 1$ | Kasir |
| `detail_penjualan` | `harga_jual_satuan` | Harga jual saat transaksi (`DECIMAL(12,2)`) | `5500.00` | Wajib $> 0$ | Kasir |

---

## 9. Kebutuhan Non-Fungsional
* **Volume Transaksi:** Sistem dirancang menampung rata-rata $\pm 150$ nota penjualan per hari dengan $2$–$5$ baris item per nota.
* **Retensi Data:** Seluruh riwayat transaksi penjualan dan pembelian disimpan minimal selama $5$ tahun untuk keperluan audit tahunan koperasi.
* **Keamanan & Privasi Data:** Atribut `no_hp_anggota` diklasifikasikan sebagai data pribadi sehingga hanya dapat diakses oleh **Ketua Kopma** dan disembunyikan dari tampilan kasir umum.

---

## 10. Isu Kualitas Data & Mitigasi
* **Stok Minus Akibat Selisih Pencatatan:** Dicegah dengan aturan validasi `stok >= 0` dan pembaruan stok otomatis setiap transaksi penjualan/pembelian disimpan.
* **Perubahan Harga Jual Lama:** Dicegah dengan menyalin nilai `harga_jual` ke kolom `harga_jual_satuan` pada `detail_penjualan` saat transaksi dibuat.
* **Anggota Lupa Membawa Kartu:** Dimoderasi dengan pencarian cepat menggunakan `nim` atau `nama_anggota` oleh kasir pada saat transaksi.