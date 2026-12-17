USE db_laundry;

SELECT
    p.id_pesanan,
    p.tanggal_pesanan,
    p.total_biaya,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b FORCE INDEX (idx_pembayaran_covering)
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil'
ORDER BY p.tanggal_pesanan;

EXPLAIN
SELECT
    p.id_pesanan,
    p.tanggal_pesanan,
    p.total_biaya,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b FORCE INDEX (idx_pembayaran_covering)
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil'
ORDER BY p.tanggal_pesanan;

EXPLAIN ANALYZE
SELECT
    p.id_pesanan,
    p.tanggal_pesanan,
    p.total_biaya,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b FORCE INDEX (idx_pembayaran_covering)
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil'
ORDER BY p.tanggal_pesanan;
