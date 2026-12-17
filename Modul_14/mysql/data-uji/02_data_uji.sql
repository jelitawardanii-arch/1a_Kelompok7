USE db_laundry;

SET SESSION cte_max_recursion_depth = 200000;

INSERT INTO pengguna (id_pengguna, nama_lengkap, email, password, alamat, deskripsi, role)
VALUES (1, 'Admin Laundry', 'admin@laundry.test', 'contoh_hash', 'Jl. Pahlawan No. 1, Madiun', 'Akun admin kasir', 'admin');

INSERT INTO pengguna (id_pengguna, nama_lengkap, email, password, alamat, deskripsi, role)
WITH RECURSIVE s (n) AS (
    SELECT 2
    UNION ALL
    SELECT n + 1 FROM s WHERE n < 100000
)
SELECT n,
       CONCAT('Pelanggan ', LPAD(n, 6, '0')),
       CONCAT('pelanggan', n, '@laundry.test'),
       'contoh_hash',
       CONCAT('Jl. ', ELT(1 + n % 5, 'Diponegoro', 'Pahlawan', 'Ahmad Yani', 'Cokroaminoto', 'Salak'), ' No. ', 1 + n % 120, ', Madiun'),
       NULL,
       'pelanggan'
FROM s;

INSERT INTO pesanan (id_pesanan, id_pelanggan, tanggal_pesanan, tanggal_diambil, total_berat_kg, total_biaya, status_pesanan, estimasi_selesai)
WITH RECURSIVE s (n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM s WHERE n < 10000
)
SELECT n,
       2 + (n * 37) % 99999,
       t,
       CASE WHEN st = 'selesai' THEN t + INTERVAL 2 DAY END,
       0,
       0,
       st,
       t + INTERVAL 2 DAY
FROM (
    SELECT n,
           TIMESTAMP '2026-01-01 07:00:00' + INTERVAL (n % 329) DAY + INTERVAL (n % 12) HOUR AS t,
           CASE
               WHEN n % 329 >= 318 THEN ELT(1 + n % 4, 'baru', 'diproses', 'siap_diambil', 'dalam_pengantaran')
               WHEN n % 20 = 0 THEN 'dibatalkan'
               ELSE 'selesai'
           END AS st
    FROM s
) x;

INSERT INTO detail_pesanan (id_pesanan, id_layanan, berat_kg, subtotal)
SELECT b.id_pesanan, l.id_layanan, b.berat, b.berat * l.harga_per_kg
FROM (
    SELECT id_pesanan, 1 AS urut, 1 + id_pesanan % 5 AS lay, 2.00 + (id_pesanan % 9) * 0.5 AS berat
    FROM pesanan WHERE id_pesanan <= 10000
    UNION ALL
    SELECT id_pesanan, 2, 1 + (id_pesanan + 2) % 5, 1.00 + id_pesanan % 4
    FROM pesanan WHERE id_pesanan <= 10000 AND id_pesanan % 3 = 0
) b
JOIN layanan l ON l.id_layanan = b.lay
ORDER BY b.id_pesanan, b.urut;

UPDATE pesanan p
JOIN (
    SELECT id_pesanan, SUM(berat_kg) AS berat, SUM(subtotal) AS biaya
    FROM detail_pesanan
    WHERE id_pesanan <= 10000
    GROUP BY id_pesanan
) d ON d.id_pesanan = p.id_pesanan
SET p.total_berat_kg = d.berat,
    p.total_biaya = d.biaya;

INSERT INTO pembayaran (id_pesanan, metode_pembayaran, status_pembayaran, bukti_transfer, tanggal_bayar)
SELECT id_pesanan,
       ELT(1 + id_pesanan % 3, 'tunai', 'transfer_bank', 'qris'),
       CASE
           WHEN status_pesanan IN ('selesai', 'siap_diambil', 'dalam_pengantaran') THEN 'lunas'
           WHEN id_pesanan % 3 = 0 THEN 'pending'
           ELSE 'menunggu_verifikasi'
       END,
       CASE WHEN id_pesanan % 3 = 1 THEN CONCAT('bukti/trf_', id_pesanan, '.jpg') END,
       CASE WHEN status_pesanan IN ('selesai', 'siap_diambil', 'dalam_pengantaran') THEN tanggal_pesanan + INTERVAL 1 HOUR END
FROM pesanan
WHERE id_pesanan <= 10000 AND status_pesanan <> 'dibatalkan'
ORDER BY id_pesanan;

ANALYZE TABLE pengguna, layanan, pesanan, detail_pesanan, pembayaran;

SELECT
    (SELECT COUNT(*) FROM pengguna) AS jml_pengguna,
    (SELECT COUNT(*) FROM pesanan) AS jml_pesanan,
    (SELECT COUNT(*) FROM detail_pesanan) AS jml_detail,
    (SELECT COUNT(*) FROM pembayaran) AS jml_pembayaran;

SELECT status_pesanan, COUNT(*) AS jumlah
FROM pesanan
GROUP BY status_pesanan
ORDER BY jumlah DESC;
