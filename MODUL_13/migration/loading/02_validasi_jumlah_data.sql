USE db_laundry_crdb;

SELECT
    (SELECT COUNT(*) FROM pesanan) AS jml_pesanan,
    (SELECT COUNT(*) FROM detail_pesanan) AS jml_detail,
    (SELECT COUNT(*) FROM pembayaran) AS jml_pembayaran;

SELECT SUM(total_biaya) AS total_biaya, SUM(total_berat_kg) AS total_berat_kg
FROM pesanan;

SELECT p.id_pesanan, SUM(d.subtotal) AS jumlah_subtotal, p.total_biaya
FROM pesanan p
JOIN detail_pesanan d ON d.id_pesanan = p.id_pesanan
GROUP BY p.id_pesanan, p.total_biaya
ORDER BY p.id_pesanan;
