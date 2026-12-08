-- ============================================================================
-- Modul 6: Mengisi, Mengubah, dan Menguji Data dengan DML (Kasus Kopma)
-- Berkas : p06_data_kopma_25430042.sql
-- Akun   : mhs_042@localhost | Basis Data: kopma_042
-- ============================================================================

USE kopma_042;
SET SESSION sql_safe_updates = 1;

-- ----------------------------------------------------------------------------
-- D.1 Mengisi Data Induk (Petugas, Barang, Anggota, Pemasok)
-- ----------------------------------------------------------------------------
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('K01', 'Dimas', 'kasir'),
  ('K02', 'Sari', 'kasir'),
  ('K03', 'Rina', 'kasir'),
  ('G01', 'Joko', 'gudang'),
  ('P01', 'Ketua Kopma', 'ketua');

INSERT INTO barang (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang, stok_min_barang) VALUES
  ('ATK-001', 'Pulpen Gel 0.5', 'ATK', 4000.00, 120, 20),
  ('ATK-002', 'Buku Tulis 58', 'ATK', 6500.00, 80, 20),
  ('MNM-001', 'Air Mineral 600', 'minuman', 4000.00, 48, 24),
  ('MKN-001', 'Roti Cokelat', 'makanan', 5000.00, 6, 10),
  ('MKN-002', 'Biskuit Gandum', 'makanan', 7500.00, 30, 10);

INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota, status_anggota) VALUES
  ('A-0457', '2543001101', 'Rina Amelia', 'Sistem Informasi', '081234560001', '2025-09-01', 'aktif'),
  ('A-0312', '2543001102', 'Dimas Pratama', 'Informatika', '081234560002', '2025-09-05', 'aktif'),
  ('A-0105', '2343009901', 'Fajar Nugroho', 'Manajemen', '081234560003', '2024-02-15', 'nonaktif'),
  ('A-0108', '2343009902', 'Nadia Putri', 'Akuntansi', '081234560004', '2024-08-20', 'nonaktif');

INSERT INTO pemasok (kode_pemasok, nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
  ('PM-01', 'CV Mitra Alat Tulis', '0721700111', 'Jl. Teuku Umar No. 18, Bandar Lampung'),
  ('PM-02', 'PT Sari Pangan Nusantara', '0721700222', 'Jl. Soekarno Hatta Km. 5, Bandar Lampung');

-- ----------------------------------------------------------------------------
-- D.2 Mencatat Nota Penjualan & Data Pembelian
-- ----------------------------------------------------------------------------
-- Nota 1: PJ-2609-0142 (Rina Amelia A-0457, kasir Rina K03)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan, persen_diskon_penjualan, poin_didapat, poin_ditukar)
SELECT 'PJ-2609-0142', '2026-09-24 10:15:00', p.id_petugas, a.id_anggota, 30000.00, 5, 2, 0
FROM petugas p, anggota a
WHERE p.kode_petugas = 'K03' AND a.no_anggota = 'A-0457';

-- Rincian 3 barang pada PJ-2609-0142 memakai INSERT ... SELECT (AB-04)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 3, b.harga_jual_barang
FROM penjualan pj, barang b
WHERE pj.no_nota_penjualan = 'PJ-2609-0142' AND b.kode_barang = 'ATK-001';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang
FROM penjualan pj, barang b
WHERE pj.no_nota_penjualan = 'PJ-2609-0142' AND b.kode_barang = 'ATK-002';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang
FROM penjualan pj, barang b
WHERE pj.no_nota_penjualan = 'PJ-2609-0142' AND b.kode_barang = 'MNM-001';

-- Pengurangan stok sesuai qty PJ-2609-0142
UPDATE barang SET stok_barang = stok_barang - 3 WHERE id_barang = 1; -- 120 -> 117
UPDATE barang SET stok_barang = stok_barang - 2 WHERE id_barang = 2; -- 80 -> 78
UPDATE barang SET stok_barang = stok_barang - 1 WHERE id_barang = 3; -- 48 -> 47

