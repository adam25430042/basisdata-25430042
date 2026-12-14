-- p10_join_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 10: JOIN
USE kopma_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1 INNER JOIN: 5 Barang Terlaris Oktober 2026 (KI-02)
-- Jalur ERD: barang -> detail_penjualan -> penjualan
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- Titik Analisis 1: Gabungan barang terlaris Oktober + pantauan stok menipis
SELECT b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang,
       COALESCE(SUM(d.qty_detail_penjualan), 0) AS terjual_okt,
       CASE WHEN b.stok_barang < b.stok_min_barang THEN 'SEGERA RESTOCK' ELSE 'AMAN' END AS status_stok
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
LEFT JOIN penjualan p ON p.id_penjualan = d.id_penjualan
  AND p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang
ORDER BY terjual_okt DESC;

-- D.2 JOIN Tiga Tabel: 5 Anggota dengan Belanja Terbesar (KI-04)
-- Jalur ERD: anggota -> penjualan -> detail_penjualan
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p ON p.id_anggota = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- D.3a LEFT JOIN: Barang yang Belum Pernah Terjual (COUNT(d.id_barang) = 0)
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- D.3b / Titik Analisis 2: Perbandingan COUNT(d.id_barang) vs COUNT(*) pada MKN-004
SELECT b.kode_barang, b.nama_barang,
       COUNT(d.id_barang) AS hitung_kolom_kanan,
       COUNT(*) AS hitung_semua_baris
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
WHERE b.kode_barang = 'MKN-004'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang;

-- D.4 Pembuktian Perkalian Kartesius vs INNER JOIN
SELECT (SELECT COUNT(*) FROM penjualan) AS baris_penjualan,
       (SELECT COUNT(*) FROM detail_penjualan) AS baris_detail,
       (SELECT COUNT(*) FROM penjualan, detail_penjualan) AS hasil_kartesius,
       (SELECT COUNT(*) FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan) AS hasil_join_benar;

-- Latihan E.1: Setiap nota Oktober beserta nama kasir dan nama anggota ('Umum' bila NULL)
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       pt.nama_petugas AS nama_kasir,
       COALESCE(a.nama_anggota, 'Umum') AS nama_anggota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan ASC;

-- Latihan E.2: Pembuktian AB-04 (Pulpen Gel 0.5 sebelum dan sesudah 15 Oktober 2026)
SELECT p.no_nota_penjualan, p.tgl_penjualan, b.kode_barang, b.nama_barang,
       d.qty_detail_penjualan,
       d.harga_satuan_detail_penjualan AS harga_historis_nota,
       b.harga_jual_barang AS harga_master_saat_ini
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
WHERE b.kode_barang = 'ATK-001'
  AND p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan ASC;
