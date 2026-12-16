-- p12_cte_window_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 12: CTE & Window Function
USE kopma_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1 CTE dan Peringkat Omzet Barang per Kategori (RANK)
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang
)
SELECT kategori_barang, nama_barang, omzet,
       RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
FROM omzet_barang
ORDER BY kategori_barang, peringkat;

-- Titik Analisis 1: Satu barang teratas per kategori memakai CTE kedua
WITH omzet_barang AS (
  SELECT b.kategori_barang, b.nama_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM detail_penjualan d
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY b.id_barang, b.kategori_barang, b.nama_barang
),
berperingkat AS (
  SELECT kategori_barang, nama_barang, omzet,
         RANK() OVER (PARTITION BY kategori_barang ORDER BY omzet DESC) AS peringkat
  FROM omzet_barang
)
SELECT kategori_barang, nama_barang, omzet, peringkat
FROM berperingkat
WHERE peringkat = 1
ORDER BY kategori_barang;

-- D.2 CTE Rekursif: Tanggal 1-14 Oktober tanpa nota penjualan
WITH RECURSIVE kalender AS (
  SELECT DATE('2026-10-01') AS tgl_kalender
  UNION ALL
  SELECT tgl_kalender + INTERVAL 1 DAY
  FROM kalender
  WHERE tgl_kalender < '2026-10-14'
)
SELECT k.tgl_kalender,
       COUNT(p.id_penjualan) AS nota,
       CASE WHEN DAYOFWEEK(k.tgl_kalender) = 1 THEN 'TUTUP (Minggu)' ELSE 'BUKA (Tidak Ada Transaksi)' END AS keterangan
FROM kalender k
LEFT JOIN penjualan p ON DATE(p.tgl_penjualan) = k.tgl_kalender
GROUP BY k.tgl_kalender
HAVING nota = 0
ORDER BY k.tgl_kalender;

-- D.3 Total Berjalan (SUM OVER) & Perubahan Harian (LAG) 1-10 Oktober 2026
WITH harian AS (
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-10-11'
  GROUP BY DATE(p.tgl_penjualan)
)
SELECT tanggal, omzet,
       SUM(omzet) OVER (ORDER BY tanggal) AS kumulatif,
       omzet - LAG(omzet) OVER (ORDER BY tanggal) AS selisih
FROM harian
ORDER BY tanggal;

-- Latihan E.1: Tepat satu nota belanja terbesar untuk setiap anggota (ROW_NUMBER)
WITH total_per_nota AS (
  SELECT a.no_anggota, a.nama_anggota, p.no_nota_penjualan, p.tgl_penjualan,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja
  FROM anggota a
  JOIN penjualan p ON p.id_anggota = a.id_anggota
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota, p.id_penjualan, p.no_nota_penjualan, p.tgl_penjualan
),
peringkat_nota AS (
  SELECT no_anggota, nama_anggota, no_nota_penjualan, tgl_penjualan, total_belanja,
         ROW_NUMBER() OVER (PARTITION BY no_anggota ORDER BY total_belanja DESC, tgl_penjualan DESC) AS rn
  FROM total_per_nota
)
SELECT no_anggota, nama_anggota, no_nota_penjualan, tgl_penjualan, total_belanja
FROM peringkat_nota
WHERE rn = 1
ORDER BY total_belanja DESC, no_anggota ASC;

-- Latihan E.2: Pangsa omzet setiap kategori terhadap total bulanan (%)
WITH omzet_kategori_bulan AS (
  SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
         b.kategori_barang,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet_kategori
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  JOIN barang b ON b.id_barang = d.id_barang
  GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m'), b.kategori_barang
)
SELECT bulan, kategori_barang, omzet_kategori,
       SUM(omzet_kategori) OVER (PARTITION BY bulan) AS total_bulanan,
       ROUND(omzet_kategori * 100.0 / SUM(omzet_kategori) OVER (PARTITION BY bulan), 2) AS pangsa_persen
FROM omzet_kategori_bulan
ORDER BY bulan, pangsa_persen DESC;
