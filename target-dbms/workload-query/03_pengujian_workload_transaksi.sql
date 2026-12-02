USE si_laundry_transaksi;

SHOW transaction_isolation;

BEGIN;
INSERT INTO transaksi_pesanan (
    id_pesanan_mysql, kode_nota, nama_pesanan, tanggal_pesanan, status_cucian, id_admin_mysql, kode_outlet
) VALUES (
    9, 'LND-009', 'Cuci Selimut Tebal (Fajar Nugroho)', '2026-12-02', 'Diterima', 1, 'Madiun-Pusat'
);
INSERT INTO transaksi_rincian (id_pesanan, berat_kg, jumlah_potong, durasi_jam, total_biaya)
SELECT id_pesanan, 6.00, 4, 24, 60000.00
FROM transaksi_pesanan
WHERE kode_nota = 'LND-009';
INSERT INTO transaksi_bahan (id_pesanan, id_bahan_mysql, nama_bahan, takaran_ml)
SELECT id_pesanan, 1, 'Deterjen Cair Ultra Clean', 80.00
FROM transaksi_pesanan
WHERE kode_nota = 'LND-009';
COMMIT;

SELECT
    p.kode_nota,
    p.kode_outlet,
    p.status_cucian,
    r.total_biaya,
    b.nama_bahan,
    b.takaran_ml
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan
JOIN transaksi_bahan AS b ON b.id_pesanan = p.id_pesanan
WHERE p.kode_nota = 'LND-009';

BEGIN;
UPDATE transaksi_pesanan
SET status_cucian = 'Selesai'
WHERE kode_nota = 'LND-009';
UPDATE transaksi_rincian
SET total_biaya = 999999.00
WHERE id_pesanan = (SELECT id_pesanan FROM transaksi_pesanan WHERE kode_nota = 'LND-009');
ROLLBACK;

SELECT
    p.kode_nota,
    p.status_cucian,
    r.total_biaya
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan
WHERE p.kode_nota = 'LND-009';

DELETE FROM transaksi_pesanan
WHERE kode_nota = 'LND-009';

SELECT
    p.kode_outlet,
    p.status_cucian,
    COUNT(*) AS jumlah_pesanan,
    SUM(r.total_biaya) AS total_omzet
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan
GROUP BY p.kode_outlet, p.status_cucian
ORDER BY p.kode_outlet, p.status_cucian;

EXPLAIN ANALYZE
SELECT
    kode_nota,
    nama_pesanan,
    tanggal_pesanan
FROM transaksi_pesanan
WHERE kode_outlet = 'Madiun-Timur'
  AND status_cucian = 'Dicuci'
  AND tanggal_pesanan >= '2026-11-10';

SELECT
    COUNT(*) AS total_pesanan,
    SUM(r.total_biaya) AS total_omzet,
    (SELECT SUM(takaran_ml) FROM transaksi_bahan) AS total_takaran_ml
FROM transaksi_pesanan AS p
JOIN transaksi_rincian AS r ON r.id_pesanan = p.id_pesanan;
