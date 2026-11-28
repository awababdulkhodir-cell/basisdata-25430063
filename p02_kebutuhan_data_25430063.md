# Dokumen Kebutuhan Pengelolaan Data — Proyek Toko Daring Niaga AAK

* **Nama Mahasiswa** : Awab Abdul Khodir
* **NPM / Kelas** : `25430063` / Kelas C
* **Organisasi Fiktif** : Toko Daring Niaga AAK (Tema: Toko Daring / *E-Commerce*)
* **Parameter Personal ($P$)** : $P = (63 \bmod 9) + 1 = 1$

---

## 1. Latar Belakang & Aktivitas Operasional
**Toko Daring Niaga AAK** adalah usaha ritel daring yang menjual perangkat elektronik dan aksesori komputer kepada pelanggan secara nasional. Saat ini pencatatan pesanan pelanggan, pengecekan bukti transfer, pembaruan stok gudang, dan pengiriman resi kurir masih dilakukan terpisah melalui lembar kerja (*spreadsheet*) dan pesan singkat. Sistem basis data dibutuhkan agar alur pemesanan (*checkout*), verifikasi pembayaran, pemotongan stok, dan pelacakan pengiriman berjalan terpadu tanpa risiko selisih stok maupun hilangnya riwayat transaksi pelanggan.

---

## 2. Aktor & Proses Bisnis (`PB-xx`)

| Kode | Nama Proses Bisnis | Aktor Utama | Ringkasan Aktivitas |
| :--- | :--- | :--- | :--- |
| **PB-01** | Registrasi & Pembaruan Akun Pelanggan | Pelanggan | Calon pembeli mendaftarkan akun baru beserta email unik, nomor HP, dan alamat pengiriman default. |
| **PB-02** | Pengelolaan Katalog Produk & Admin | Admin Toko, Manajer Operasional | Admin menambah dan memperbarui data produk, harga, serta stok; Manajer mengelola data akun admin. |
| **PB-03** | Pembuatan Pesanan (*Checkout*) | Pelanggan | Pelanggan membuat pesanan produk (maksimal $3$ jenis item sesuai $P+2$), memilih kurir, dan sistem mengurangi stok. |
| **PB-04** | Pencatatan & Verifikasi Pembayaran | Pelanggan, Admin Toko | Pelanggan mengunggah bukti pembayaran atas nomor pesanan, lalu admin memverifikasi validitas pembayaran. |
| **PB-05** | Pemrosesan Pengiriman & Resi | Admin Toko, Kurir Ekspedisi | Admin menjadwalkan pengiriman bagi pesanan berstatus bayar `valid` dan mencatat nomor resi ekspedisi. |
| **PB-06** | Pelaporan Penjualan & Audit Stok | Manajer Operasional, Admin Toko | Menyusun laporan omzet penjualan periodik, produk terlaris, dan produk dengan stok menipis. |

---

## 3. Dokumen Sumber Fiktif (Halaman Invoice Pesanan `ORD-202611-0001`)

### 3.1 Rancangan Dokumen Sumber
```text
====================================================================
                    TOKO DARING NIAGA AAK
                INVOICE / RINGKASAN PESANAN
--------------------------------------------------------------------
No. Pesanan   : ORD-202611-0001       Tanggal : 2026-11-28 10:15:00
ID Pelanggan  : PLG-2026-001          Nama    : Nadia Putri Lestari
Alamat Kirim  : Jl. ZA Pagar Alam No. 45, Bandar Lampung
Kurir / Resi  : JNE Reguler / JNE88291004512
--------------------------------------------------------------------
Kode      Nama Produk                  Qty   Harga Satuan   Subtotal
PRD-001   Mouse Wireless M240           2      185.000      370.000
PRD-004   Mousepad Ergonomis Gel        1       45.000       45.000
--------------------------------------------------------------------
Subtotal Barang   : Rp 415.000
Diskon Promo (1%) : Rp   4.150
Ongkos Kirim      : Rp  18.000
Total Tagihan     : Rp 428.850   | Status Bayar: VALID (QRIS)
====================================================================
```

### 3.2 Pembedahan Elemen Data

