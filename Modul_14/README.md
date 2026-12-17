# Modul 14 - Optimisasi Query, Transaksi, dan Evaluasi Jenis Basis Data

Kelompok 7, Kelas 1A TRPL

1. Khansa Qais Fernanda (264311019)
2. Jelita Palupi Kusuma W. (264311017)
3. Zahro Choirun Latifah (264311030)

| | |
|---|---|
| Proyek | Sistem Informasi Manajemen Laundry (SIM-LAUNDRY) |
| DBMS utama | MySQL 8.4.3, database `db_laundry` |
| DBMS tambahan | CockroachDB v26.4.1, database `db_laundry_crdb` |
| Bagian yang diuji | Query pesanan siap diambil dan pembayarannya, covering index, COMMIT dan ROLLBACK, evaluasi CockroachDB |

## Kaitan dengan modul lain

| Modul | Hubungannya |
|---|---|
| `Modul_12` | Rancangan `db_laundry_crdb` dan pengenalan EXPLAIN di CockroachDB |
| `Modul_13` | Struktur dan data `db_laundry` yang dipakai di sini, beserta hasil migrasi ke CockroachDB yang dievaluasi di Aktivitas 5 |
| `Modul_15` | Indeks `idx_pembayaran_covering` dari modul ini ikut ada di `db_laundry.sql` Modul 15 |

## Struktur folder

```
Modul_14/
├── mysql/
│   ├── data-uji/
│   │   ├── 01_db_laundry_sumber.sql
│   │   └── 02_data_uji.sql
│   ├── query/
│   │   ├── query-before.sql
│   │   └── query-after.sql
│   ├── index/
│   │   └── index-optimization.sql
│   └── transaction/
│       └── transaction-test.sql
├── cockroachdb/
│   └── transaction/
│       └── transaction-test-crdb.sql
├── evidence/
│   ├── explain-before/
│   ├── explain-after/
│   └── transaction/
├── analysis/
│   └── performance-and-tradeoff.md
├── dokumentasi/
└── README.md
```

## Urutan menjalankan

MySQL:

```
mysql -u root < mysql/data-uji/01_db_laundry_sumber.sql
mysql -u root < mysql/data-uji/02_data_uji.sql
mysql -u root --table < mysql/query/query-before.sql
mysql -u root --table < mysql/index/index-optimization.sql
mysql -u root --table < mysql/query/query-after.sql
mysql -u root --table --force < mysql/transaction/transaction-test.sql
```

`01_db_laundry_sumber.sql` sama dengan file sumber Modul 13. Skrip ini berhenti kalau database `db_laundry` sudah ada, jadi data lama tidak tertimpa.

`transaction-test.sql` dijalankan dengan `--force` karena skenario terakhir sengaja membuat error foreign key.

CockroachDB, setelah struktur dan data Modul 13 dimuat:

```
cockroach sql --insecure --set=errexit=false < cockroachdb/transaction/transaction-test-crdb.sql
```

## Ringkasan hasil

| Indikator | Sebelum | Sesudah |
|---|---|---|
| Kolom | 8 | 5 |
| Indeks pesanan | idx_pesanan_status_tanggal | idx_pesanan_status_biaya |
| Indeks pembayaran | id_pesanan | idx_pembayaran_covering |
| Estimasi rows | 82 dan 1 | 82 dan 1 |
| Extra | NULL | Using index (kedua tabel) |
| Waktu aktual (median 15x) | 0,330 ms | 0,155 ms |

| Skenario transaksi | MySQL | CockroachDB |
|---|---|---|
| UPDATE + COMMIT | Tersimpan | Tersimpan |
| UPDATE + ROLLBACK | Kembali ke nilai awal | Kembali ke nilai awal |
| Beberapa UPDATE + COMMIT | Semua tersimpan | Tidak diuji (sudah di Modul 13) |
| Error di tengah transaksi | Perintah lain tetap jalan, harus ROLLBACK manual | Seluruh transaksi langsung dibatalkan |

Penjelasan lengkap ada di `analysis/performance-and-tradeoff.md`.

## Bukti

| File | Isi |
|---|---|
| `evidence/explain-before/00-data-uji.txt` | Jumlah data uji dan sebaran status |
| `evidence/explain-before/query-before.txt` | Hasil query awal, EXPLAIN, EXPLAIN ANALYZE |
| `evidence/explain-after/index-optimization.txt` | Pembuatan indeks dan SHOW INDEX |
| `evidence/explain-after/query-after.txt` | Hasil query sesudah optimisasi, EXPLAIN, EXPLAIN ANALYZE |
| `evidence/explain-after/perbandingan-waktu.txt` | Waktu 7 variasi query |
| `evidence/transaction/hasil-transaction-test.txt` | Uji transaksi MySQL |
| `evidence/transaction/hasil-transaction-test-crdb.txt` | Uji transaksi CockroachDB |
