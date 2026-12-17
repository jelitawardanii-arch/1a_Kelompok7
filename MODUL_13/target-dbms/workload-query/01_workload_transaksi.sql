USE db_laundry_crdb;

BEGIN;

UPDATE pembayaran
SET status_pembayaran = 'lunas',
    tanggal_bayar = current_timestamp()
WHERE id_pesanan = 10003;

UPDATE pesanan
SET status_pesanan = 'diproses'
WHERE id_pesanan = 10003;

COMMIT;

SELECT p.id_pesanan, p.status_pesanan, d.id_layanan, d.berat_kg, p.total_biaya,
       b.metode_pembayaran, b.status_pembayaran
FROM pesanan p
JOIN detail_pesanan d ON p.id_pesanan = d.id_pesanan
JOIN pembayaran b ON p.id_pesanan = b.id_pesanan
WHERE p.id_pesanan = 10003;
