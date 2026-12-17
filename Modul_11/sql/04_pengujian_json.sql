USE db_laundry;

SELECT
    l.nama_layanan,
    JSON_EXTRACT(s.spesifikasi, '$.durasi_jam') AS durasi_jam,
    JSON_EXTRACT(s.spesifikasi, '$.proses[0]') AS proses_pertama
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan;

SELECT
    l.nama_layanan,
    JSON_UNQUOTE(JSON_EXTRACT(s.spesifikasi, '$.deterjen')) AS deterjen,
    s.spesifikasi->>'$.jenis_setrika' AS jenis_setrika,
    s.spesifikasi->>'$.syarat' AS syarat
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan;

UPDATE layanan_spesifikasi
SET spesifikasi = JSON_SET(spesifikasi, '$.durasi_jam', 4)
WHERE id_layanan = 4;

SELECT id_layanan, spesifikasi->>'$.durasi_jam' AS durasi_jam
FROM layanan_spesifikasi
WHERE id_layanan = 4;

UPDATE layanan_spesifikasi
SET spesifikasi = JSON_SET(spesifikasi, '$.antar_jemput', true)
WHERE id_layanan = 1;

SELECT id_layanan, spesifikasi
FROM layanan_spesifikasi
WHERE id_layanan = 1;

UPDATE layanan_spesifikasi
SET spesifikasi = JSON_REMOVE(spesifikasi, '$.antar_jemput')
WHERE id_layanan = 1;

SELECT id_layanan, jenis_layanan, spesifikasi
FROM layanan_spesifikasi;

SELECT
    l.nama_layanan,
    l.harga_per_kg,
    s.spesifikasi->>'$.durasi_jam' AS durasi_jam
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE CAST(JSON_EXTRACT(s.spesifikasi, '$.durasi_jam') AS UNSIGNED) <= 24;

SELECT l.nama_layanan, l.harga_per_kg
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE JSON_CONTAINS(s.spesifikasi->'$.proses', '"Setrika"');

SELECT l.nama_layanan, s.spesifikasi->'$.jenis_item' AS jenis_item
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE JSON_CONTAINS(s.spesifikasi->'$.jenis_item', '"Selimut"');

SELECT l.nama_layanan, l.harga_per_kg
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE s.spesifikasi->'$.prioritas' = CAST('true' AS JSON);

SELECT JSON_OBJECT(
    'id_pesanan', id_pesanan,
    'status', status_pesanan,
    'total_biaya', total_biaya
) AS pesanan_json
FROM pesanan;

SELECT JSON_ARRAY('MySQL', 'CockroachDB', 'MongoDB') AS daftar_dbms;

SELECT JSON_VALID('{"jenis_layanan":"Kiloan","durasi_jam":48}') AS json_valid;

SELECT JSON_VALID('{jenis_layanan:Kiloan}') AS json_tidak_valid;

SELECT
    l.nama_layanan,
    JSON_LENGTH(s.spesifikasi) AS jumlah_atribut,
    JSON_KEYS(s.spesifikasi) AS daftar_atribut
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan;

SELECT l.id_layanan, l.nama_layanan, l.harga_per_kg, s.spesifikasi
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE s.jenis_layanan = 'Kiloan';

SELECT l.id_layanan, l.nama_layanan, l.harga_per_kg, s.spesifikasi
FROM layanan l
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
WHERE s.jenis_layanan = 'BarangBesar';

SELECT
    d.id_pesanan,
    l.nama_layanan,
    s.jenis_layanan,
    d.berat_kg,
    l.harga_per_kg,
    d.berat_kg * l.harga_per_kg AS hitung_subtotal,
    d.subtotal,
    s.spesifikasi->>'$.durasi_jam' AS durasi_jam,
    p.status_pesanan
FROM detail_pesanan d
JOIN pesanan p ON p.id_pesanan = d.id_pesanan
JOIN layanan l ON l.id_layanan = d.id_layanan
JOIN layanan_spesifikasi s ON s.id_layanan = l.id_layanan
ORDER BY d.id_detail;

START TRANSACTION;
UPDATE layanan
SET harga_per_kg = harga_per_kg + 2000
WHERE id_layanan IN (SELECT id_layanan FROM layanan_spesifikasi WHERE jenis_layanan = 'Kiloan');
DELETE FROM layanan_spesifikasi WHERE jenis_layanan = 'Setrika';
SELECT id_layanan, nama_layanan, harga_per_kg FROM layanan WHERE id_layanan IN (1, 2, 3);
SELECT COUNT(*) AS jumlah_spesifikasi FROM layanan_spesifikasi;
ROLLBACK;
SELECT id_layanan, nama_layanan, harga_per_kg FROM layanan WHERE id_layanan IN (1, 2, 3);
SELECT COUNT(*) AS jumlah_spesifikasi FROM layanan_spesifikasi;
