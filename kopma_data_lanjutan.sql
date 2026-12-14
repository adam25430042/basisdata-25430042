-- kopma_data_lanjutan.sql | Dataset Lanjutan Kopma (Pertemuan 09 - 16)
-- Mahasiswa: Adam Maulana Firmansyah (25430042) | Basis Data: kopma_042
USE kopma_042;
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE detail_pembelian;
TRUNCATE TABLE detail_penjualan;
TRUNCATE TABLE pembelian;
TRUNCATE TABLE penjualan;
TRUNCATE TABLE pemasok;
TRUNCATE TABLE barang;
TRUNCATE TABLE anggota;
TRUNCATE TABLE petugas;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Petugas (5 baris) & Pemasok (2 baris)
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('K01', 'Dimas', 'kasir'), ('K02', 'Sari', 'kasir'), ('K03', 'Rina', 'kasir'),
  ('G01', 'Joko', 'gudang'), ('P01', 'Ketua Kopma', 'ketua');

INSERT INTO pemasok (kode_pemasok, nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
  ('PM-01', 'CV Mitra Alat Tulis', '0721700111', 'Jl. Teuku Umar No. 18, Bandar Lampung'),
  ('PM-02', 'PT Sari Pangan Nusantara', '0721700222', 'Jl. Soekarno Hatta Km. 5, Bandar Lampung');

-- 2. Barang (12 baris; ATK-001 harga baru Rp4.500 per 15 Okt 2026)
INSERT INTO barang (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang, stok_min_barang) VALUES
  ('ATK-001', 'Pulpen Gel 0.5', 'ATK', 4500.00, 120, 20),
  ('ATK-002', 'Buku Tulis 58', 'ATK', 6500.00, 80, 20),
  ('ATK-003', 'Pensil 2B', 'ATK', 3000.00, 95, 20),
  ('ATK-004', 'Penghapus Karet', 'ATK', 2000.00, 60, 15),
  ('ATK-005', 'Spidol Papan Tulis', 'ATK', 8500.00, 18, 10),
  ('MNM-001', 'Air Mineral 600', 'minuman', 4000.00, 48, 24),
  ('MNM-002', 'Teh Botol 350', 'minuman', 5000.00, 40, 15),
  ('MNM-003', 'Kopi Susu Kaleng', 'minuman', 7000.00, 25, 12),
  ('MKN-001', 'Roti Cokelat', 'makanan', 5000.00, 6, 10),
  ('MKN-002', 'Biskuit Gandum', 'makanan', 7500.00, 30, 10),
  ('MKN-003', 'Keripik Singkong', 'makanan', 6000.00, 22, 10),
  ('MKN-004', 'Wafer Cokelat', 'makanan', 10000.00, 14, 8);

-- 3. Anggota (12 baris: 10 aktif, 2 nonaktif)
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, status_anggota, tgl_daftar_anggota) VALUES
  ('A-0457', '2543001101', 'Rina Amelia', 'Sistem Informasi', '081234560001', 'aktif', '2025-09-01'),
  ('A-0312', '2543001102', 'Dimas Pratama', 'Informatika', '081234560002', 'aktif', '2025-09-05'),
  ('A-0105', '2343009901', 'Fajar Nugroho', 'Manajemen', '081234560003', 'nonaktif', '2024-02-15'),
  ('A-0108', '2343009902', 'Nadia Putri', 'Akuntansi', '081234560004', 'nonaktif', '2024-08-20'),
  ('A-0501', '2543001103', 'Aulia Rahman', 'Sistem Informasi', '081234560005', 'aktif', '2025-09-10'),
  ('A-0502', '2543001104', 'Bima Sakti', 'Informatika', '081234560006', 'aktif', '2025-09-12'),
  ('A-0503', '2543001105', 'Citra Lestari', 'Manajemen', '081234560007', 'aktif', '2025-10-02'),
  ('A-0504', '2543001106', 'Deni Kurniawan', 'Akuntansi', '081234560008', 'aktif', '2025-10-15'),
  ('A-0505', '2543001107', 'Eka Putri Sari', 'Sistem Informasi', '081234560009', 'aktif', '2026-02-10'),
  ('A-0506', '2543001108', 'Farhan Maulana', 'Informatika', '081234560010', 'aktif', '2026-03-04'),
  ('A-0507', '2543001109', 'Gita Permata', 'Manajemen', '081234560011', 'aktif', '2026-08-18'),
  ('A-0508', '2543001110', 'Hafiz Alfarizi', 'Akuntansi', '081234560012', 'aktif', '2026-08-25');

