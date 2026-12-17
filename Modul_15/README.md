# Proyek Perancangan Basis Data Sistem Informasi Laundry

## 1. Deskripsi Proyek
Proyek ini merupakan perancangan dan implementasi basis data untuk Sistem Informasi Laundry. Sistem dirancang untuk membantu pengelolaan data pelanggan, layanan laundry, pesanan, detail pesanan, dan pembayaran.

Proyek ini menggunakan dua DBMS, yaitu MySQL sebagai DBMS sumber dan CockroachDB sebagai DBMS tujuan untuk pengelolaan data transaksi.

## 2. DBMS yang Digunakan
- **DBMS Sumber:** MySQL/MariaDB
- **DBMS Tujuan:** CockroachDB
- **Nama Database:** `db_laundry`

## 3. Pembagian Pengelolaan Data

### MySQL
Digunakan untuk menyimpan data master:
- `pelanggan`: menyimpan informasi pelanggan.
- `layanan`: menyimpan informasi jenis dan harga layanan laundry.

### CockroachDB
Digunakan untuk menyimpan data transaksi:
- `pesanan`: menyimpan informasi transaksi pesanan.
- `detail_pesanan`: menyimpan rincian layanan dalam setiap pesanan.
- `pembayaran`: menyimpan informasi pembayaran pesanan.

Data transaksi dari MySQL dimigrasikan ke CockroachDB. Tabel sumber di MySQL tetap dipertahankan sebagai data asal dan untuk keperluan validasi migrasi.

## 4. Proses Bisnis
Proses bisnis Sistem Informasi Laundry meliputi:
1. Pelanggan melakukan pemesanan.
2. Sistem memeriksa data pelanggan.
3. Pelanggan memilih layanan laundry.
4. Sistem mencatat pesanan dan detail layanan.
5. Laundry memproses cucian.
6. Pelanggan melakukan pembayaran.
7. Sistem mencatat pembayaran.
8. Pelanggan mengambil cucian setelah proses selesai.

## 5. Struktur Repository

```text
├── README.md
├── design/
│   ├── diagram_proses_bisnis.md
│   └── erd_laundry.md
├── mysql/
│   └── db_laundry.sql
├── target-db/
│   └── cockroachdb.sql
├── evidence/
│   ├── select.png
│   ├── insert.png
│   ├── update.png
│   └── delete.png
└── docs/
    └── lembar_kerja_modul_15.pdf
```

## 6. Pengujian CRUD
Pengujian dilakukan pada CockroachDB sebagai DBMS tujuan dengan empat operasi utama:

- **CREATE (`INSERT`):** menambahkan data baru.
- **READ (`SELECT`):** menampilkan data yang tersimpan.
- **UPDATE (`UPDATE`):** memperbarui data.
- **DELETE (`DELETE`):** menghapus data pengujian.

Pengujian dilakukan pada tabel `pesanan`, `detail_pesanan`, dan `pembayaran`. Bukti pengujian disertakan dalam folder `evidence`.

## 7. Kesimpulan
Perancangan basis data Sistem Informasi Laundry menerapkan dua DBMS, yaitu MySQL dan CockroachDB. Pembagian pengelolaan data dilakukan dengan mempertahankan data pelanggan dan layanan pada MySQL, serta mengelola data transaksi pada CockroachDB.

Migrasi data dan pengujian CRUD dilakukan untuk memastikan struktur dan operasi basis data pada DBMS tujuan dapat berjalan sesuai kebutuhan proses bisnis laundry.
