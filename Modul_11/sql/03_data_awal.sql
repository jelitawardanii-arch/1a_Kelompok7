USE db_laundry;

INSERT INTO layanan (id_layanan, nama_layanan, deskripsi, harga_per_kg) VALUES
(1, 'Cuci Kering & Lipat', 'Pencucian standar dengan deterjen premium dan dilipat rapi', 6000.00),
(2, 'Cuci Setrika', 'Pencucian bersih, dikeringkan, dan disetrika uap licin', 8000.00),
(3, 'Setrika Saja', 'Hanya jasa setrika pakaian bersih dari rumah', 5000.00),
(4, 'Cuci Kilat Express', 'Layanan kilat selesai dalam 6 jam prioritas', 12000.00),
(5, 'Cuci Karpet / Selimut', 'Pencucian khusus barang besar dan tebal', 15000.00);

INSERT INTO pengguna (id_pengguna, nama_lengkap, email, password, alamat, deskripsi, role) VALUES
(100001, 'Pelanggan 100001', 'pelanggan100001@contoh.test', 'contoh_hash', 'Madiun', NULL, 'pelanggan'),
(100002, 'Pelanggan 100002', 'pelanggan100002@contoh.test', 'contoh_hash', 'Madiun', NULL, 'pelanggan');

INSERT INTO pesanan (id_pesanan, id_pelanggan, tanggal_pesanan, total_berat_kg, total_biaya, status_pesanan, estimasi_selesai) VALUES
(10001, 100001, '2026-12-01 08:30:00', 5.00, 34000.00, 'selesai', '2026-12-02 17:00:00'),
(10002, 100002, '2026-12-02 10:15:00', 3.00, 36000.00, 'diproses', '2026-12-02 16:15:00'),
(10003, 100001, '2026-12-02 14:00:00', 2.00, 30000.00, 'baru', '2026-12-04 14:00:00');

INSERT INTO detail_pesanan (id_detail, id_pesanan, id_layanan, berat_kg, subtotal) VALUES
(1, 10001, 1, 3.00, 18000.00),
(2, 10001, 2, 2.00, 16000.00),
(3, 10002, 4, 3.00, 36000.00),
(4, 10003, 5, 2.00, 30000.00);

INSERT INTO pembayaran (id_pembayaran, id_pesanan, metode_pembayaran, status_pembayaran, bukti_transfer, tanggal_bayar) VALUES
(1, 10001, 'tunai', 'lunas', NULL, '2026-12-01 08:35:00'),
(2, 10002, 'qris', 'lunas', 'qris_10002.jpg', '2026-12-02 10:20:00'),
(3, 10003, 'transfer_bank', 'menunggu_verifikasi', 'tf_10003.jpg', '2026-12-02 14:10:00');

INSERT INTO layanan_spesifikasi (id_layanan, jenis_layanan, spesifikasi) VALUES
(1, 'Kiloan', '{"berat_min_kg": 3, "durasi_jam": 48, "proses": ["Cuci", "Kering", "Lipat"], "deterjen": "Premium"}'),
(2, 'Kiloan', '{"berat_min_kg": 3, "durasi_jam": 48, "proses": ["Cuci", "Kering", "Setrika"], "jenis_setrika": "Uap"}'),
(3, 'Setrika', '{"durasi_jam": 24, "proses": ["Setrika", "Lipat"], "syarat": "Pakaian sudah bersih"}'),
(4, 'Ekspres', '{"berat_min_kg": 2, "durasi_jam": 6, "proses": ["Cuci", "Kering", "Lipat"], "prioritas": true}'),
(5, 'BarangBesar', '{"durasi_jam": 72, "jenis_item": ["Karpet", "Selimut", "Bedcover"], "mesin": "Kapasitas Besar"}');

SELECT id_layanan, nama_layanan, harga_per_kg FROM layanan;
SELECT id_pesanan, id_pelanggan, total_berat_kg, total_biaya, status_pesanan FROM pesanan;
SELECT * FROM layanan_spesifikasi;
