# Praktikum Modul 13 – Polyglot Persistence & Migrasi Parsial MySQL ke CockroachDB

**Mata Kuliah:** Praktik Basis Data (RPL24108) · **Pertemuan:** 13  
**Konsep Utama:** Polyglot Persistence (`MySQL 8.4.3` + `CockroachDB CCL v26.4.1`)  
**Proyek PjBL:** Sistem Informasi Layanan dan Komposisi Bahan Pencuci Usaha Jasa Laundry (`SI-Laundry`)  
**DBMS Sumber:** MySQL Community Server 8.4.3 (`sistem_laundry`)  
**DBMS Tujuan:** CockroachDB CCL v26.4.1 — Kategori **NewSQL / Distributed SQL** (`si_laundry_transaksi`)  

---

## Identitas Kelompok & Anggota

| No | Nama Mahasiswa | NIM | Kelas | Peran & Kontribusi | Skor (1–4) |
| :---: | :--- | :---: | :---: | :--- | :---: |
| 1 | **Khansa Qais Fernanda** | **264311019** | **TRPL 1A** | Ekstraksi data MySQL, pembuatan skema & loading CockroachDB, pengujian workload transaksi, pengelolaan Git | **4 (Sangat Baik)** |
| 2 | **Jelita Palupi** | **264311017** | **TRPL 1A** | Pemetaan struktur data, penulisan script transformasi ETL (UUID & outlet), pengujian CRUD & validasi silang | **4 (Sangat Baik)** |
| 3 | **Zahro Choirun Latifah** | **264311030** | **TRPL 1A** | Analisis kebutuhan migrasi Polyglot Persistence, evaluasi trade-off, penyusunan laporan & post-test | **4 (Sangat Baik)** |

**Nama Kelompok:** KELOMPOK MAC OS  

---

## Struktur Direktori Repositori

Mengikuti struktur repositori yang disarankan pada Modul 13:

```txt
BasisData-Modul13-Polyglot-CockroachDB/
│
├── mysql/
│   └── source-schema-and-data/
│       ├── sistem_laundry_source.sql            # Skema & data sumber SI-Laundry (9 tabel MySQL)
│       └── query_verifikasi_sumber.sql          # Query cek jumlah baris, omzet & takaran sumber
│
├── migration/
│   ├── extraction/
│   │   ├── extract_mysql.sql                    # Query seleksi 3 tabel transaksi (tanpa foto_cucian)
│   │   ├── pesanan_raw.csv                      # Hasil ekstraksi 7 baris pesanan
│   │   ├── rincian_layanan_raw.csv              # Hasil ekstraksi 7 baris rincian layanan
│   │   └── pesanan_bahan_raw.csv                # Hasil ekstraksi 17 baris pemakaian bahan + nama_bahan
│   ├── transformation/
│   │   ├── transform_data.py                    # Transformasi INT -> UUID v5, pisah kode_nota, tambah kode_outlet
│   │   ├── transaksi_pesanan_crdb.csv           # Data pesanan siap muat ke CockroachDB
│   │   ├── transaksi_rincian_crdb.csv           # Data rincian layanan siap muat ke CockroachDB
│   │   └── transaksi_bahan_crdb.csv             # Data pemakaian bahan siap muat ke CockroachDB
│   └── loading/
│       └── load_to_cockroachdb.sql              # Script INSERT 31 baris ke CockroachDB & verifikasi
│
├── target-dbms/
│   ├── structure/
│   │   └── 01_create_schema_cockroachdb.sql     # DDL database si_laundry_transaksi (UUID, CHECK, covering index)
│   ├── crud/
│   │   └── 02_pengujian_crud.sql                # Uji CREATE, READ, UPDATE, DELETE (ON DELETE CASCADE)
│   └── workload-query/
│       └── 03_pengujian_workload_transaksi.sql  # Uji SERIALIZABLE, COMMIT/ROLLBACK, agregasi outlet & EXPLAIN ANALYZE
│
├── evidence/
│   ├── screenshots/
│   │   ├── 01_sumber_mysql.png                  # Verifikasi 9 tabel & 31 baris sumber pada MySQL 8.4.3
│   │   ├── 02_ekstraksi_transformasi.png        # Bukti ekstraksi CSV & transformasi Python ETL
│   │   ├── 03_loading_validasi_cockroachdb.png  # Pembuatan skema CockroachDB & hasil loading 31 baris
│   │   ├── 04_pengujian_crud.png                # Bukti operasi CREATE, READ, UPDATE, & DELETE CASCADE
│   │   ├── 05_pengujian_workload_transaksi.png  # Bukti transaksi SERIALIZABLE, COMMIT/ROLLBACK & EXPLAIN ANALYZE
│   │   └── 06_validasi_perbandingan_data.png    # Validasi silang MySQL vs CockroachDB (100% cocok)
│   ├── diagram_arsitektur_polyglot.png          # Diagram arsitektur Polyglot Persistence & alur ETL
│   └── hasil_pengujian.txt                      # Log lengkap seluruh eksekusi nyata MySQL & CockroachDB
│
├── P13_Kelompok_MAC_OS_CockroachDB.pdf          # Laporan Lembar Kerja Praktikum Modul 13 (PDF)
├── P13_Kelompok_MAC_OS_CockroachDB.docx         # Naskah dokumen Word laporan Modul 13
└── README.md                                    # Dokumentasi repositori praktikum
```

