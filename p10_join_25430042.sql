-- p10_join_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Tugas Mandiri Proyek: Klinik Bunda_AMF (klinik_042) | Modul 10: JOIN
USE klinik_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- 1. (KI-01 & KI-04) INNER JOIN 5 Tabel: 10 Kunjungan Terbaru Beserta Pasien, Jadwal, Dokter, dan Poli
-- Jalur ERD: pasien (id_pasien) -> kunjungan (id_jadwal) -> jadwal_praktik (id_dokter) -> dokter (id_poli) -> poli
SELECT k.no_kunjungan, k.tanggal_kunjungan,
       ps.no_rekam_medis, ps.nama_pasien,
       d.nama_dokter, pl.nama_poli,
       k.biaya_konsultasi, k.diagnosa
FROM kunjungan k
INNER JOIN pasien ps ON ps.id_pasien = k.id_pasien
INNER JOIN jadwal_praktik jp ON jp.id_jadwal = k.id_jadwal
INNER JOIN dokter d ON d.id_dokter = jp.id_dokter
INNER JOIN poli pl ON pl.id_poli = k.id_poli
ORDER BY k.tanggal_kunjungan DESC, k.no_kunjungan DESC
LIMIT 10;

-- 2. (KI-02) INNER JOIN 4 Tabel + Agregasi: Rekap Nilai Penjualan Obat per Poli Layanan
-- Jalur ERD: poli (id_poli) -> kunjungan (id_kunjungan) -> detail_resep (id_obat) -> obat
SELECT pl.kode_poli, pl.nama_poli,
       COUNT(DISTINCT k.id_kunjungan) AS jumlah_kunjungan_beresep,
       SUM(dr.jumlah_obat) AS total_item_obat,
       SUM(dr.jumlah_obat * dr.harga_satuan_saat_kunjungan) AS total_omzet_obat
FROM poli pl
INNER JOIN kunjungan k ON k.id_poli = pl.id_poli
INNER JOIN detail_resep dr ON dr.id_kunjungan = k.id_kunjungan
INNER JOIN obat o ON o.id_obat = dr.id_obat
GROUP BY pl.id_poli, pl.kode_poli, pl.nama_poli
ORDER BY total_omzet_obat DESC;

-- 3. (KI-03) LEFT JOIN Data Tanpa Pasangan: Pasien Terdaftar yang Belum Pernah Berkunjung
-- Jalur ERD: pasien (id_pasien) -> kunjungan (id_pasien)
SELECT ps.no_rekam_medis, ps.nama_pasien, ps.jenis_kelamin_pasien, ps.no_hp_pasien,
       COUNT(k.id_kunjungan) AS jumlah_kunjungan
FROM pasien ps
LEFT JOIN kunjungan k ON k.id_pasien = ps.id_pasien
GROUP BY ps.id_pasien, ps.no_rekam_medis, ps.nama_pasien, ps.jenis_kelamin_pasien, ps.no_hp_pasien
HAVING COUNT(k.id_kunjungan) = 0
ORDER BY ps.no_rekam_medis ASC;

-- 4. (KI-04) LEFT JOIN Data Tanpa Pasangan: Dokter Beserta Jumlah Kunjungan (Termasuk Dokter 0 Kunjungan)
-- Jalur ERD: poli (id_poli) -> dokter (id_dokter) -> jadwal_praktik (id_jadwal) -> kunjungan
SELECT d.kode_dokter, d.nama_dokter, pl.nama_poli, d.status_aktif_dokter,
       COUNT(k.id_kunjungan) AS total_kunjungan_ditangani
FROM dokter d
INNER JOIN poli pl ON pl.id_poli = d.id_poli
LEFT JOIN jadwal_praktik jp ON jp.id_dokter = d.id_dokter
LEFT JOIN kunjungan k ON k.id_jadwal = jp.id_jadwal
GROUP BY d.id_dokter, d.kode_dokter, d.nama_dokter, pl.nama_poli, d.status_aktif_dokter
ORDER BY total_kunjungan_ditangani ASC, d.kode_dokter ASC;

-- 5. (KI-05) LEFT JOIN Data Tanpa Pasangan: Obat di Master yang Belum Pernah Diresepkan
-- Jalur ERD: obat (id_obat) -> detail_resep (id_obat)
SELECT o.kode_obat, o.nama_obat, o.satuan_obat, o.stok_obat,
       COUNT(dr.id_obat) AS frekuensi_resep
FROM obat o
LEFT JOIN detail_resep dr ON dr.id_obat = o.id_obat
GROUP BY o.id_obat, o.kode_obat, o.nama_obat, o.satuan_obat, o.stok_obat
HAVING COUNT(dr.id_obat) = 0
ORDER BY o.kode_obat ASC;

-- 6. (KI-06) SELF JOIN: Pasangan Dokter yang Bertugas pada Poli yang Sama (Koordinasi Jadwal Jaga)
-- Jalur ERD: dokter d1 (id_poli) <-> dokter d2 (id_poli) -> poli (id_poli)
SELECT pl.kode_poli, pl.nama_poli,
       d1.kode_dokter AS kode_dokter_1, d1.nama_dokter AS nama_dokter_1,
       d2.kode_dokter AS kode_dokter_2, d2.nama_dokter AS nama_dokter_2
FROM dokter d1
INNER JOIN dokter d2 ON d1.id_poli = d2.id_poli AND d1.id_dokter < d2.id_dokter
INNER JOIN poli pl ON pl.id_poli = d1.id_poli
ORDER BY pl.kode_poli ASC, d1.kode_dokter ASC;
