USE db_laundry;

SELECT id_pesanan, id_pelanggan, tanggal_pesanan, tanggal_diambil, total_berat_kg,
       total_biaya, status_pesanan, estimasi_selesai
FROM pesanan
ORDER BY id_pesanan;

SELECT id_detail, id_pesanan, id_layanan, berat_kg, subtotal
FROM detail_pesanan
ORDER BY id_detail;

SELECT id_pembayaran, id_pesanan, metode_pembayaran, status_pembayaran,
       bukti_transfer, tanggal_bayar
FROM pembayaran
ORDER BY id_pembayaran;
