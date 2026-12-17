DROP DATABASE IF EXISTS sistem_laundry;
CREATE DATABASE sistem_laundry CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sistem_laundry;

CREATE TABLE admin (
    id_admin INT AUTO_INCREMENT PRIMARY KEY,
    nama_admin VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    kata_sandi VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE pesanan (
    id_pesanan INT AUTO_INCREMENT PRIMARY KEY,
    nama_pesanan VARCHAR(150) NOT NULL,
    tanggal_pesanan DATE NOT NULL,
    status_cucian ENUM('Diterima', 'Dicuci', 'Disetrika', 'Siap Diambil', 'Selesai') NOT NULL DEFAULT 'Dicuci',
    foto_cucian VARCHAR(500) NOT NULL,
    id_admin INT NOT NULL,
    CONSTRAINT fk_pesanan_admin FOREIGN KEY (id_admin) REFERENCES admin(id_admin) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE rincian_layanan (
    id_rincian INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan INT NOT NULL UNIQUE,
    berat_kg DECIMAL(6,2) NOT NULL,
    jumlah_potong INT NOT NULL,
    durasi_jam INT NOT NULL,
    total_biaya DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_rincian_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE bahan_pencuci (
    id_bahan INT AUTO_INCREMENT PRIMARY KEY,
    nama_bahan VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE bahan_sensitif (
    id_sensitif INT AUTO_INCREMENT PRIMARY KEY,
    nama_sensitif VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    nama_pelanggan VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE pesanan_bahan (
    id_pesanan INT NOT NULL,
    id_bahan INT NOT NULL,
    takaran_ml DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (id_pesanan, id_bahan),
    CONSTRAINT fk_pb_pesanan FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pb_bahan FOREIGN KEY (id_bahan) REFERENCES bahan_pencuci(id_bahan) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE kandungan_bahan_sensitif (
    id_bahan INT NOT NULL,
    id_sensitif INT NOT NULL,
    PRIMARY KEY (id_bahan, id_sensitif),
    CONSTRAINT fk_kbs_bahan FOREIGN KEY (id_bahan) REFERENCES bahan_pencuci(id_bahan) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_kbs_sensitif FOREIGN KEY (id_sensitif) REFERENCES bahan_sensitif(id_sensitif) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE profil_sensitif_pelanggan (
    id_pelanggan INT NOT NULL,
    id_sensitif INT NOT NULL,
    PRIMARY KEY (id_pelanggan, id_sensitif),
    CONSTRAINT fk_psp_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_psp_sensitif FOREIGN KEY (id_sensitif) REFERENCES bahan_sensitif(id_sensitif) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

INSERT INTO admin (nama_admin, username, kata_sandi) VALUES
('Khansa Qais Fernanda', 'admin_khansa', 'HASH_PASSWORD_PLACEHOLDER'),
('Jelita Palupi Kusuma W.', 'admin_jelita', 'HASH_PASSWORD_PLACEHOLDER'),
('Zahro Choirun Latifah', 'admin_zahro', 'HASH_PASSWORD_PLACEHOLDER');

INSERT INTO bahan_pencuci (nama_bahan) VALUES
('Deterjen Cair Ultra Clean'),
('Deterjen Hipoalergenik Baby & Sensitive'),
('Pelembut Pakaian Floral Softener'),
('Parfum Laundry Sakura Luxury'),
('Pemutih Pakaian Oxy Bleach'),
('Cairan Antiseptik Tekstil Pine');

INSERT INTO bahan_sensitif (nama_sensitif) VALUES
('Surfaktan SLS (Sodium Lauryl Sulfate)'),
('Pewangi Sintetis (Fragrance Mix)'),
('Pemutih Klorin (Sodium Hypochlorite)'),
('Pengawet Paraben & MIT'),
('Pencerah Optik (Optical Brightener)'),
('Enzim Protease Konsentrat');

INSERT INTO kandungan_bahan_sensitif (id_bahan, id_sensitif) VALUES
(1, 1),
(1, 5),
(1, 6),
(3, 2),
(3, 4),
(4, 2),
(5, 3),
(5, 5),
(6, 4);

INSERT INTO pesanan (nama_pesanan, tanggal_pesanan, status_cucian, foto_cucian, id_admin) VALUES
('LND-001 - Paket Cuci Komplit Reguler (Budi Santoso)', '2026-11-09', 'Siap Diambil', 'https://images.unsplash.com/photo-1582735689369-4fe89db7114c?auto=format&fit=crop&w=800&q=80', 1),
('LND-002 - Cuci Ekspres Pakaian Bayi (Siti Aminah)', '2026-11-10', 'Disetrika', 'https://images.unsplash.com/photo-1517677208171-0bc6725a3e60?auto=format&fit=crop&w=800&q=80', 1),
('LND-003 - Cuci Bedcover & Sprei King (Rizky Pratama)', '2026-11-11', 'Dicuci', 'https://images.unsplash.com/photo-1545173168-9f1947eebb7f?auto=format&fit=crop&w=800&q=80', 2),
('LND-004 - Cuci Kemeja Kerja & Jas (Dewi Lestari)', '2026-11-12', 'Dicuci', 'https://images.unsplash.com/photo-1489274495757-95c7c837b101?auto=format&fit=crop&w=800&q=80', 2),
('LND-005 - Cuci Pakaian Putih & Seragam (Andi Wijaya)', '2026-11-13', 'Diterima', 'https://images.unsplash.com/photo-1604335399105-a0c585fd81a1?auto=format&fit=crop&w=800&q=80', 3),
('LND-006 - Paket Cuci Lipat Keluarga (Nadia Putri)', '2026-11-14', 'Diterima', 'https://images.unsplash.com/photo-1521656693074-0ef32e80a5d5?auto=format&fit=crop&w=800&q=80', 3),
('LND-007 - Cuci Handuk & Tekstil Hotel (Hendra Kusuma)', '2026-11-15', 'Diterima', 'https://images.unsplash.com/photo-1563453392212-326f5e854473?auto=format&fit=crop&w=800&q=80', 1);

INSERT INTO rincian_layanan (id_pesanan, berat_kg, jumlah_potong, durasi_jam, total_biaya) VALUES
(1, 5.50, 24, 24, 38500.00),
(2, 3.20, 18, 6, 32000.00),
(3, 7.00, 6, 48, 65000.00),
(4, 4.00, 12, 12, 48000.00),
(5, 6.00, 20, 24, 45000.00),
(6, 8.50, 35, 24, 59500.00),
(7, 10.00, 30, 36, 80000.00);

INSERT INTO pesanan_bahan (id_pesanan, id_bahan, takaran_ml) VALUES
(1, 1, 65.00),
(1, 3, 40.00),
(1, 4, 25.00),
(2, 2, 50.00),
(3, 1, 90.00),
(3, 3, 60.00),
(3, 6, 30.00),
(4, 2, 45.00),
(4, 4, 20.00),
(5, 1, 70.00),
(5, 5, 50.00),
(6, 1, 85.00),
(6, 3, 50.00),
(6, 4, 30.00),
(7, 1, 110.00),
(7, 5, 60.00),
(7, 6, 40.00);

INSERT INTO pelanggan (nama_pelanggan, email) VALUES
('Siti Aminah', 'siti.aminah@email.com'),
('Budi Santoso', 'budi.santoso@email.com'),
('Dewi Lestari', 'dewi.lestari@email.com');

INSERT INTO profil_sensitif_pelanggan (id_pelanggan, id_sensitif) VALUES
(1, 1),
(1, 2),
(1, 3),
(2, 3),
(3, 2),
(3, 4);
