-- p09_agregasi_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 9
USE kopma_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1 Verifikasi populasi data lanjutan (Target: 75 nota, 2 Sept - 31 Okt 2026)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir
FROM penjualan;

-- D.2 Total satu nota: PJ-2609-0001 (Rp16.000) & PJ-2609-0142 (Rp29.000)
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan IN ('PJ-2609-0001', 'PJ-2609-0142')
GROUP BY p.id_penjualan, p.no_nota_penjualan
ORDER BY p.no_nota_penjualan;

-- D.3 (KI-01) Omzet harian minggu pertama September 2026 dengan WITH ROLLUP
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- D.3 (KI-01) Omzet bulanan (Target: 2026-09 = 39 nota Rp691.000; 2026-10 = 36 nota Rp507.500)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m');

-- Titik Analisis 2: Perbandingan COUNT(DISTINCT id_penjualan) vs COUNT(*) pada September 2026
SELECT COUNT(DISTINCT p.id_penjualan) AS jumlah_nota_sept,
       COUNT(*) AS jumlah_baris_detail_sept
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';

-- D.4a Kasir dengan pelayanan > 20 nota (HAVING)
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 20
ORDER BY nota DESC;

-- D.4b Barang dengan total qty terjual < 10 (HAVING)
SELECT b.kode_barang, b.nama_barang, b.kategori_barang,
       SUM(d.qty_detail_penjualan) AS total_qty
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.kategori_barang
HAVING SUM(d.qty_detail_penjualan) < 10
ORDER BY total_qty ASC, b.kode_barang ASC;

-- Titik Analisis 3: Rata-rata belanja per nota khusus anggota (syarat pada WHERE sebelum agregasi)
SELECT COUNT(*) AS jumlah_nota_anggota,
       ROUND(AVG(t.total_nota), 2) AS rata_belanja_per_nota
FROM (
  SELECT p.id_penjualan,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_nota
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  WHERE p.id_anggota IS NOT NULL
  GROUP BY p.id_penjualan
) t;

-- Latihan E.1: Total nota dengan diskon 5% anggota aktif (AB-02) & kembalian > Rp4.000
SELECT p.no_nota_penjualan,
       IFNULL(a.no_anggota, 'UMUM') AS no_anggota,
       IFNULL(a.status_anggota, 'non-anggota') AS status_pembeli,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS subtotal,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
             CASE WHEN a.status_anggota = 'aktif' THEN 0.05 ELSE 0 END, 2) AS diskon_5_persen,
       ROUND(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
             CASE WHEN a.status_anggota = 'aktif' THEN 0.95 ELSE 1 END, 2) AS total_setelah_diskon,
       p.bayar_penjualan,
       ROUND(p.bayar_penjualan - (SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) *
             CASE WHEN a.status_anggota = 'aktif' THEN 0.95 ELSE 1 END), 2) AS kembalian
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
GROUP BY p.id_penjualan, p.no_nota_penjualan, a.no_anggota, a.status_anggota, p.bayar_penjualan
HAVING kembalian > 4000
ORDER BY kembalian DESC, p.no_nota_penjualan ASC;

-- Latihan E.2: Omzet per kategori barang per bulan dengan WITH ROLLUP (baris NULL dibiarkan tampil)
SELECT b.kategori_barang,
       DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       SUM(d.qty_detail_penjualan) AS total_qty,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.kategori_barang, DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;
