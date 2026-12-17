USE db_laundry;

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10002;

START TRANSACTION;

UPDATE pesanan
SET status_pesanan = 'siap_diambil'
WHERE id_pesanan = 10002;

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10002;

COMMIT;

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10002;

SELECT id_pembayaran, id_pesanan, status_pembayaran FROM pembayaran WHERE id_pembayaran = 2;

START TRANSACTION;

UPDATE pembayaran
SET status_pembayaran = 'gagal'
WHERE id_pembayaran = 2;

SELECT id_pembayaran, id_pesanan, status_pembayaran FROM pembayaran WHERE id_pembayaran = 2;

ROLLBACK;

SELECT id_pembayaran, id_pesanan, status_pembayaran FROM pembayaran WHERE id_pembayaran = 2;

SELECT p.id_pesanan, p.status_pesanan, b.status_pembayaran, b.tanggal_bayar
FROM pesanan p
JOIN pembayaran b ON b.id_pesanan = p.id_pesanan
WHERE p.id_pesanan = 10003;

START TRANSACTION;

UPDATE pembayaran
SET status_pembayaran = 'lunas',
    tanggal_bayar = '2026-12-03 09:00:00'
WHERE id_pesanan = 10003;

UPDATE pesanan
SET status_pesanan = 'diproses'
WHERE id_pesanan = 10003;

COMMIT;

SELECT p.id_pesanan, p.status_pesanan, b.status_pembayaran, b.tanggal_bayar
FROM pesanan p
JOIN pembayaran b ON b.id_pesanan = p.id_pesanan
WHERE p.id_pesanan = 10003;

START TRANSACTION;

INSERT INTO pesanan (id_pesanan, id_pelanggan, tanggal_pesanan, total_berat_kg, total_biaya, status_pesanan, estimasi_selesai)
VALUES (10004, 100002, '2026-12-03 15:00:00', 4.00, 32000.00, 'baru', '2026-12-05 15:00:00');

INSERT INTO detail_pesanan (id_pesanan, id_layanan, berat_kg, subtotal)
VALUES (10004, 99, 4.00, 32000.00);

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10004;

ROLLBACK;

SELECT COUNT(*) AS pesanan_10004 FROM pesanan WHERE id_pesanan = 10004;