---

## Ringkasan Pembagian Polyglot Persistence (SI-Laundry)

| DBMS | Database | Data yang Dikelola | Alasan Teknis |
| :--- | :--- | :--- | :--- |
| **MySQL 8.4.3** (Sumber & Master) | `sistem_laundry` | `admin`, `pelanggan`, `bahan_pencuci`, `bahan_sensitif`, `kandungan_bahan_sensitif`, `profil_sensitif_pelanggan`, serta kolom `foto_cucian` | Data master stabil, volume kecil, jarang berubah, autentikasi kasir & media publik sangat efisien di MySQL. |
| **CockroachDB v26.4.1** (Tambahan / NewSQL) | `si_laundry_transaksi` | `transaksi_pesanan` (7 baris), `transaksi_rincian` (7 baris), `transaksi_bahan` (17 baris) — total **31 baris** | Data transaksi paling aktif ditulis lintas kasir/cabang, butuh transaksi **ACID `SERIALIZABLE`** dan *horizontal scaling* anti-*hotspot* (`UUID`). |

---

## Ringkasan Hasil Migrasi & Validasi Silang

| Indikator Validasi | MySQL 8.4.3 (`sistem_laundry`) | CockroachDB v26.4.1 (`si_laundry_transaksi`) | Status |
| :--- | :---: | :---: | :---: |
| Jumlah baris tabel pesanan | 7 | 7 | **Cocok 100%** |
| Jumlah baris tabel rincian layanan | 7 | 7 | **Cocok 100%** |
| Jumlah baris tabel pemakaian bahan | 17 | 17 | **Cocok 100%** |
| Total baris dimigrasikan | 31 | 31 | **Cocok 100%** |
| Total omzet (`SUM(total_biaya)`) | Rp 368.000,00 | Rp 368.000,00 | **Cocok 100%** |
| Total takaran bahan (`SUM(takaran_ml)`) | 920,00 ml | 920,00 ml | **Cocok 100%** |

### Ringkasan Pengujian Operasi & Workload NewSQL
- **CRUD:** `INSERT` pesanan `LND-008`, `SELECT JOIN` 3 tabel, `UPDATE` status (`Diterima` -> `Dicuci`) & biaya (`45.000` -> `52.000`), dan `DELETE` dengan `ON DELETE CASCADE` berhasil tanpa meninggalkan baris yatim.
- **Workload Transaksi ACID (`SERIALIZABLE`):** Transaksi `BEGIN ... COMMIT` (pesanan `LND-009` + rincian + bahan) tersimpan atomik, dan simulasi perubahan keliru `BEGIN ... ROLLBACK` batal utuh tanpa merusak data.
- **Performa Index-Only Scan (`EXPLAIN ANALYZE`):** Pencarian pesanan `Madiun-Timur` berstatus `Dicuci` sejak `2026-11-10` memakai *covering index* `idx_transaksi_outlet_status` dengan hanya **2 KV rows (246 B, 1 gRPC call)** dan waktu eksekusi **2 ms**.

---

## Panduan Menjalankan Ulang Pipeline Migrasi

```bash
mysql -u root < mysql/source-schema-and-data/sistem_laundry_source.sql
python migration/transformation/transform_data.py
cockroach sql --insecure --host=localhost:26257 < target-dbms/structure/01_create_schema_cockroachdb.sql
cockroach sql --insecure --host=localhost:26257 < migration/loading/load_to_cockroachdb.sql
cockroach sql --insecure --host=localhost:26257 < target-dbms/crud/02_pengujian_crud.sql
cockroach sql --insecure --host=localhost:26257 < target-dbms/workload-query/03_pengujian_workload_transaksi.sql
```

---

## Berkas Laporan & Bukti

1. [P13_Kelompok_MAC_OS_CockroachDB.pdf](P13_Kelompok_MAC_OS_CockroachDB.pdf) – Laporan Lengkap Lembar Kerja Praktikum Modul 13
2. [evidence/diagram_arsitektur_polyglot.png](evidence/diagram_arsitektur_polyglot.png) – Diagram Arsitektur Polyglot Persistence & Pipeline ETL
3. [evidence/hasil_pengujian.txt](evidence/hasil_pengujian.txt) – Log Eksekusi Nyata MySQL 8.4.3 & CockroachDB v26.4.1
