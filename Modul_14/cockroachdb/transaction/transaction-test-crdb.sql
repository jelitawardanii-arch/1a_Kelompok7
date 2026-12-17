USE db_laundry_crdb;

BEGIN;

UPDATE pesanan
SET status_pesanan = 'siap_diambil'
WHERE id_pesanan = 10002;

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10002;

COMMIT;

SELECT id_pesanan, status_pesanan FROM pesanan WHERE id_pesanan = 10002;

BEGIN;

UPDATE pembayaran
SET status_pembayaran = 'gagal'
WHERE id_pembayaran = 2;

SELECT id_pembayaran, status_pembayaran FROM pembayaran WHERE id_pembayaran = 2;

ROLLBACK;

SELECT id_pembayaran, status_pembayaran FROM pembayaran WHERE id_pembayaran = 2;

BEGIN;

INSERT INTO pesanan (id_pesanan, id_pelanggan, tanggal_pesanan, total_berat_kg, total_biaya, status_pesanan, estimasi_selesai)
VALUES (10004, 100002, '2026-12-03 15:00:00', 4.00, 32000.00, 'baru', '2026-12-05 15:00:00');

INSERT INTO pembayaran (id_pesanan, metode_pembayaran, status_pembayaran)
VALUES (10004, 'dompet_digital', 'pending');

SELECT id_pesanan FROM pesanan WHERE id_pesanan = 10004;

ROLLBACK;

SELECT COUNT(*) AS pesanan_10004 FROM pesanan WHERE id_pesanan = 10004;