| Elemen pada Dokumen | Status Penyimpanan | Keterangan / Alasan |
| :--- | :---: | :--- |
| `no_pesanan`, `tanggal_pesan` | **Disimpan** | Identitas unik transaksi dan waktu pembuatan pesanan pada entitas `pesanan`. |
| `id_pelanggan`, `alamat_kirim` | **Disimpan** | Referensi pemesan dan alamat tujuan yang dikunci khusus untuk pesanan tersebut. |
| `ongkos_kirim`, `diskon_persen` | **Disimpan** | Biaya kirim dan persentase diskon ($1\%$) yang berlaku saat transaksi terjadi. |
| `kode_produk`, `jumlah_beli`, `harga_saat_pesan` | **Disimpan** | Rincian item pesanan beserta harga historis per unit pada `detail_pesanan`. |
| `no_resi`, `nama_kurir`, `metode_bayar`, `status_verifikasi` | **Disimpan** | Informasi pengiriman pada entitas `pengiriman` dan status transaksi pada `pembayaran`. |
| `subtotal`, `nominal_diskon`, `total_tagihan` | **Tidak Disimpan** | Nilai turunan hasil kalkulasi aritmetika yang dihitung saat kueri laporan dijalankan. |

---

## 4. Entitas Kandidat
1. **`admin`**: Menyimpan data pengelola toko daring yang memverifikasi pembayaran dan memproses pesanan.
2. **`pelanggan`**: Menyimpan profil pelanggan terdaftar beserta kontak dan alamat utama.
3. **`produk`**: Menyimpan katalog barang, harga satuan terkini, dan jumlah stok siap jual.
4. **`pesanan`**: Menyimpan kepala transaksi pesanan, alamat kirim historis, ongkos kirim, dan diskon.
5. **`detail_pesanan`**: Menyimpan rincian item produk, kuantitas, dan harga satuan saat dipesan.
6. **`pembayaran`**: Menyimpan data pembayaran pelanggan dan status verifikasinya oleh admin.
7. **`pengiriman`**: Menyimpan data ekspedisi kurir, nomor resi, dan status pengiriman paket.

---

## 5. Aturan Bisnis (`AB-xx`)

| Kode | Pernyataan Aturan Bisnis |
| :--- | :--- |
| **AB-01** | Setiap `admin`, `pelanggan`, `produk`, `pesanan`, `pembayaran`, dan `pengiriman` memiliki kode identitas unik (`PK`), serta `email` pelanggan dan admin tidak boleh ganda (`UNIQUE`). |
| **AB-02** | Stok produk tidak boleh negatif ($\ge 0$), sedangkan `harga_satuan` dan `ongkos_kirim` wajib bernilai positif ($> 0$). |
| **AB-03** | Satu pesanan dibuat oleh tepat satu pelanggan dan wajib memuat minimal $1$ item produk. |
| **AB-04** | *(Ketentuan Parameter $P=1$)* Satu pesanan hanya boleh memuat maksimal $P + 2 = 3$ jenis item produk yang berbeda. |
| **AB-05** | *(Ketentuan Parameter $P=1$)* Pelanggan yang melakukan transaksi minimal Rp200.000 berhak memperoleh diskon promo sebesar $P = 1\%$. |
| **AB-06** | Nilai `harga_saat_pesan`, `ongkos_kirim`, dan `alamat_kirim` wajib disimpan per pesanan agar perubahan data master di kemudian hari tidak mengubah riwayat transaksi lama. |
| **AB-07** | Pengiriman paket (`pengiriman`) hanya dapat dibuat dan diproses apabila pesanan telah memiliki catatan `pembayaran` dengan `status_verifikasi = 'valid'`. |
| **AB-08** | Pelanggan berstatus `nonaktif` dan produk dengan `stok = 0` tidak dapat dimasukkan ke dalam transaksi pemesanan baru. |

---

## 6. Kebutuhan Informasi (`KI-xx`)

| Kode | Pertanyaan / Laporan yang Dibutuhkan | Entitas Terkait |
| :--- | :--- | :--- |
| **KI-01** | Daftar produk aktif yang jumlah stoknya berada pada batas kritis ($\le 5$ unit). | `produk` |
| **KI-02** | Rekapitulasi total unit terjual dan total pendapatan kotor per produk dalam rentang tanggal tertentu. | `produk`, `detail_pesanan`, `pesanan` |
| **KI-03** | Daftar pelanggan aktif yang sudah mendaftar tetapi belum pernah membuat pesanan sama sekali. | `pelanggan`, `pesanan` |
| **KI-04** | Daftar pesanan yang sudah dibayar pelanggan tetapi masih menunggu verifikasi admin (`status_verifikasi = 'menunggu'`). | `pesanan`, `pelanggan`, `pembayaran` |
| **KI-05** | Peringkat $5$ produk terlaris berdasarkan total kuantitas penjualan pada pengiriman yang telah berstatus `terkirim`. | `produk`, `detail_pesanan`, `pesanan`, `pengiriman` |

