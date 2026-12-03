USE sistem_laundry;

SELECT
    id_pesanan,
    nama_pesanan,
    tanggal_pesanan,
    status_cucian,
    id_admin
FROM pesanan
ORDER BY id_pesanan;

SELECT
    id_rincian,
    id_pesanan,
    berat_kg,
    jumlah_potong,
    durasi_jam,
    total_biaya
FROM rincian_layanan
ORDER BY id_rincian;

SELECT
    pb.id_pesanan,
    pb.id_bahan,
    bp.nama_bahan,
    pb.takaran_ml
FROM pesanan_bahan AS pb
JOIN bahan_pencuci AS bp
    ON bp.id_bahan = pb.id_bahan
ORDER BY pb.id_pesanan, pb.id_bahan;
