-- p14_transaksi_kopma_25430042.sql | Adam Maulana Firmansyah (25430042)
-- Basis data: kopma_042 | Parameter P = 7 (batas item P + 2 = 9)
-- Catatan: arsip skenario D.1-D.4 dan E.1-E.2 (jalankan terpisah per blok).
USE kopma_042;

-- === D.1a: Penjualan 10 Roti Cokelat (MKN-001) -> ROW_COUNT() = 0 -> ROLLBACK ===
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 50000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 10, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
UPDATE barang SET stok_barang = stok_barang - 10
WHERE kode_barang = 'MKN-001' AND stok_barang >= 10;
SELECT ROW_COUNT() AS baris_stok_berubah; -- 0: stok tidak cukup
ROLLBACK;

-- === D.1b: Ulangi qty 2 -> ROW_COUNT() = 1 -> COMMIT ===
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0900', '2026-11-01 09:00:00', 3, 4, 50000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 2, harga_jual_barang FROM barang WHERE kode_barang = 'MKN-001';
UPDATE barang SET stok_barang = stok_barang - 2
WHERE kode_barang = 'MKN-001' AND stok_barang >= 2;
SELECT ROW_COUNT() AS baris_stok_berubah; -- 1: stok cukup
COMMIT;

-- === D.2: Galat CHECK (ERROR 4025) tidak menutup transaksi ===
START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang - 10 WHERE kode_barang = 'MKN-001'; -- ERROR 4025
SELECT @@in_transaction AS transaksi_masih_aktif; -- 1
ROLLBACK;
SELECT @@in_transaction AS setelah_rollback; -- 0

-- === D.3: Simulasi listrik padam (2 jendela klien) ===
-- Jendela 1: START TRANSACTION; INSERT nota 'PJ-2611-0901' + detail ATK-001; lalu tutup paksa.
-- Jendela 2: SELECT * FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0901'; (hasil kosong).

-- === D.4a: DDL memicu commit implisit ===
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0902', '2026-11-01 10:00:00', 3, 4, 10000);
CREATE TABLE uji_commit (x INT); -- memicu implicit commit
ROLLBACK; -- nota PJ-2611-0902 tetap tersimpan
SELECT no_nota_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2611-0902';
DROP TABLE uji_commit;

-- === D.4b: SAVEPOINT ===
START TRANSACTION;
UPDATE barang SET stok_barang = stok_barang + 1 WHERE kode_barang = 'ATK-001';
SAVEPOINT sp_pulpen;
UPDATE barang SET stok_barang = stok_barang + 100 WHERE kode_barang = 'ATK-001';
ROLLBACK TO SAVEPOINT sp_pulpen;
COMMIT; -- stok ATK-001 hanya bertambah 1

-- === E.1a: Penerimaan PO sudah 'diterima' -> ROW_COUNT() = 0 -> ROLLBACK ===
START TRANSACTION;
UPDATE pembelian SET status_pembelian = 'diterima'
WHERE id_pembelian = 1 AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS baris_po_berubah; -- 0
ROLLBACK;

-- === E.1b: Penerimaan PO 'dipesan' -> 'diterima' + tambah stok -> COMMIT ===
INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, status_pembelian, id_pemasok, id_petugas)
VALUES ('FK-2026-099', '2026-11-01', 'dipesan', 1, 4);
SET @id_po := LAST_INSERT_ID();
INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
VALUES (@id_po, 1, 5, 3200.00), (@id_po, 9, 10, 3000.00);
START TRANSACTION;
UPDATE pembelian SET status_pembelian = 'diterima'
WHERE id_pembelian = @id_po AND status_pembelian = 'dipesan';
SELECT ROW_COUNT() AS baris_po_berubah; -- 1
UPDATE barang b JOIN detail_pembelian dp ON dp.id_barang = b.id_barang
SET b.stok_barang = b.stok_barang + dp.qty_detail_pembelian
WHERE dp.id_pembelian = @id_po;
SELECT ROW_COUNT() AS jumlah_barang_bertambah; -- 2
COMMIT;

-- === E.2a: Nota 3 barang (<= P + 2 = 9) -> COMMIT ===
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0910', '2026-11-01 11:00:00', 3, 4, 30000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang,
       CASE kode_barang WHEN 'ATK-001' THEN 2 WHEN 'ATK-002' THEN 1 WHEN 'ATK-003' THEN 3 END,
       harga_jual_barang
FROM barang WHERE kode_barang IN ('ATK-001','ATK-002','ATK-003');
SELECT COUNT(*) INTO @jml_item FROM detail_penjualan WHERE id_penjualan = @id;
UPDATE barang b JOIN detail_penjualan dp ON dp.id_barang = b.id_barang
SET b.stok_barang = b.stok_barang - dp.qty_detail_penjualan
WHERE dp.id_penjualan = @id AND b.stok_barang >= dp.qty_detail_penjualan;
SET @stok_ok := ROW_COUNT();
SELECT @jml_item AS jumlah_item, 9 AS batas_maks, @stok_ok AS baris_stok_berubah,
       (@jml_item <= 9 AND @stok_ok = @jml_item) AS boleh_commit; -- 1
COMMIT;

-- === E.2b: Nota 10 barang (> P + 2 = 9) -> ROLLBACK ===
START TRANSACTION;
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2611-0911', '2026-11-01 11:15:00', 3, 4, 100000);
SET @id := LAST_INSERT_ID();
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT @id, id_barang, 1, harga_jual_barang FROM barang ORDER BY id_barang LIMIT 10;
SELECT COUNT(*) INTO @jml_item FROM detail_penjualan WHERE id_penjualan = @id;
SELECT @jml_item AS jumlah_item, (7 + 2) AS batas_maks, (@jml_item <= 9) AS boleh_commit; -- 0
ROLLBACK;