---

## 7. Matriks CRUD

| Kode | Proses Bisnis | `admin` | `pelanggan` | `produk` | `pesanan` | `detail_pesanan` | `pembayaran` | `pengiriman` |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **PB-01** | Registrasi & Pembaruan Pelanggan | - | **C, R, U** | - | - | - | - | - |
| **PB-02** | Pengelolaan Katalog & Admin | **C, R, U** | - | **C, R, U** | - | - | - | - |
| **PB-03** | Pembuatan Pesanan (*Checkout*) | - | R | R, **U** | **C, R** | **C, R** | - | - |
| **PB-04** | Pencatatan & Verifikasi Pembayaran | R | R | - | R, **U** | - | **C, R, U** | - |
| **PB-05** | Pemrosesan Pengiriman & Resi | R | R | - | R, **U** | R | R | **C, R, U** |
| **PB-06** | Pelaporan Penjualan & Audit Stok | R | R | R | R | R | R | R |

---

## 8. Kamus Data Awal (24 Elemen Data)

| Entitas | Nama Elemen | Arti & Tipe Data | Contoh Nilai | Aturan & Keterangan | Penanggung Jawab |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `admin` | `id_admin` | Kode unik pengelola (`VARCHAR(10)`) | `ADM-001` | Primary Key (`PK`), wajib isi | Manajer Operasional |
| `admin` | `nama_admin` | Nama lengkap admin (`VARCHAR(100)`) | `Awab Abdul Khodir` | Wajib isi (`NOT NULL`) | Manajer Operasional |
| `admin` | `email_admin` | Email resmi admin (`VARCHAR(100)`) | `awab@niagaaak.id` | `UNIQUE`, data pribadi terbatas | Manajer Operasional |
| `pelanggan` | `id_pelanggan` | Kode unik pelanggan (`VARCHAR(12)`) | `PLG-2026-001` | Primary Key (`PK`), wajib isi | Pelanggan |
| `pelanggan` | `nama_pelanggan` | Nama lengkap pelanggan (`VARCHAR(100)`) | `Nadia Putri Lestari` | Wajib isi | Pelanggan |
| `pelanggan` | `email_pelanggan` | Email login pelanggan (`VARCHAR(100)`) | `nadia@gmail.com` | `UNIQUE`, data pribadi | Pelanggan |
| `pelanggan` | `no_hp` | Nomor telepon/WA (`VARCHAR(15)`) | `085279112233` | Data pribadi, wajib isi | Pelanggan |
| `pelanggan` | `alamat_utama` | Alamat pengiriman default (`TEXT`) | `Jl. ZA Pagar Alam No. 45` | Data pribadi, wajib isi | Pelanggan |
| `pelanggan` | `status_akun` | Status aktif pelanggan (`VARCHAR(10)`) | `aktif` | Nilai: `aktif` / `nonaktif` | Admin Toko |
| `produk` | `kode_produk` | Kode SKU produk (`VARCHAR(12)`) | `PRD-001` | Primary Key (`PK`), wajib isi | Admin Toko |
| `produk` | `nama_produk` | Nama barang katalog (`VARCHAR(120)`) | `Mouse Wireless M240` | Wajib isi | Admin Toko |
| `produk` | `harga_satuan` | Harga jual saat ini (`DECIMAL(12,2)`) | `185000.00` | Wajib $> 0$ | Admin Toko |
| `produk` | `stok` | Jumlah unit tersedia (`INT`) | `24` | Wajib $\ge 0$ | Admin Toko |
| `pesanan` | `no_pesanan` | Nomor unik pesanan (`VARCHAR(20)`) | `ORD-202611-0001` | Primary Key (`PK`), wajib isi | Admin Toko |
| `pesanan` | `tanggal_pesan` | Waktu checkout (`DATETIME`) | `2026-11-28 10:15:00` | Wajib isi | Admin Toko |
| `pesanan` | `alamat_kirim` | Alamat tujuan pesanan (`TEXT`) | `Jl. ZA Pagar Alam No. 45` | Data pribadi, dikunci per order | Pelanggan |
| `pesanan` | `ongkos_kirim` | Biaya kirim pesanan (`DECIMAL(12,2)`) | `18000.00` | Wajib $> 0$ | Admin Toko |
| `pesanan` | `diskon_persen` | Persentase diskon ($P=1$) (`DECIMAL(5,2)`) | `1.00` | Nilai $0$ atau $1.00$ | Admin Toko |
| `detail_pesanan` | `jumlah_beli` | Kuantitas item dipesan (`INT`) | `2` | Wajib $\ge 1$ | Pelanggan |
| `detail_pesanan` | `harga_saat_pesan` | Harga historis per unit (`DECIMAL(12,2)`) | `185000.00` | Wajib $> 0$ | Admin Toko |
| `pembayaran` | `id_pembayaran` | Kode unik pembayaran (`VARCHAR(20)`) | `PAY-202611-0001` | Primary Key (`PK`), wajib isi | Admin Toko |
| `pembayaran` | `metode_bayar` | Kanal pembayaran (`VARCHAR(30)`) | `QRIS` | `QRIS`, `Transfer Bank`, `E-Wallet` | Pelanggan |
| `pembayaran` | `jumlah_bayar` | Nominal dana dibayar (`DECIMAL(12,2)`) | `428850.00` | Wajib $> 0$ | Pelanggan |
| `pembayaran` | `status_verifikasi` | Status validasi bayar (`VARCHAR(15)`) | `valid` | `menunggu`, `valid`, `ditolak` | Admin Toko |
| `pengiriman` | `id_pengiriman` | Kode unik pengiriman (`VARCHAR(20)`) | `SHP-202611-0001` | Primary Key (`PK`), wajib isi | Admin Toko |
| `pengiriman` | `nama_kurir` | Jasa ekspedisi (`VARCHAR(50)`) | `JNE Reguler` | Wajib isi | Admin Toko |
| `pengiriman` | `no_resi` | Nomor resi pelacakan (`VARCHAR(30)`) | `JNE88291004512` | `UNIQUE`, wajib saat dikirim | Admin Toko |
| `pengiriman` | `status_kirim` | Status paket (`VARCHAR(20)`) | `dikirim` | `dikemas`, `dikirim`, `terkirim` | Admin Toko |

