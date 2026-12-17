USE si_laundry_transaksi;

INSERT INTO transaksi_pesanan (id_pesanan, id_pesanan_mysql, kode_nota, nama_pesanan, tanggal_pesanan, status_cucian, id_admin_mysql, kode_outlet) VALUES
    ('83037158-40f7-564d-9c04-1510cac621e6', 1, 'LND-001', 'Paket Cuci Komplit Reguler (Budi Santoso)', '2026-11-09', 'Siap Diambil', 1, 'Madiun-Pusat'),
    ('1883bed9-e19b-5610-858a-683059a5ee2c', 2, 'LND-002', 'Cuci Ekspres Pakaian Bayi (Siti Aminah)', '2026-11-10', 'Disetrika', 1, 'Madiun-Pusat'),
    ('e7a237e9-085b-5478-ae02-3229a04bcf77', 3, 'LND-003', 'Cuci Bedcover & Sprei King (Rizky Pratama)', '2026-11-11', 'Dicuci', 2, 'Madiun-Timur'),
    ('11b29d8e-23cb-5ce6-854f-610337519982', 4, 'LND-004', 'Cuci Kemeja Kerja & Jas (Dewi Lestari)', '2026-11-12', 'Dicuci', 2, 'Madiun-Timur'),
    ('343a9aa4-1337-5aa8-b3f7-4c6994953f3e', 5, 'LND-005', 'Cuci Pakaian Putih & Seragam (Andi Wijaya)', '2026-11-13', 'Diterima', 3, 'Madiun-Barat'),
    ('0bea57c9-66a2-5baa-b4d9-e1b604c3f873', 6, 'LND-006', 'Paket Cuci Lipat Keluarga (Nadia Putri)', '2026-11-14', 'Diterima', 3, 'Madiun-Barat'),
    ('10d7213c-e60a-5e82-b0dd-e5bd4e1842be', 7, 'LND-007', 'Cuci Handuk & Tekstil Hotel (Hendra Kusuma)', '2026-11-15', 'Diterima', 1, 'Madiun-Pusat');

INSERT INTO transaksi_rincian (id_rincian, id_pesanan, berat_kg, jumlah_potong, durasi_jam, total_biaya) VALUES
    ('a884fcbf-7ce6-5076-9b5f-b5ea0b260b2e', '83037158-40f7-564d-9c04-1510cac621e6', 5.50, 24, 24, 38500.00),
    ('49dd6e6c-ba88-513a-86cd-f966750c848e', '1883bed9-e19b-5610-858a-683059a5ee2c', 3.20, 18, 6, 32000.00),
    ('5b9a85d1-6be7-56ec-a519-daec2ca223c5', 'e7a237e9-085b-5478-ae02-3229a04bcf77', 7.00, 6, 48, 65000.00),
    ('83d4f2ff-0e96-5c70-b45e-7e7891541fa8', '11b29d8e-23cb-5ce6-854f-610337519982', 4.00, 12, 12, 48000.00),
    ('0d051ebc-617b-56cc-96d0-e352e42b7523', '343a9aa4-1337-5aa8-b3f7-4c6994953f3e', 6.00, 20, 24, 45000.00),
    ('3a93871f-78c3-56a2-a97f-147ca9bda59e', '0bea57c9-66a2-5baa-b4d9-e1b604c3f873', 8.50, 35, 24, 59500.00),
    ('9b5d7943-c2cf-5347-a3ff-1bf779d0b255', '10d7213c-e60a-5e82-b0dd-e5bd4e1842be', 10.00, 30, 36, 80000.00);

INSERT INTO transaksi_bahan (id_pesanan, id_bahan_mysql, nama_bahan, takaran_ml) VALUES
    ('83037158-40f7-564d-9c04-1510cac621e6', 1, 'Deterjen Cair Ultra Clean', 65.00),
    ('83037158-40f7-564d-9c04-1510cac621e6', 3, 'Pelembut Pakaian Floral Softener', 40.00),
    ('83037158-40f7-564d-9c04-1510cac621e6', 4, 'Parfum Laundry Sakura Luxury', 25.00),
    ('1883bed9-e19b-5610-858a-683059a5ee2c', 2, 'Deterjen Hipoalergenik Baby & Sensitive', 50.00),
    ('e7a237e9-085b-5478-ae02-3229a04bcf77', 1, 'Deterjen Cair Ultra Clean', 90.00),
    ('e7a237e9-085b-5478-ae02-3229a04bcf77', 3, 'Pelembut Pakaian Floral Softener', 60.00),
    ('e7a237e9-085b-5478-ae02-3229a04bcf77', 6, 'Cairan Antiseptik Tekstil Pine', 30.00),
    ('11b29d8e-23cb-5ce6-854f-610337519982', 2, 'Deterjen Hipoalergenik Baby & Sensitive', 45.00),
    ('11b29d8e-23cb-5ce6-854f-610337519982', 4, 'Parfum Laundry Sakura Luxury', 20.00),
    ('343a9aa4-1337-5aa8-b3f7-4c6994953f3e', 1, 'Deterjen Cair Ultra Clean', 70.00),
    ('343a9aa4-1337-5aa8-b3f7-4c6994953f3e', 5, 'Pemutih Pakaian Oxy Bleach', 50.00),
    ('0bea57c9-66a2-5baa-b4d9-e1b604c3f873', 1, 'Deterjen Cair Ultra Clean', 85.00),
    ('0bea57c9-66a2-5baa-b4d9-e1b604c3f873', 3, 'Pelembut Pakaian Floral Softener', 50.00),
    ('0bea57c9-66a2-5baa-b4d9-e1b604c3f873', 4, 'Parfum Laundry Sakura Luxury', 30.00),
    ('10d7213c-e60a-5e82-b0dd-e5bd4e1842be', 1, 'Deterjen Cair Ultra Clean', 110.00),
    ('10d7213c-e60a-5e82-b0dd-e5bd4e1842be', 5, 'Pemutih Pakaian Oxy Bleach', 60.00),
    ('10d7213c-e60a-5e82-b0dd-e5bd4e1842be', 6, 'Cairan Antiseptik Tekstil Pine', 40.00);

SELECT 'transaksi_pesanan' AS tabel_tujuan, COUNT(*) AS jumlah_baris FROM transaksi_pesanan
UNION ALL
SELECT 'transaksi_rincian', COUNT(*) FROM transaksi_rincian
UNION ALL
SELECT 'transaksi_bahan', COUNT(*) FROM transaksi_bahan;

SELECT kode_nota, kode_outlet, tanggal_pesanan, status_cucian, nama_pesanan FROM transaksi_pesanan ORDER BY kode_nota;
