USE db_laundry;

CREATE INDEX idx_pembayaran_covering
    ON pembayaran (id_pesanan, metode_pembayaran, status_pembayaran);

CREATE INDEX idx_pesanan_status_biaya
    ON pesanan (status_pesanan, tanggal_pesanan, total_biaya);

ANALYZE TABLE pesanan, pembayaran;

SHOW INDEX FROM pesanan;
SHOW INDEX FROM pembayaran;
