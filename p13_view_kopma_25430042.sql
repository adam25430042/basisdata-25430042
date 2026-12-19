-- p13_view_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 13: View & Peran
USE kopma_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- D.1.1 View kasir (tanpa kolom data pribadi no_hp_anggota)
CREATE OR REPLACE VIEW v_kasir_anggota AS
  SELECT id_anggota, no_anggota, nim_anggota, nama_anggota, status_anggota
  FROM anggota;

-- D.1.1 View gudang barang menipis dengan WITH CHECK OPTION
CREATE OR REPLACE VIEW v_barang_menipis AS
  SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
  FROM barang
  WHERE stok_barang < stok_min_barang
  WITH CHECK OPTION;

-- D.1.2 View kasir katalog barang (menyembunyikan harga beli / batas stok internal)
CREATE OR REPLACE VIEW v_kasir_barang AS
  SELECT id_barang, kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang
  FROM barang;

-- D.1.2 View ketua / laporan omzet harian (KI-01 Pertemuan 9)
CREATE OR REPLACE VIEW v_omzet_harian AS
  SELECT DATE(p.tgl_penjualan) AS tanggal,
         COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
         SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet_harian
  FROM penjualan p
  JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
  GROUP BY DATE(p.tgl_penjualan);

-- D.1.3 Pemeriksaan DEFINER view
SHOW CREATE VIEW v_kasir_anggota;
SELECT * FROM v_barang_menipis;
SELECT * FROM v_omzet_harian ORDER BY tanggal DESC LIMIT 5;

-- D.4 Uji penolakan WITH CHECK OPTION (dijalankan terpisah agar skrip tetap bersih; diharapkan ERROR 1369):
-- UPDATE v_barang_menipis SET stok_barang = 50 WHERE kode_barang = 'MKN-001';
