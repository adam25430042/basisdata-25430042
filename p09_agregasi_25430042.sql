-- p09_agregasi_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Proyek: Klinik Bunda_AMF (klinik_042) | Parameter Personal P = 7
USE klinik_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- LAPORAN 1 (KI-01): Kunjungan & Pendapatan Harian Okt 2026 (WITH ROLLUP)
SELECT IFNULL(DATE_FORMAT(k.tanggal_kunjungan, '%Y-%m-%d'), 'TOTAL OKT 2026') AS tanggal,
       COUNT(k.id_kunjungan) AS jml_kunjungan, COUNT(pb.id_pembayaran) AS lunas,
       SUM(k.biaya_konsultasi) AS total_konsultasi, SUM(IFNULL(pb.jumlah_dibayar, 0)) AS total_bayar
FROM kunjungan k LEFT JOIN pembayaran pb ON pb.id_kunjungan = k.id_kunjungan
WHERE k.tanggal_kunjungan >= '2026-10-01' AND k.tanggal_kunjungan < '2026-11-01'
GROUP BY k.tanggal_kunjungan WITH ROLLUP;

-- LAPORAN 2 (KI-02): Obat Paling Sering Diresepkan >= 2 Kali (HAVING)
SELECT o.kode_obat, o.nama_obat, o.satuan_obat, COUNT(dr.id_kunjungan) AS frekuensi_resep,
       SUM(dr.jumlah_obat) AS total_qty, ROUND(AVG(dr.jumlah_obat), 2) AS rata_qty,
       SUM(dr.jumlah_obat * dr.harga_satuan_saat_kunjungan) AS total_nilai_obat
FROM detail_resep dr JOIN obat o ON o.id_obat = dr.id_obat
GROUP BY o.id_obat, o.kode_obat, o.nama_obat, o.satuan_obat
HAVING COUNT(dr.id_kunjungan) >= 2
ORDER BY frekuensi_resep DESC, total_qty DESC, o.kode_obat ASC;

-- LAPORAN 3 (KI-04): Rekap Kunjungan & Jasa Konsultasi per Poli (WITH ROLLUP)
SELECT IFNULL(pl.nama_poli, 'TOTAL SEMUA POLI') AS poli,
       COUNT(k.id_kunjungan) AS jml_kunjungan, ROUND(AVG(k.biaya_konsultasi), 2) AS rata_tarif,
       SUM(k.biaya_konsultasi) AS total_konsultasi
FROM poli pl LEFT JOIN kunjungan k ON k.id_poli = pl.id_poli
GROUP BY pl.nama_poli WITH ROLLUP;

-- LAPORAN 4 (KI-04): Kinerja Dokter Aktif dengan Beban >= 10 Kunjungan (WHERE + HAVING)
SELECT d.kode_dokter, d.nama_dokter, pl.nama_poli, COUNT(k.id_kunjungan) AS jml_kunjungan,
       MIN(k.tanggal_kunjungan) AS awal_praktik, MAX(k.tanggal_kunjungan) AS akhir_praktik,
       SUM(k.biaya_konsultasi) AS total_jasa
FROM kunjungan k JOIN jadwal_praktik jp ON jp.id_jadwal = k.id_jadwal
JOIN dokter d ON d.id_dokter = jp.id_dokter JOIN poli pl ON pl.id_poli = d.id_poli
WHERE d.status_aktif_dokter = 'aktif'
GROUP BY d.id_dokter, d.kode_dokter, d.nama_dokter, pl.nama_poli
HAVING COUNT(k.id_kunjungan) >= 10
ORDER BY jml_kunjungan DESC, d.kode_dokter ASC;

-- LAPORAN 5 (KI-08): Distribusi Kunjungan per Sesi Praktik (WITH ROLLUP)
SELECT IFNULL(TIME_FORMAT(jp.jam_mulai_sesi, '%H:%i'), 'TOTAL SESI') AS sesi_mulai,
       COUNT(k.id_kunjungan) AS jml_kunjungan, SUM(k.biaya_konsultasi) AS total_konsultasi
FROM kunjungan k JOIN jadwal_praktik jp ON jp.id_jadwal = k.id_jadwal
GROUP BY jp.jam_mulai_sesi WITH ROLLUP;

-- LAPORAN 6 (KI-03): Pasien dengan Kunjungan Berulang >= 5 Kali (HAVING)
SELECT ps.no_rekam_medis, ps.nama_pasien, ps.jenis_kelamin_pasien,
       COUNT(k.id_kunjungan) AS frekuensi_berobat, SUM(k.biaya_konsultasi) AS total_konsultasi
FROM pasien ps JOIN kunjungan k ON k.id_pasien = ps.id_pasien
GROUP BY ps.id_pasien, ps.no_rekam_medis, ps.nama_pasien, ps.jenis_kelamin_pasien
HAVING COUNT(k.id_kunjungan) >= 5
ORDER BY frekuensi_berobat DESC, ps.no_rekam_medis ASC;


