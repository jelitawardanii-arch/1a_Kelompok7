SELECT VERSION();
SELECT @@version_comment;
SHOW DATABASES;
SHOW ENGINES;
SHOW VARIABLES LIKE 'character_set_server';
SHOW VARIABLES LIKE 'collation_server';
SHOW VARIABLES LIKE 'autocommit';
SHOW VARIABLES LIKE 'transaction_isolation';

SELECT
    JSON_VALID('{"layanan":"Cuci Setrika"}') AS json_valid,
    JSON_EXTRACT('{"layanan":"Cuci Setrika"}', '$.layanan') AS layanan;

SELECT NOW();

CREATE DATABASE db_laundry DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE db_laundry;

SELECT DATABASE(), @@character_set_database, @@collation_database;

USE db_laundry;

CREATE TABLE pengguna (
  id_pengguna int(11) NOT NULL AUTO_INCREMENT,
  nama_lengkap varchar(100) NOT NULL,
  email varchar(100) NOT NULL,
  password varchar(255) NOT NULL,
  alamat text NOT NULL,
  deskripsi text DEFAULT NULL,
  role enum('admin','pelanggan') NOT NULL DEFAULT 'pelanggan',
  PRIMARY KEY (id_pengguna)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE layanan (
  id_layanan int(11) NOT NULL AUTO_INCREMENT,
  nama_layanan varchar(100) NOT NULL,
  deskripsi text DEFAULT NULL,
  harga_per_kg decimal(10,2) NOT NULL,
  PRIMARY KEY (id_layanan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pesanan (
  id_pesanan int(11) NOT NULL AUTO_INCREMENT,
  id_pelanggan int(11) NOT NULL,
  tanggal_pesanan datetime DEFAULT current_timestamp(),
  tanggal_diambil datetime DEFAULT NULL,
  total_berat_kg decimal(5,2) NOT NULL DEFAULT 0.00,
  total_biaya decimal(12,2) NOT NULL DEFAULT 0.00,
  status_pesanan enum('baru','diproses','siap_diambil','dalam_pengantaran','selesai','dibatalkan') NOT NULL DEFAULT 'baru',
  estimasi_selesai datetime DEFAULT NULL,
  PRIMARY KEY (id_pesanan),
  KEY id_pelanggan (id_pelanggan),
  KEY idx_pesanan_tanggal (tanggal_pesanan),
  KEY idx_pesanan_status_tanggal (status_pesanan, tanggal_pesanan),
  CONSTRAINT pesanan_ibfk_1 FOREIGN KEY (id_pelanggan) REFERENCES pengguna (id_pengguna) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE detail_pesanan (
  id_detail int(11) NOT NULL AUTO_INCREMENT,
  id_pesanan int(11) NOT NULL,
  id_layanan int(11) NOT NULL,
  berat_kg decimal(5,2) NOT NULL,
  subtotal decimal(10,2) NOT NULL,
  PRIMARY KEY (id_detail),
  KEY id_pesanan (id_pesanan),
  KEY id_layanan (id_layanan),
  CONSTRAINT detail_pesanan_ibfk_1 FOREIGN KEY (id_pesanan) REFERENCES pesanan (id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT detail_pesanan_ibfk_2 FOREIGN KEY (id_layanan) REFERENCES layanan (id_layanan) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE pembayaran (
  id_pembayaran int(11) NOT NULL AUTO_INCREMENT,
  id_pesanan int(11) NOT NULL,
  metode_pembayaran enum('tunai','transfer_bank','qris') NOT NULL,
  status_pembayaran enum('pending','menunggu_verifikasi','lunas','gagal') NOT NULL DEFAULT 'pending',
  bukti_transfer varchar(255) DEFAULT NULL,
  tanggal_bayar datetime DEFAULT NULL,
  PRIMARY KEY (id_pembayaran),
  KEY id_pesanan (id_pesanan),
  CONSTRAINT pembayaran_ibfk_1 FOREIGN KEY (id_pesanan) REFERENCES pesanan (id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE layanan_spesifikasi (
  id_layanan int(11) NOT NULL,
  jenis_layanan varchar(20) NOT NULL,
  spesifikasi json NOT NULL,
  PRIMARY KEY (id_layanan),
  CONSTRAINT chk_jenis_layanan CHECK (jenis_layanan IN ('Kiloan','Setrika','Ekspres','BarangBesar')),
  CONSTRAINT layanan_spesifikasi_ibfk_1 FOREIGN KEY (id_layanan) REFERENCES layanan (id_layanan) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

SHOW TABLES;
DESCRIBE layanan;
DESCRIBE layanan_spesifikasi;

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
