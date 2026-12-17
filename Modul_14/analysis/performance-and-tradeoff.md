# Analisis Performa dan Trade-Off DBMS

## 1. Kebutuhan query

Kasir perlu melihat pesanan yang sudah `siap_diambil` beserta metode dan status pembayarannya, supaya tahu pesanan mana yang tinggal diserahkan dan mana yang masih harus ditagih.

Tabel: `pesanan` dan `pembayaran`, INNER JOIN lewat `id_pesanan`, filter `status_pesanan = 'siap_diambil'`.

## 2. Data uji

Data Modul 13 hanya 3 pesanan, terlalu sedikit untuk melihat rencana eksekusi. Sesuai modul, data uji ditambahkan tanpa mengubah struktur proyek (`mysql/data-uji/02_data_uji.sql`).

| Tabel | Jumlah baris |
|---|---|
| pengguna | 100.002 |
| pesanan | 10.003 (10.000 data uji + 3 data Modul 13) |
| detail_pesanan | 13.337 |
| pembayaran | 9.520 |

Sebaran status pesanan: selesai 9.188, dibatalkan 483, baru 84, diproses 83, dalam_pengantaran 83, siap_diambil 82.

## 3. Sebelum optimisasi

`mysql/query/query-before.sql` mengambil 8 kolom.

| Tabel | type | key | rows | Extra |
|---|---|---|---|---|
| pesanan | ref | idx_pesanan_status_tanggal | 82 | NULL |
| pembayaran | ref | id_pesanan | 1 | NULL |

Kedua tabel sudah memakai indeks, jadi tidak ada full table scan. Masalahnya ada di kolom `Extra` yang NULL. Untuk setiap baris yang ditemukan lewat indeks, MySQL masih harus membuka baris tabel aslinya untuk mengambil kolom lain. Pada 82 pesanan, itu berarti 82 kali baca ke tabel pesanan dan 82 kali ke tabel pembayaran.

## 4. Optimisasi

1. Kolom dikurangi dari 8 menjadi 5. Kasir tidak butuh `id_pelanggan`, `total_berat_kg`, dan `status_pesanan` (sudah pasti `siap_diambil`). Hasil diurutkan menurut `tanggal_pesanan`, supaya pesanan paling lama muncul di atas.
2. Dua covering index dibuat (`mysql/index/index-optimization.sql`):
   - `idx_pesanan_status_biaya (status_pesanan, tanggal_pesanan, total_biaya)`. Di InnoDB setiap indeks sekunder sudah menyimpan primary key, jadi `id_pesanan` ikut ada.
   - `idx_pembayaran_covering (id_pesanan, metode_pembayaran, status_pembayaran)`. Indeks ini juga dipakai di Modul 15.
3. Optimizer tetap memilih indeks lama `id_pesanan` untuk tabel pembayaran, jadi query sesudah optimisasi memakai `FORCE INDEX (idx_pembayaran_covering)`.

## 5. Sesudah optimisasi

| Tabel | type | key | rows | Extra |
|---|---|---|---|---|
| pesanan | ref | idx_pesanan_status_biaya | 82 | Using index |
| pembayaran | ref | idx_pembayaran_covering | 1 | Using index |

`Using index` artinya semua kolom yang diminta sudah ada di indeks, sehingga tabel asli tidak dibuka lagi.

Hasil EXPLAIN ANALYZE:

| | Sebelum | Sesudah |
|---|---|---|
| Perkiraan cost (optimizer) | 57,4 | 93,4 |
| Cost per lookup pembayaran | 0,251 (id_pesanan) | 0,926 (idx_pembayaran_covering) |
| Waktu aktual | 0,295 ms | 0,133 ms |

Perkiraan cost naik, tetapi waktu aktual turun. Optimizer menilai lookup lewat `idx_pembayaran_covering` lebih mahal karena indeksnya lebih lebar, dan itulah sebabnya optimizer tidak memilihnya tanpa `FORCE INDEX`. Angka cost di EXPLAIN hanya perkiraan, jadi perlu dicek dengan waktu aktual.

## 6. Waktu aktual

Diukur dengan `EXPLAIN ANALYZE`, setiap variasi 15 kali, diambil median (`evidence/explain-after/perbandingan-waktu.txt`).

| No | Variasi | Median (ms) | Indeks yang dipakai |
|---|---|---|---|
| 1 | Query awal 8 kolom, indeks awal | 0,330 | status_tanggal, id_pesanan |
| 2 | 5 kolom, indeks awal | 0,331 | status_tanggal, id_pesanan |
| 3 | 5 kolom + idx_pembayaran_covering | 0,325 | status_tanggal, id_pesanan (covering tidak dipilih) |
| 4 | 5 kolom + FORCE INDEX covering pembayaran | 0,242 | status_tanggal, covering pembayaran |
| 5 | 5 kolom + kedua covering index | 0,242 | covering pesanan, id_pesanan |
| 6 | 5 kolom + kedua covering index + FORCE INDEX | 0,155 | covering pesanan, covering pembayaran |
| 7 | Query awal 8 kolom + kedua covering index | 0,327 | status_tanggal, id_pesanan |

