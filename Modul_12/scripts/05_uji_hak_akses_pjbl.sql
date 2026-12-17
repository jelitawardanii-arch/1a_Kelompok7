USE db_laundry_crdb;

SET ROLE pelanggan_public;
SELECT current_user;
SELECT id_pesanan, status_pesanan, total_biaya FROM pesanan ORDER BY id_pesanan;
UPDATE pesanan SET status_pesanan = 'selesai' WHERE id_pesanan = 10003;
RESET ROLE;
SET ROLE kasir_laundry;
SELECT current_user;
UPDATE pesanan SET status_pesanan = 'siap_diambil' WHERE id_pesanan = 10002;
DELETE FROM pesanan WHERE id_pesanan = 10002;
RESET ROLE;
