DROP DATABASE IF EXISTS si_laundry_transaksi CASCADE;
CREATE DATABASE si_laundry_transaksi;
USE si_laundry_transaksi;

CREATE TABLE transaksi_pesanan (
    id_pesanan UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pesanan_mysql INT NOT NULL UNIQUE,
    kode_nota VARCHAR(20) NOT NULL UNIQUE,
    nama_pesanan VARCHAR(150) NOT NULL,
    tanggal_pesanan DATE NOT NULL,
    status_cucian VARCHAR(20) NOT NULL DEFAULT 'Dicuci'
        CHECK (status_cucian IN ('Diterima', 'Dicuci', 'Disetrika', 'Siap Diambil', 'Selesai')),
    id_admin_mysql INT NOT NULL,
    kode_outlet VARCHAR(30) NOT NULL DEFAULT 'Madiun-Pusat',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE transaksi_rincian (
    id_rincian UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pesanan UUID NOT NULL UNIQUE
        REFERENCES transaksi_pesanan(id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE,
    berat_kg DECIMAL(6,2) NOT NULL CHECK (berat_kg > 0),
    jumlah_potong INT NOT NULL CHECK (jumlah_potong > 0),
    durasi_jam INT NOT NULL CHECK (durasi_jam > 0),
    total_biaya DECIMAL(12,2) NOT NULL CHECK (total_biaya >= 0)
);

CREATE TABLE transaksi_bahan (
    id_pesanan UUID NOT NULL
        REFERENCES transaksi_pesanan(id_pesanan) ON DELETE CASCADE ON UPDATE CASCADE,
    id_bahan_mysql INT NOT NULL,
    nama_bahan VARCHAR(100) NOT NULL,
    takaran_ml DECIMAL(8,2) NOT NULL CHECK (takaran_ml > 0),
    PRIMARY KEY (id_pesanan, id_bahan_mysql)
);

CREATE INDEX idx_transaksi_outlet_status
    ON transaksi_pesanan (kode_outlet, status_cucian, tanggal_pesanan)
    STORING (kode_nota, nama_pesanan);

SHOW TABLES;
