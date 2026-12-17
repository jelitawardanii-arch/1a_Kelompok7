# Modul 13 - Migrasi Parsial MySQL ke CockroachDB

Kelompok 7, Kelas 1A TRPL

1. Khansa Qais Fernanda (264311019)
2. Zahro Choirun Latifah (264311030)
3. Jelita Palupi Kusuma W. (264311017)

Proyek: Sistem Informasi Manajemen Laundry (SIM-LAUNDRY)

| | |
|---|---|
| DBMS sumber | MySQL, database `db_laundry` |
| DBMS tujuan | CockroachDB v26.4.1, database `db_laundry_crdb` |
| Kategori | NewSQL |
| Data yang dipindah | `pesanan`, `detail_pesanan`, `pembayaran` |
| Data yang tetap di MySQL | `pengguna`, `layanan` |
| Workload | OLTP, banyak tulis (pesanan baru, ubah status, pelunasan) |

## Kaitan dengan modul lain di repo

Semua modul memakai studi kasus yang sama, yaitu laundry (SIM-LAUNDRY). Modul 13 adalah langkah ketika data transaksi benar-benar dipindah ke CockroachDB.

| Modul | Isi | Hubungannya dengan Modul 13 |
|---|---|---|
| `MODUL_10` | Tabel laundry di MySQL: pelanggan, layanan, pesanan, detail_pesanan | Bentuk awal tabel pesanan dan detail_pesanan yang dimigrasikan di sini |
| `Modul_11` | SIM-LAUNDRY di MySQL 8.4.3, perbandingan MySQL, PostgreSQL, MongoDB | Dasar memilih DBMS selain MySQL |
| `Modul_12` | Pengenalan CockroachDB, query tree, DCL, rancangan migrasi PjBL (`si_laundry_crdb`) | Rancangan migrasinya dijalankan di modul ini. Di Modul 12 kunci memakai UUID; di sini memakai IDENTITY supaya id lama dari MySQL tetap sama |
| `Modul_13` | Migrasi parsial `db_laundry` ke `db_laundry_crdb` | Modul ini |
| `Modul_15` | `db_laundry` di MySQL dan CockroachDB, uji CRUD | Pembagian data yang sama: master di MySQL, pesanan, detail_pesanan, pembayaran di CockroachDB dengan IDENTITY |

Di dump Modul 13 tabel akun bernama `pengguna`. Di Modul 15 tabel ini bernama `pelanggan`. Kolom yang menunjuk ke tabel itu tetap `id_pelanggan` di kedua modul.

## Struktur folder

```
Modul_13/
├── mysql/source-schema-and-data/
│   ├── 01_db_laundry_sumber.sql
│   └── 02_cek_data_sumber.sql
├── migration/
│   ├── extraction/
│   │   ├── 01_ekstraksi_mysql.sql
│   │   ├── pesanan.csv
│   │   ├── detail_pesanan.csv
│   │   └── pembayaran.csv
│   ├── transformation/
│   │   └── pemetaan_tipe_data.md
│   └── loading/
│       ├── 01_muat_data_cockroachdb.sql
│       └── 02_validasi_jumlah_data.sql
├── target-dbms/
│   ├── structure/01_struktur_cockroachdb.sql
│   ├── crud/01_crud_cockroachdb.sql
│   └── workload-query/01_workload_transaksi.sql
├── evidence/screenshots/
├── dokumentasi/
└── README.md
```

## Urutan menjalankan

MySQL:

```
mysql -u root < mysql/source-schema-and-data/01_db_laundry_sumber.sql
mysql -u root < mysql/source-schema-and-data/02_cek_data_sumber.sql
mysql -u root < migration/extraction/01_ekstraksi_mysql.sql
```

CockroachDB:

```
cockroach sql --insecure < target-dbms/structure/01_struktur_cockroachdb.sql
cockroach sql --insecure < migration/loading/01_muat_data_cockroachdb.sql
cockroach sql --insecure < migration/loading/02_validasi_jumlah_data.sql
cockroach sql --insecure < target-dbms/crud/01_crud_cockroachdb.sql
cockroach sql --insecure < target-dbms/workload-query/01_workload_transaksi.sql
```

`01_db_laundry_sumber.sql` membuat database `db_laundry` baru. Kalau database dengan nama itu sudah ada, skrip berhenti di baris pertama dan data lama tidak tersentuh.

## Hasil migrasi

| Tabel | MySQL | CockroachDB |
|---|---|---|
| pesanan | 3 | 3 |
| detail_pesanan | 4 | 4 |
| pembayaran | 3 | 3 |
| Total biaya | Rp100.000,00 | Rp100.000,00 |
| Total berat | 10,00 kg | 10,00 kg |

Subtotal detail tiap pesanan sama dengan `total_biaya` pesanannya (10001 = 34.000, 10002 = 36.000, 10003 = 30.000).

## Pengujian operasi

| Operasi | Perintah | Hasil |
|---|---|---|
| Create | INSERT pesanan baru dengan RETURNING | id 10004 terbentuk otomatis |
| Read | SELECT pesanan berstatus baru dan diproses | 3 baris (10002, 10003, 10004) |
| Update | UPDATE status pesanan 10002 | menjadi `siap_diambil` |
| Delete | DELETE pesanan 10004 | 1 baris terhapus |
| Workload | BEGIN, UPDATE pembayaran dan pesanan 10003, COMMIT | pembayaran `lunas`, pesanan `diproses` |

## Bukti

| No | File | Isi |
|---|---|---|
| 1 | `evidence/screenshots/01_buat_database.jpg` | Membuat database |
| 2 | `evidence/screenshots/02_create_table.jpg` | CREATE TABLE |
| 3 | `evidence/screenshots/03_show_tables.jpg` | SHOW TABLES |
| 4 | `evidence/screenshots/04_insert_data.jpg` | Memuat 3 pesanan, 4 detail, 3 pembayaran |
| 5 | `evidence/screenshots/05_uji_create_read.jpg` | Hitung baris, CREATE, READ |
| 6 | `evidence/screenshots/06_uji_update_delete.jpg` | UPDATE dan DELETE |
| 7 | `evidence/screenshots/07_uji_workload.jpg` | Transaksi BEGIN sampai COMMIT |