-- 4. Penjualan September 2026 (39 nota, total omzet kotor Rp691.000,00)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan, persen_diskon_penjualan, poin_didapat, poin_ditukar) VALUES
  ('PJ-2609-0001', '2026-09-02 08:15:00', 1, 1, 20000.00, 5, 1, 0),
  ('PJ-2609-0002', '2026-09-02 10:30:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0003', '2026-09-03 09:10:00', 1, 2, 30000.00, 5, 2, 0),
  ('PJ-2609-0004', '2026-09-04 11:00:00', 3, NULL, 15000.00, 0, 0, 0),
  ('PJ-2609-0005', '2026-09-05 13:20:00', 1, 5, 30000.00, 5, 2, 0),
  ('PJ-2609-0006', '2026-09-07 09:45:00', 2, 6, 25000.00, 5, 1, 0),
  ('PJ-2609-0142', '2026-09-24 10:15:00', 3, 1, 35000.00, 5, 2, 0),
  ('PJ-2609-0008', '2026-09-08 10:00:00', 1, 7, 20000.00, 5, 1, 0),
  ('PJ-2609-0009', '2026-09-09 14:10:00', 2, 8, 30000.00, 5, 1, 0),
  ('PJ-2609-0010', '2026-09-10 09:30:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0011', '2026-09-11 08:40:00', 1, 9, 25000.00, 5, 1, 0),
  ('PJ-2609-0012', '2026-09-11 13:15:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0013', '2026-09-12 09:20:00', 3, 10, 20000.00, 5, 1, 0),
  ('PJ-2609-0014', '2026-09-12 15:05:00', 1, 3, 20000.00, 0, 0, 0),
  ('PJ-2609-0015', '2026-09-14 10:10:00', 2, 11, 25000.00, 5, 1, 0),
  ('PJ-2609-0016', '2026-09-14 14:40:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0017', '2026-09-15 09:05:00', 3, 12, 20000.00, 5, 1, 0),
  ('PJ-2609-0018', '2026-09-15 16:00:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0019', '2026-09-16 10:25:00', 1, 1, 25000.00, 5, 1, 0),
  ('PJ-2609-0020', '2026-09-16 14:50:00', 3, 4, 20000.00, 0, 0, 0),
  ('PJ-2609-0021', '2026-09-17 09:15:00', 1, 2, 25000.00, 5, 1, 0),
  ('PJ-2609-0022', '2026-09-17 13:30:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0023', '2026-09-18 10:45:00', 1, 5, 20000.00, 5, 1, 0),
  ('PJ-2609-0024', '2026-09-18 15:20:00', 3, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0025', '2026-09-19 09:50:00', 2, 6, 25000.00, 5, 1, 0),
  ('PJ-2609-0026', '2026-09-21 10:10:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0027', '2026-09-21 14:35:00', 2, 7, 20000.00, 5, 1, 0),
  ('PJ-2609-0028', '2026-09-22 09:40:00', 3, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0029', '2026-09-22 15:10:00', 1, 8, 25000.00, 5, 1, 0),
  ('PJ-2609-0030', '2026-09-23 11:20:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0031', '2026-09-25 09:00:00', 1, 9, 20000.00, 5, 1, 0),
  ('PJ-2609-0032', '2026-09-25 13:45:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0033', '2026-09-26 10:15:00', 3, 10, 20000.00, 5, 1, 0),
  ('PJ-2609-0034', '2026-09-28 09:30:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0035', '2026-09-28 14:20:00', 2, 11, 20000.00, 5, 1, 0),
  ('PJ-2609-0036', '2026-09-29 10:50:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0037', '2026-09-29 15:30:00', 3, 12, 20000.00, 5, 1, 0),
  ('PJ-2609-0038', '2026-09-30 10:10:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2609-0039', '2026-09-30 15:40:00', 2, 9, 25000.00, 5, 2, 0);

-- 5. Penjualan Oktober 2026 (36 nota, total omzet kotor Rp507.500,00)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan, persen_diskon_penjualan, poin_didapat, poin_ditukar) VALUES
  ('PJ-2610-0040', '2026-10-01 09:10:00', 1, 1, 20000.00, 5, 1, 0),
  ('PJ-2610-0041', '2026-10-02 10:30:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0042', '2026-10-05 08:45:00', 3, 2, 20000.00, 5, 1, 0),
  ('PJ-2610-0043', '2026-10-07 13:20:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0044', '2026-10-10 09:50:00', 2, 5, 20000.00, 5, 1, 0),
  ('PJ-2610-0045', '2026-10-12 14:15:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0046', '2026-10-15 08:30:00', 3, 6, 20000.00, 5, 1, 0),
  ('PJ-2610-0047', '2026-10-16 10:15:00', 1, 10, 25000.00, 5, 1, 0),
  ('PJ-2610-0048', '2026-10-17 11:20:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0049', '2026-10-18 09:05:00', 1, 7, 20000.00, 5, 1, 0),
  ('PJ-2610-0050', '2026-10-19 10:40:00', 2, NULL, 15000.00, 0, 0, 0),
  ('PJ-2610-0051', '2026-10-19 14:55:00', 3, 8, 20000.00, 5, 1, 0),
  ('PJ-2610-0052', '2026-10-20 09:25:00', 1, 3, 15000.00, 0, 0, 0),
  ('PJ-2610-0053', '2026-10-20 15:10:00', 2, 9, 20000.00, 5, 1, 0),
  ('PJ-2610-0054', '2026-10-21 10:00:00', 1, NULL, 15000.00, 0, 0, 0),
  ('PJ-2610-0055', '2026-10-22 08:50:00', 3, 11, 20000.00, 5, 1, 0),
  ('PJ-2610-0056', '2026-10-22 13:40:00', 2, NULL, 15000.00, 0, 0, 0),
  ('PJ-2610-0057', '2026-10-23 09:35:00', 1, 12, 20000.00, 5, 1, 0),
  ('PJ-2610-0058', '2026-10-24 11:15:00', 2, NULL, 15000.00, 0, 0, 0),
  ('PJ-2610-0059', '2026-10-24 15:30:00', 1, 1, 20000.00, 5, 1, 0),
  ('PJ-2610-0060', '2026-10-25 10:20:00', 3, 4, 15000.00, 0, 0, 0),
  ('PJ-2610-0061', '2026-10-26 08:40:00', 1, 2, 20000.00, 5, 1, 0),
  ('PJ-2610-0062', '2026-10-26 13:10:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0063', '2026-10-27 09:15:00', 3, 5, 20000.00, 5, 1, 0),
  ('PJ-2610-0064', '2026-10-27 14:45:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0065', '2026-10-28 09:50:00', 2, 6, 20000.00, 5, 1, 0),
  ('PJ-2610-0066', '2026-10-28 15:05:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0067', '2026-10-29 08:30:00', 3, 7, 20000.00, 5, 1, 0),
  ('PJ-2610-0068', '2026-10-29 12:40:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0069', '2026-10-29 16:10:00', 1, 8, 20000.00, 5, 1, 0),
  ('PJ-2610-0070', '2026-10-30 09:00:00', 2, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0071', '2026-10-30 11:30:00', 3, 9, 20000.00, 5, 1, 0),
  ('PJ-2610-0072', '2026-10-30 14:20:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0073', '2026-10-31 09:45:00', 2, 10, 20000.00, 5, 1, 0),
  ('PJ-2610-0074', '2026-10-31 13:15:00', 1, NULL, 20000.00, 0, 0, 0),
  ('PJ-2610-0075', '2026-10-31 16:45:00', 1, 12, 25000.00, 5, 1, 0);

-- 6. Detail Penjualan September (id_penjualan 1..39 -> total Rp691.000,00)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES
  (1, 1, 2, 4000.00), (1, 6, 2, 4000.00),
  (2, 2, 2, 6500.00), (2, 7, 1, 5000.00),
  (3, 10, 2, 7500.00), (3, 8, 1, 7000.00),
  (4, 3, 3, 3000.00), (4, 4, 2, 2000.00),
  (5, 9, 3, 5000.00), (5, 6, 2, 4000.00),
  (6, 11, 2, 6000.00), (6, 7, 1, 5000.00),
  (7, 1, 3, 4000.00), (7, 2, 2, 6500.00), (7, 6, 1, 4000.00),
  (8, 5, 2, 8500.00),
  (9, 10, 2, 7500.00), (9, 7, 1, 5000.00),
  (10, 1, 3, 4000.00), (10, 7, 1, 5000.00);

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 2, 2, 6500.00 FROM penjualan WHERE id_penjualan BETWEEN 11 AND 20;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 7, 1, 5000.00 FROM penjualan WHERE id_penjualan BETWEEN 11 AND 20;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 10, 1, 7500.00 FROM penjualan WHERE id_penjualan BETWEEN 21 AND 30;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 2, 1, 6500.00 FROM penjualan WHERE id_penjualan BETWEEN 21 AND 30;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 3, 1, 3000.00 FROM penjualan WHERE id_penjualan BETWEEN 21 AND 30;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 11, 2, 6000.00 FROM penjualan WHERE id_penjualan BETWEEN 31 AND 38;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 1, 1, 4000.00 FROM penjualan WHERE id_penjualan BETWEEN 31 AND 38;

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES
  (39, 8, 3, 7000.00);

-- 7. Detail Penjualan Oktober (id_penjualan 40..75 -> total Rp507.500,00; Roti Cokelat=18, Penghapus=15)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 9, 1, 5000.00 FROM penjualan WHERE id_penjualan BETWEEN 40 AND 57;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 4, 1, 2000.00 FROM penjualan WHERE id_penjualan BETWEEN 58 AND 72;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 2, 1, 6500.00 FROM penjualan WHERE id_penjualan BETWEEN 40 AND 53;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 8, 1, 7000.00 FROM penjualan WHERE id_penjualan BETWEEN 54 AND 66;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 1, 1, 4000.00 FROM penjualan WHERE id_penjualan BETWEEN 40 AND 45;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 1, 1, 4500.00 FROM penjualan WHERE id_penjualan BETWEEN 46 AND 51;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 10, 1, 7500.00 FROM penjualan WHERE id_penjualan BETWEEN 64 AND 75;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 11, 1, 6000.00 FROM penjualan WHERE id_penjualan BETWEEN 67 AND 72;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT id_penjualan, 3, 2, 3000.00 FROM penjualan WHERE id_penjualan BETWEEN 73 AND 74;
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan) VALUES
  (75, 6, 2, 4000.00), (75, 5, 1, 8500.00);
-- 8. Data Pembelian Pemasok (melengkapi seluruh 8 tabel Kopma)
INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, id_pemasok, id_petugas, status_pembelian) VALUES
  ('FK-2026-001', '2026-09-01', 1, 4, 'diterima'),
  ('FK-2026-002', '2026-10-14', 1, 4, 'diterima');

INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian) VALUES
  (1, 1, 100, 2800.00),
  (2, 1, 100, 3200.00);

