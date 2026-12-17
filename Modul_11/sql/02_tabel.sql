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
