-- p12_cte_window_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Tugas Mandiri Proyek: Klinik Bunda_AMF (klinik_042) | Modul 12: CTE & Window Function
USE klinik_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- 1. Peringkat Dokter per Poli Berdasarkan Jumlah Kunjungan (RANK, DENSE_RANK, ROW_NUMBER)
WITH kunjungan_per_dokter AS (
  SELECT pl.kode_poli, pl.nama_poli, d.kode_dokter, d.nama_dokter,
         COUNT(k.id_kunjungan) AS total_kunjungan
  FROM dokter d
  JOIN poli pl ON pl.id_poli = d.id_poli
  LEFT JOIN jadwal_praktik jp ON jp.id_dokter = d.id_dokter
  LEFT JOIN kunjungan k ON k.id_jadwal = jp.id_jadwal
  GROUP BY pl.id_poli, pl.kode_poli, pl.nama_poli, d.id_dokter, d.kode_dokter, d.nama_dokter
)
SELECT kode_poli, nama_poli, kode_dokter, nama_dokter, total_kunjungan,
       RANK() OVER (PARTITION BY kode_poli ORDER BY total_kunjungan DESC) AS peringkat_rank,
       DENSE_RANK() OVER (PARTITION BY kode_poli ORDER BY total_kunjungan DESC) AS peringkat_dense,
       ROW_NUMBER() OVER (PARTITION BY kode_poli ORDER BY total_kunjungan DESC, kode_dokter ASC) AS nomor_urut
FROM kunjungan_per_dokter
ORDER BY kode_poli, peringkat_rank, kode_dokter;

-- 2. Total Berjalan (Running Total) Pendapatan Jasa Konsultasi Harian Klinik
WITH pendapatan_harian_klinik AS (
  SELECT k.tanggal_kunjungan,
         COUNT(k.id_kunjungan) AS jumlah_kunjungan,
         SUM(k.biaya_konsultasi) AS total_jasa_harian
  FROM kunjungan k
  GROUP BY k.tanggal_kunjungan
)
SELECT tanggal_kunjungan, jumlah_kunjungan, total_jasa_harian,
       SUM(total_jasa_harian) OVER (ORDER BY tanggal_kunjungan) AS kumulatif_jasa
FROM pendapatan_harian_klinik
ORDER BY tanggal_kunjungan;

-- 3. Perubahan Pendapatan Antarperiode (LAG) Kunjungan Klinik
WITH pendapatan_harian_klinik AS (
  SELECT k.tanggal_kunjungan,
         SUM(k.biaya_konsultasi) AS total_jasa_harian
  FROM kunjungan k
  GROUP BY k.tanggal_kunjungan
)
SELECT tanggal_kunjungan, total_jasa_harian,
       LAG(total_jasa_harian) OVER (ORDER BY tanggal_kunjungan) AS jasa_hari_sebelumnya,
       total_jasa_harian - LAG(total_jasa_harian) OVER (ORDER BY tanggal_kunjungan) AS selisih_jasa
FROM pendapatan_harian_klinik
ORDER BY tanggal_kunjungan;

-- 4. CTE Rekursif: Deteksi Hari Tanpa Kunjungan Pasien (2026-10-25 s.d. 2026-11-05)
WITH RECURSIVE kalender_operasional AS (
  SELECT DATE('2026-10-25') AS tanggal
  UNION ALL
  SELECT tanggal + INTERVAL 1 DAY
  FROM kalender_operasional
  WHERE tanggal < '2026-11-05'
)
SELECT ko.tanggal,
       COUNT(k.id_kunjungan) AS jumlah_kunjungan,
       CASE
         WHEN DAYOFWEEK(ko.tanggal) = 1 THEN 'MINGGU (Tutup)'
         WHEN COUNT(k.id_kunjungan) = 0 THEN 'BUKA (Tidak Ada Kunjungan)'
         ELSE 'ADA KUNJUNGAN'
       END AS status_hari
FROM kalender_operasional ko
LEFT JOIN kunjungan k ON k.tanggal_kunjungan = ko.tanggal
GROUP BY ko.tanggal
ORDER BY ko.tanggal;
