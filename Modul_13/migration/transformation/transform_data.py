import csv
import pathlib
import uuid

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT_DIR = ROOT / "migration" / "extraction"
TRF_DIR = ROOT / "migration" / "transformation"
LOD_DIR = ROOT / "migration" / "loading"
LOD_DIR.mkdir(parents=True, exist_ok=True)

NS = uuid.UUID("6ba7b810-9dad-11d1-80b4-00c04fd430c8")
OUTLET_MAP = {
    "1": "Madiun-Pusat",
    "2": "Madiun-Timur",
    "3": "Madiun-Barat",
}

def read_csv(path):
    with path.open("r", encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))

def write_csv(path, fieldnames, rows):
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=fieldnames)
        w.writeheader()
        w.writerows(rows)

def sql_esc(s):
    return str(s).replace("'", "''")

def main():
    pesanan_raw = read_csv(EXT_DIR / "pesanan_raw.csv")
    rincian_raw = read_csv(EXT_DIR / "rincian_layanan_raw.csv")
    bahan_raw = read_csv(EXT_DIR / "pesanan_bahan_raw.csv")

    pesanan_uuid = {}
    pesanan_out = []
    for row in pesanan_raw:
        pid = row["id_pesanan"]
        uid = str(uuid.uuid5(NS, f"si_laundry.pesanan.{pid}"))
        pesanan_uuid[pid] = uid
        raw_name = row["nama_pesanan"]
        if " - " in raw_name:
            kode_nota, nama_bersih = raw_name.split(" - ", 1)
        else:
            kode_nota, nama_bersih = f"LND-{int(pid):03d}", raw_name
        pesanan_out.append({
            "id_pesanan": uid,
            "id_pesanan_mysql": pid,
            "kode_nota": kode_nota.strip(),
            "nama_pesanan": nama_bersih.strip(),
            "tanggal_pesanan": row["tanggal_pesanan"],
            "status_cucian": row["status_cucian"],
            "id_admin_mysql": row["id_admin"],
            "kode_outlet": OUTLET_MAP.get(row["id_admin"], "Madiun-Pusat"),
        })

    rincian_out = []
    for row in rincian_raw:
        rid = row["id_rincian"]
        uid = str(uuid.uuid5(NS, f"si_laundry.rincian.{rid}"))
        rincian_out.append({
            "id_rincian": uid,
            "id_pesanan": pesanan_uuid[row["id_pesanan"]],
            "berat_kg": row["berat_kg"],
            "jumlah_potong": row["jumlah_potong"],
            "durasi_jam": row["durasi_jam"],
            "total_biaya": row["total_biaya"],
        })

    bahan_out = []
    for row in bahan_raw:
        bahan_out.append({
            "id_pesanan": pesanan_uuid[row["id_pesanan"]],
            "id_bahan_mysql": row["id_bahan"],
            "nama_bahan": row["nama_bahan"],
            "takaran_ml": row["takaran_ml"],
        })

    write_csv(
        TRF_DIR / "transaksi_pesanan_crdb.csv",
        ["id_pesanan", "id_pesanan_mysql", "kode_nota", "nama_pesanan", "tanggal_pesanan", "status_cucian", "id_admin_mysql", "kode_outlet"],
        pesanan_out,
    )
    write_csv(
        TRF_DIR / "transaksi_rincian_crdb.csv",
        ["id_rincian", "id_pesanan", "berat_kg", "jumlah_potong", "durasi_jam", "total_biaya"],
        rincian_out,
    )
    write_csv(
        TRF_DIR / "transaksi_bahan_crdb.csv",
        ["id_pesanan", "id_bahan_mysql", "nama_bahan", "takaran_ml"],
        bahan_out,
    )

    sql_lines = ["USE si_laundry_transaksi;", ""]
    vals_p = [
        f"    ('{r['id_pesanan']}', {r['id_pesanan_mysql']}, '{sql_esc(r['kode_nota'])}', '{sql_esc(r['nama_pesanan'])}', '{r['tanggal_pesanan']}', '{sql_esc(r['status_cucian'])}', {r['id_admin_mysql']}, '{sql_esc(r['kode_outlet'])}')"
        for r in pesanan_out
    ]
    sql_lines.append("INSERT INTO transaksi_pesanan (id_pesanan, id_pesanan_mysql, kode_nota, nama_pesanan, tanggal_pesanan, status_cucian, id_admin_mysql, kode_outlet) VALUES")
    sql_lines.append(",\n".join(vals_p) + ";")
    sql_lines.append("")

    vals_r = [
        f"    ('{r['id_rincian']}', '{r['id_pesanan']}', {r['berat_kg']}, {r['jumlah_potong']}, {r['durasi_jam']}, {r['total_biaya']})"
        for r in rincian_out
    ]
    sql_lines.append("INSERT INTO transaksi_rincian (id_rincian, id_pesanan, berat_kg, jumlah_potong, durasi_jam, total_biaya) VALUES")
    sql_lines.append(",\n".join(vals_r) + ";")
    sql_lines.append("")

    vals_b = [
        f"    ('{r['id_pesanan']}', {r['id_bahan_mysql']}, '{sql_esc(r['nama_bahan'])}', {r['takaran_ml']})"
        for r in bahan_out
    ]
    sql_lines.append("INSERT INTO transaksi_bahan (id_pesanan, id_bahan_mysql, nama_bahan, takaran_ml) VALUES")
    sql_lines.append(",\n".join(vals_b) + ";")
    sql_lines.append("")
    sql_lines.append("SELECT 'transaksi_pesanan' AS tabel_tujuan, COUNT(*) AS jumlah_baris FROM transaksi_pesanan")
    sql_lines.append("UNION ALL")
    sql_lines.append("SELECT 'transaksi_rincian', COUNT(*) FROM transaksi_rincian")
    sql_lines.append("UNION ALL")
    sql_lines.append("SELECT 'transaksi_bahan', COUNT(*) FROM transaksi_bahan;")
    sql_lines.append("")
    sql_lines.append("SELECT kode_nota, kode_outlet, tanggal_pesanan, status_cucian, nama_pesanan FROM transaksi_pesanan ORDER BY kode_nota;")

    (LOD_DIR / "load_to_cockroachdb.sql").write_text("\n".join(sql_lines) + "\n", encoding="utf-8")
    print(f"Transformed: pesanan={len(pesanan_out)}, rincian={len(rincian_out)}, bahan={len(bahan_out)} (total={len(pesanan_out)+len(rincian_out)+len(bahan_out)})")

if __name__ == "__main__":
    main()