Yang terlihat dari tabel ini:

- Mengurangi kolom saja (no 2) tidak mengubah waktu, karena MySQL tetap membaca baris tabel.
- Membuat indeks saja juga tidak cukup. Pada no 3, optimizer tidak memakai indeks baru. Pada no 7, query 8 kolom tidak bisa memakai covering index karena kolomnya tidak ada di indeks.
- Waktu turun hanya ketika kolom yang diminta pas dengan isi indeks. Dari 0,330 ms menjadi 0,155 ms, kira-kira 53% lebih cepat.

Angka ini dalam milidetik dan dipengaruhi cache serta perangkat. Pada 82 baris selisihnya tidak terasa oleh pengguna. Manfaatnya baru terasa kalau jumlah pesanan aktif jauh lebih banyak.

Di worksheet Jelita (data berbeda, 16.667 baris siap_diambil), FORCE INDEX justru lebih lambat: 0,2323 detik dibanding 0,0064 detik. Bedanya, di sana hanya pembayaran yang diberi covering index, sedangkan pesanan tetap membaca tabel. Kedua hasil sama-sama menunjukkan bahwa indeks baru tidak otomatis mempercepat query.

## 7. Biaya indeks

Dua indeks tambahan memakan ruang dan membuat INSERT serta UPDATE pada `pesanan` dan `pembayaran` sedikit lebih berat. `FORCE INDEX` juga mengikat query ke nama indeks: kalau indeks itu dihapus, query error. Di tabel pembayaran, indeks `id_pesanan` sebenarnya sudah tercakup oleh `idx_pembayaran_covering`. Indeks lama itu bisa dihapus supaya optimizer memilih covering index tanpa paksaan, tetapi di sini tetap dipertahankan agar struktur sama dengan Modul 15.

## 8. Transaksi

`mysql/transaction/transaction-test.sql`, hasil di `evidence/transaction/hasil-transaction-test.txt`.

| Skenario | Operasi | Kondisi akhir |
|---|---|---|
| Transaksi berhasil | UPDATE pesanan 10002 menjadi `siap_diambil` + COMMIT | Tersimpan |
| Transaksi dibatalkan | UPDATE pembayaran 2 menjadi `gagal` + ROLLBACK | Kembali `lunas` |
| Beberapa operasi | UPDATE pembayaran 10003 menjadi `lunas` dan pesanan 10003 menjadi `diproses` + COMMIT | Keduanya tersimpan |
| Transaksi dengan kesalahan | INSERT pesanan 10004, lalu INSERT detail dengan `id_layanan = 99` (gagal FK) + ROLLBACK | Pesanan 10004 tidak ada |

Pada skenario terakhir, setelah INSERT detail gagal, pesanan 10004 masih terlihat di dalam transaksi. MySQL hanya membatalkan perintah yang gagal, bukan seluruh transaksi. Kalau aplikasi langsung COMMIT tanpa memeriksa error, pesanan tanpa detail akan tersimpan. Karena itu aplikasi harus memanggil ROLLBACK saat ada error.

## 9. Evaluasi DBMS tambahan (CockroachDB)

Dasar evaluasi: hasil migrasi Modul 13. 3 pesanan, 4 detail, dan 3 pembayaran berhasil dipindah ke `db_laundry_crdb`, dengan jumlah baris, total biaya Rp100.000, dan total berat 10 kg sama di kedua DBMS.

Uji transaksi yang sama juga dijalankan di CockroachDB (`cockroachdb/transaction/transaction-test-crdb.sql`). COMMIT dan ROLLBACK berperilaku sama. Bedanya ada di skenario kesalahan. CockroachDB langsung menandai seluruh transaksi gagal (`current transaction is aborted`), dan perintah berikutnya ditolak sampai ROLLBACK. Transaksi setengah jadi tidak bisa ikut ter-COMMIT.

| Aspek | Hasil analisis |
|---|---|
| Workload yang ditangani | Transaksi laundry yang sering ditulis: pesanan, detail_pesanan, pembayaran |
| Keunggulan | SQL dan transaksi ACID tetap ada, ditambah skalabilitas horizontal dan replikasi otomatis. Transaksi yang gagal dibatalkan utuh. |
| Keterbatasan | Butuh RAM dan CPU lebih besar. ENUM harus diganti CHECK. Foreign Key ke `pengguna` dan `layanan` tidak bisa dipasang. Primary key berurutan (IDENTITY) kurang optimal dibanding UUID. Aplikasi memegang dua koneksi. |
| Data yang tetap di MySQL | `pengguna` dan `layanan` |
| Alasan pembagian | `pengguna` dan `layanan` jarang berubah dan lebih sering dibaca, sehingga cukup di MySQL. Transaksi harian yang terus bertambah dan butuh konsistensi ditempatkan di CockroachDB. |
