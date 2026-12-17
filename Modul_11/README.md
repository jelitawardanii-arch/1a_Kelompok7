# Praktikum Modul 11 - Perkembangan DBMS dan Lingkup Penerapan Basis Data

**Mata Kuliah:** Praktik Basis Data (RPL24108), Pertemuan 11
**Proyek PjBL:** Sistem Informasi Manajemen Laundry (SIM-LAUNDRY)
**Database dan DBMS:** `db_laundry` pada MySQL Community Server 8.4.3

## Identitas Kelompok (Kelompok 7, Kelas 1A TRPL)

| No | Nama Mahasiswa | NIM |
| :---: | :--- | :---: |
| 1 | Khansa Qais Fernanda | 264311019 |
| 2 | Jelita Palupi Kusuma W. | 264311017 |
| 3 | Zahro Choirun Latifah | 264311030 |

## Isi Folder

```txt
Modul_11/
|-- sql/
|   |-- 01_database.sql          identifikasi DBMS dan pembuatan database db_laundry
|   |-- 02_tabel.sql             5 tabel db_laundry + tabel layanan_spesifikasi (kolom JSON)
|   |-- 03_data_awal.sql         data awal layanan, pengguna, pesanan, detail, pembayaran, spesifikasi JSON
|   `-- 04_pengujian_json.sql    baca, ubah, tambah, hapus, cari atribut JSON, JOIN, ROLLBACK
|-- dokumentasi/
|   |-- tabel perbandingan DBMS.pdf               MySQL, CockroachDB, MongoDB
|   |-- analisis DBMS.pdf                         lingkup penerapan dan alasan pemilihan DBMS
|   `-- Analisis Model Objek dan Relasional.pdf   pemodelan objek dan pemetaannya ke tabel
|-- diagram/
|   `-- pemodelan_objek.png      UML class diagram Layanan dan 4 kelas turunan
|-- bukti/                       hasil eksekusi di MySQL 8.4.3 (01 s.d. 09)
|-- modul11.sql                  gabungan sql/01 s.d. 04
|-- worksheet_modul11.docx
|-- worksheet_modul11.pdf
`-- README.md
```

## Kaitan dengan Modul Lain

Lima tabel di `db_laundry` (pengguna, layanan, pesanan, detail_pesanan, pembayaran) sama dengan yang dipakai Modul 12 sampai 15. Modul 11 hanya menambah tabel `layanan_spesifikasi` (relasi 1:1 dengan layanan) untuk praktikum JSON dan pemodelan objek. CockroachDB yang dibandingkan di sini menjadi DBMS tujuan migrasi di Modul 12 dan 13 (`db_laundry_crdb`).

## Cara Menjalankan

Jalankan di MySQL 8.4 yang belum punya database `db_laundry`:

```bash
mysql -u root < modul11.sql
```

Atau bertahap:

```bash
mysql -u root < sql/01_database.sql
mysql -u root < sql/02_tabel.sql
mysql -u root < sql/03_data_awal.sql
mysql -u root < sql/04_pengujian_json.sql
```
