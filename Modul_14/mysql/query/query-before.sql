USE db_laundry;

SELECT
    p.id_pesanan,
    p.id_pelanggan,
    p.tanggal_pesanan,
    p.total_berat_kg,
    p.total_biaya,
    p.status_pesanan,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil';

EXPLAIN
SELECT
    p.id_pesanan,
    p.id_pelanggan,
    p.tanggal_pesanan,
    p.total_berat_kg,
    p.total_biaya,
    p.status_pesanan,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil';

EXPLAIN ANALYZE
SELECT
    p.id_pesanan,
    p.id_pelanggan,
    p.tanggal_pesanan,
    p.total_berat_kg,
    p.total_biaya,
    p.status_pesanan,
    b.metode_pembayaran,
    b.status_pembayaran
FROM pesanan p
JOIN pembayaran b
    ON p.id_pesanan = b.id_pesanan
WHERE p.status_pesanan = 'siap_diambil';
