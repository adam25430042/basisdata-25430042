-- p11_subquery_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 11: Subquery & Operasi Himpunan
USE kopma_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1 Subquery Skalar: Barang dengan harga di atas rata-rata semua barang
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang > (SELECT AVG(harga_jual_barang) FROM barang)
ORDER BY harga_jual_barang DESC;

-- D.2 Cara 1: NOT IN tanpa penyaringan NULL (Jebakan NULL -> hasil 0 baris)
SELECT no_anggota, nama_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan);

-- D.2 Cara 2: NOT EXISTS
SELECT a.no_anggota, a.nama_anggota, a.status_anggota
FROM anggota a
WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota);

-- Titik Analisis 1: Perbaikan Cara 1 tetap memakai NOT IN dengan menyaring NULL di subquery
SELECT no_anggota, nama_anggota, status_anggota
FROM anggota
WHERE id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL);

-- D.3 Tabel Turunan (Derived Table): Rata-rata total per nota
SELECT ROUND(AVG(t.total), 0) AS rata_nota
FROM (
  SELECT d.id_penjualan,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total
  FROM detail_penjualan d
  GROUP BY d.id_penjualan
) AS t;

-- Titik Analisis 2 (Pembanding): Rata-rata baris item detail jika tanpa tabel turunan
SELECT ROUND(AVG(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 0) AS rata_per_baris_detail
FROM detail_penjualan d;

-- D.4a Operasi Himpunan INTERSECT: Barang yang pernah dibeli pemasok dan pernah terjual
SELECT id_barang FROM detail_pembelian
INTERSECT
SELECT id_barang FROM detail_penjualan
ORDER BY id_barang ASC;

-- D.4b Operasi Himpunan EXCEPT: Barang yang pernah dibeli pemasok tetapi belum pernah terjual
SELECT id_barang FROM detail_pembelian
EXCEPT
SELECT id_barang FROM detail_penjualan;

-- Latihan E.1a: Pengganti INTERSECT memakai IN
SELECT id_barang, kode_barang, nama_barang
FROM barang
WHERE id_barang IN (SELECT id_barang FROM detail_pembelian)
  AND id_barang IN (SELECT id_barang FROM detail_penjualan)
ORDER BY id_barang ASC;

-- Latihan E.1b: Pengganti INTERSECT memakai EXISTS
SELECT b.id_barang, b.kode_barang, b.nama_barang
FROM barang b
WHERE EXISTS (SELECT 1 FROM detail_pembelian dp WHERE dp.id_barang = b.id_barang)
  AND EXISTS (SELECT 1 FROM detail_penjualan dj WHERE dj.id_barang = b.id_barang)
ORDER BY b.id_barang ASC;

-- Latihan E.2: Daftar kontak gabungan anggota dan pemasok dengan UNION ALL urut nama
SELECT nama_anggota AS nama, no_hp_anggota AS kontak, 'Anggota' AS jenis
FROM anggota
UNION ALL
SELECT nama_pemasok AS nama, telepon_pemasok AS kontak, 'Pemasok' AS jenis
FROM pemasok
ORDER BY nama ASC;

