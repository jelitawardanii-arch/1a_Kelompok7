USE db_laundry_crdb;

INSERT INTO pesanan (id_pesanan, id_pelanggan, tanggal_pesanan, total_berat_kg, total_biaya,
status_pesanan, estimasi_selesai) VALUES
(10001, 100001, '2026-12-01 08:30:00', 5.00, 34000.00, 'selesai', '2026-12-02 17:00:00'),
(10002, 100002, '2026-12-02 10:15:00', 3.00, 36000.00, 'diproses', '2026-12-02 16:15:00'),
(10003, 100001, '2026-12-02 14:00:00', 2.00, 30000.00, 'baru', '2026-12-04 14:00:00');

INSERT INTO detail_pesanan (id_detail, id_pesanan, id_layanan, berat_kg, subtotal) VALUES
(1, 10001, 1, 3.00, 18000.00),
(2, 10001, 2, 2.00, 16000.00),
(3, 10002, 4, 3.00, 36000.00),
(4, 10003, 5, 2.00, 30000.00);

INSERT INTO pembayaran (id_pembayaran, id_pesanan, metode_pembayaran, status_pembayaran,
bukti_transfer, tanggal_bayar) VALUES
(1, 10001, 'tunai', 'lunas', NULL, '2026-12-01 08:35:00'),
(2, 10002, 'qris', 'lunas', 'qris_10002.jpg', '2026-12-02 10:20:00'),
(3, 10003, 'transfer_bank', 'menunggu_verifikasi', 'tf_10003.jpg', '2026-12-02 14:10:00');

SELECT setval('pesanan_id_pesanan_seq', 10003);
SELECT setval('detail_pesanan_id_detail_seq', 4);
SELECT setval('pembayaran_id_pembayaran_seq', 3);