-- Nota 2: Nota historis anggota A-0105 (agar E.1 membuktikan A-0105 tidak terhapus)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan, persen_diskon_penjualan, poin_didapat, poin_ditukar)
SELECT 'PJ-2405-0010', '2024-05-10 09:30:00', p.id_petugas, a.id_anggota, 10000.00, 5, 1, 0
FROM petugas p, anggota a
WHERE p.kode_petugas = 'K01' AND a.no_anggota = 'A-0105';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang
FROM penjualan pj, barang b
WHERE pj.no_nota_penjualan = 'PJ-2405-0010' AND b.kode_barang = 'MKN-001';

UPDATE barang SET stok_barang = stok_barang - 2 WHERE id_barang = 4; -- 6 -> 4

-- Nota 3: Nota uji sementara (akan dihapus pada D.3 untuk menguji ON DELETE CASCADE)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan, persen_diskon_penjualan, poin_didapat, poin_ditukar)
SELECT 'PJ-2609-0143', '2026-09-24 11:00:00', p.id_petugas, NULL, 10000.00, 0, 0, 0
FROM petugas p
WHERE p.kode_petugas = 'K02';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang
FROM penjualan pj, barang b
WHERE pj.no_nota_penjualan = 'PJ-2609-0143' AND b.kode_barang = 'ATK-001';

-- Data Pembelian dari Pemasok (melengkapi seluruh 8 tabel Kopma)
INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, id_pemasok, id_petugas, status_pembelian)
SELECT 'FK-2026-001', '2026-09-20', pm.id_pemasok, pt.id_petugas, 'diterima'
FROM pemasok pm, petugas pt
WHERE pm.kode_pemasok = 'PM-01' AND pt.kode_petugas = 'G01';

INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, id_pemasok, id_petugas, status_pembelian)
SELECT 'FK-2026-002', '2026-09-24', pm.id_pemasok, pt.id_petugas, 'dipesan'
FROM pemasok pm, petugas pt
WHERE pm.kode_pemasok = 'PM-02' AND pt.kode_petugas = 'G01';

INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
SELECT pb.id_pembelian, b.id_barang, 50, 2800.00
FROM pembelian pb, barang b
WHERE pb.no_faktur_pembelian = 'FK-2026-001' AND b.kode_barang = 'ATK-001';

INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
SELECT pb.id_pembelian, b.id_barang, 30, 3500.00
FROM pembelian pb, barang b
WHERE pb.no_faktur_pembelian = 'FK-2026-002' AND b.kode_barang = 'MKN-001';

-- ----------------------------------------------------------------------------
-- D.3 Mengubah dan Menghapus dengan Aman (Mode Safe Updates)
-- ----------------------------------------------------------------------------
UPDATE barang
SET harga_jual_barang = harga_jual_barang * 1.1
WHERE kategori_barang = 'ATK' AND id_barang > 0;

-- Menghapus nota uji ketiga (id_penjualan = 3); detail_penjualan ikut terhapus (CASCADE)
DELETE FROM penjualan WHERE id_penjualan = 3;

-- ----------------------------------------------------------------------------
-- E.1 Latihan: Arsipkan Anggota Nonaktif Daftar < 2025 Tanpa Riwayat Penjualan
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS anggota_arsip;
CREATE TABLE anggota_arsip LIKE anggota;

INSERT INTO anggota_arsip
SELECT * FROM anggota
WHERE status_anggota = 'nonaktif'
  AND tgl_daftar_anggota < '2025-01-01';

DELETE a
FROM anggota a
LEFT JOIN penjualan pj ON pj.id_anggota = a.id_anggota
WHERE a.id_anggota > 0
  AND a.status_anggota = 'nonaktif'
  AND a.tgl_daftar_anggota < '2025-01-01'
  AND pj.id_penjualan IS NULL;


-- ----------------------------------------------------------------------------
-- E.2 Latihan: Naikkan Harga Kategori Makanan 5% Dibulatkan ke Ratusan Terdekat
-- ----------------------------------------------------------------------------
UPDATE barang
SET harga_jual_barang = ROUND((harga_jual_barang * 1.05) / 100) * 100
WHERE kategori_barang = 'makanan' AND id_barang > 0;
