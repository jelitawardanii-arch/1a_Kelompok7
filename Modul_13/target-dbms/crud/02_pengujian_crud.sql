USE si_laundry_transaksi;

INSERT INTO transaksi_pesanan (
    id_pesanan_mysql, kode_nota, nama_pesanan, tanggal_pesanan, status_cucian, id_admin_mysql, kode_outlet
) VALUES (
    8, 'LND-008', 'Paket Cuci Express Outlet Timur (Rina Kartika)', '2026-12-01', 'Diterima', 2, 'Madiun-Timur'
);

INSERT INTO transaksi_rincian (id_pesanan, berat_kg, jumlah_potong, durasi_jam, total_biaya)
SELECT id_pesanan, 4.50, 15, 6, 45000.00
FROM transaksi_pesanan
WHERE kode_nota = 'LND-008';

INSERT INTO transaksi_bahan (id_pesanan, id_bahan_mysql, nama_bahan, takaran_ml)
SELECT id_pesanan, 2, 'Deterjen Hipoalergenik Baby & Sensitive', 55.00
FROM transaksi_pesanan
WHERE kode_nota = 'LND-008';

SELECT
    p.kode_nota,
    p.nama_pesanan,
    p.status_cucian,
    p.kode_outlet,
    r.berat_kg,
    r.total_biaya,
    b.nama_bahan,
    b.takaran_ml
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan
JOIN transaksi_bahan AS b ON b.id_pesanan = p.id_pesanan
WHERE p.kode_nota = 'LND-008';

UPDATE transaksi_pesanan
SET status_cucian = 'Dicuci'
WHERE kode_nota = 'LND-008';

UPDATE transaksi_rincian
SET total_biaya = 52000.00
WHERE id_pesanan = (SELECT id_pesanan FROM transaksi_pesanan WHERE kode_nota = 'LND-008');

SELECT
    p.kode_nota,
    p.status_cucian,
    r.total_biaya
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan
WHERE p.kode_nota = 'LND-008';

DELETE FROM transaksi_pesanan
WHERE kode_nota = 'LND-008';

SELECT 'transaksi_pesanan' AS tabel, COUNT(*) AS jumlah_baris FROM transaksi_pesanan
UNION ALL
SELECT 'transaksi_rincian', COUNT(*) FROM transaksi_rincian
UNION ALL
SELECT 'transaksi_bahan', COUNT(*) FROM transaksi_bahan;
