USE sistem_laundry;

SELECT VERSION() AS versi_mysql;
SHOW TABLES;

SELECT 'pesanan' AS tabel_sumber, COUNT(*) AS jumlah_baris FROM pesanan
UNION ALL
SELECT 'rincian_layanan', COUNT(*) FROM rincian_layanan
UNION ALL
SELECT 'pesanan_bahan', COUNT(*) FROM pesanan_bahan;

SELECT
    COUNT(*) AS total_pesanan,
    SUM(r.total_biaya) AS total_omzet,
    (SELECT SUM(takaran_ml) FROM pesanan_bahan) AS total_takaran_ml
FROM pesanan p
JOIN rincian_layanan r ON r.id_pesanan = p.id_pesanan;