---

## 9. Kebutuhan Non-Fungsional & Perhitungan Parameter ($P$)
* **Perhitungan Parameter Personal ($P$):**
  $$P = (63 \bmod 9) + 1 = 0 + 1 = 1$$
  * **Batas maksimal item per transaksi:** $P + 2 = 1 + 2 = 3$ jenis item per pesanan.
  * **Persentase diskon promo:** $P = 1\%$ untuk pesanan dengan subtotal minimal Rp200.000.
  * **Perkiraan volume transaksi harian:** $40 + (5 \times 1) = 45$ transaksi pesanan per hari.
* **Retensi Data:** Seluruh riwayat transaksi pesanan, pembayaran, dan pengiriman disimpan minimal selama $5$ tahun.
* **Perlindungan Data Pribadi:** Kolom `email_pelanggan`, `no_hp`, `alamat_utama`, dan `alamat_kirim` dikategorikan sebagai data pribadi sehingga hanya dapat diakses penuh oleh **Admin Toko** untuk keperluan verifikasi dan pengiriman serta oleh **Pelanggan** pemilik akun.

---

## 10. Isu Kualitas Data & Mitigasi
* **Perubahan Harga, Ongkir, atau Alamat Setelah Pesanan Dibuat:** Dimoderasi dengan menyimpan `harga_saat_pesan` di `detail_pesanan` serta mengunci `ongkos_kirim` dan `alamat_kirim` di tabel `pesanan`.
* **Stok Minus Saat Pemesanan Bersamaan:** Dimoderasi dengan aturan `stok >= 0` dan pengecekan ketersediaan stok sebelum pesanan dikonfirmasi.
* **Nomor Resi Ganda atau Kosong Saat Status Dikirim:** Dimoderasi dengan kendala keunikan (`UNIQUE`) pada `no_resi` dan mewajibkan pengisian nomor resi saat status pengiriman berubah menjadi `dikirim`.