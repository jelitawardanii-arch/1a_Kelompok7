USE db_laundry_crdb;

INSERT INTO pesanan (id_pelanggan, total_berat_kg, total_biaya, status_pesanan, estimasi_selesai)
VALUES (100002, 4.00, 32000.00, 'baru', '2026-12-05 15:00:00')
RETURNING id_pesanan, id_pelanggan, total_biaya, status_pesanan;

SELECT id_pesanan, id_pelanggan, total_berat_kg, total_biaya, status_pesanan
FROM pesanan
WHERE status_pesanan IN ('baru', 'diproses')
ORDER BY id_pesanan ASC;

UPDATE pesanan
SET status_pesanan = 'siap_diambil'
WHERE id_pesanan = 10002
RETURNING id_pesanan, status_pesanan;

DELETE FROM pesanan
WHERE id_pesanan = 10004
RETURNING id_pesanan;
