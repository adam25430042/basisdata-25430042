-- p14_transaksi_25430042.sql | Adam Maulana Firmansyah (25430042)
-- Proyek: Klinik Bunda_AMF (klinik_042) | Parameter P = 7
-- Batas maksimal jenis obat: P + 2 = 9 | Diskon kontrol ulang <= 7 hari: 7%
-- Catatan: Skenario 1 mengubah KJ-0071 dan dijalankan satu kali pada data P6+.
USE klinik_042;

-- === SKENARIO 1 (COMMIT): Penyelesaian pemeriksaan, resep & pembayaran KJ-0071 ===
SELECT id_obat, kode_obat, stok_obat AS stok_awal FROM obat WHERE id_obat IN (3, 4);

START TRANSACTION;
SELECT (k.tanggal_kunjungan <= CURDATE()),
       (p.tanggal_lahir_pasien <= CURDATE()),
       (d.status_aktif_dokter = 'aktif'),
       (k.id_poli = d.id_poli)
INTO @tgl_ok, @tgl_lahir_ok, @dokter_aktif, @poli_cocok
FROM kunjungan k
JOIN pasien p ON p.id_pasien = k.id_pasien
JOIN jadwal_praktik jp ON jp.id_jadwal = k.id_jadwal
JOIN dokter d ON d.id_dokter = jp.id_dokter
WHERE k.id_kunjungan = 71;

UPDATE kunjungan
SET diagnosa = 'Kontrol kehamilan trimester 2, kondisi stabil'
WHERE id_kunjungan = 71 AND diagnosa IS NULL;
SET @diag_ok := ROW_COUNT();

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT 71, id_obat,
       CASE id_obat WHEN 3 THEN '1x1 sesudah makan' WHEN 4 THEN '1x1 pagi hari' END,
       10, harga_satuan_obat
FROM obat WHERE id_obat IN (3, 4);
SET @item_baru := ROW_COUNT();

SELECT COUNT(*) INTO @jml_obat FROM detail_resep WHERE id_kunjungan = 71;

UPDATE obat o
JOIN detail_resep dr ON dr.id_obat = o.id_obat
SET o.stok_obat = o.stok_obat - dr.jumlah_obat
WHERE dr.id_kunjungan = 71
  AND o.status_aktif_obat = 'aktif'
  AND o.stok_obat >= dr.jumlah_obat;
SET @stok_ok := ROW_COUNT();

SELECT biaya_konsultasi INTO @biaya_konsul FROM kunjungan WHERE id_kunjungan = 71;
SELECT COUNT(*) INTO @ada_kontrol
FROM kunjungan k_lalu
JOIN kunjungan k_kini ON k_kini.id_kunjungan = 71
WHERE k_lalu.id_pasien = k_kini.id_pasien
  AND k_lalu.id_poli = k_kini.id_poli
  AND k_lalu.tanggal_kunjungan < k_kini.tanggal_kunjungan
  AND DATEDIFF(k_kini.tanggal_kunjungan, k_lalu.tanggal_kunjungan) <= 7;
SELECT COALESCE(SUM(jumlah_obat * harga_satuan_saat_kunjungan), 0) INTO @total_obat
FROM detail_resep WHERE id_kunjungan = 71;
SET @diskon_konsul := IF(@ada_kontrol > 0, ROUND(@biaya_konsul * 0.07, 2), 0.00);
SET @total_tagihan := (@biaya_konsul - @diskon_konsul) + @total_obat;

INSERT INTO pembayaran (no_kuitansi, id_kunjungan, id_petugas, tanggal_jam_bayar, jumlah_dibayar)
VALUES ('KW-2611-0071', 71, 3, '2026-11-05 16:30:00', @total_tagihan);

SELECT @@in_transaction AS dalam_trx, @tgl_ok AS tgl_ok, @tgl_lahir_ok AS tgl_lahir_ok,
       @dokter_aktif AS dokter_aktif, @poli_cocok AS poli_cocok, @diag_ok AS diag_ok,
       @jml_obat AS jml_obat, @stok_ok AS baris_stok_berubah,
       @diskon_konsul AS diskon_7pct, @total_tagihan AS total_tagihan,
       (@tgl_ok = 1 AND @tgl_lahir_ok = 1 AND @dokter_aktif = 1 AND @poli_cocok = 1
        AND @diag_ok = 1 AND @jml_obat <= 9 AND @stok_ok = @item_baru) AS boleh_commit;
COMMIT;

SELECT id_obat, kode_obat, stok_obat AS stok_akhir FROM obat WHERE id_obat IN (3, 4);
SELECT no_kuitansi, id_kunjungan, id_petugas, jumlah_dibayar FROM pembayaran WHERE id_kunjungan = 71;

-- === SKENARIO 2 (ROLLBACK): Obat ke-10 pada KJ-0014 (melanggar AB-05 / UJ-K12) ===
SELECT o.id_obat INTO @obat_ke10
FROM obat o
WHERE NOT EXISTS (SELECT 1 FROM detail_resep dr WHERE dr.id_kunjungan = 14 AND dr.id_obat = o.id_obat)
ORDER BY o.id_obat LIMIT 1;

START TRANSACTION;
INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT 14, id_obat, '2x1 sesudah makan', 1, harga_satuan_obat
FROM obat WHERE id_obat = @obat_ke10;
SELECT COUNT(*) INTO @jml_obat_14 FROM detail_resep WHERE id_kunjungan = 14;
UPDATE obat SET stok_obat = stok_obat - 1
WHERE id_obat = @obat_ke10 AND status_aktif_obat = 'aktif' AND stok_obat >= 1;
SET @stok_ok_14 := ROW_COUNT();
SELECT @@in_transaction AS dalam_trx, @obat_ke10 AS id_obat_ke10,
       @jml_obat_14 AS jml_obat, 9 AS batas_maks, @stok_ok_14 AS baris_stok_berubah,
       (@jml_obat_14 <= 9 AND @stok_ok_14 = 1) AS boleh_commit;
ROLLBACK;
SELECT COUNT(*) AS jml_obat_kj14_akhir FROM detail_resep WHERE id_kunjungan = 14;

-- === SKENARIO 3 (ROLLBACK): Stok OB-008 tidak cukup pada KJ-0072 (melanggar AB-07) ===
START TRANSACTION;
UPDATE kunjungan SET diagnosa = 'Maag akut (uji rollback)' WHERE id_kunjungan = 72 AND diagnosa IS NULL;
INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT 72, id_obat, '3x1 sebelum makan', 20, harga_satuan_obat FROM obat WHERE id_obat = 8;
UPDATE obat SET stok_obat = stok_obat - 20
WHERE id_obat = 8 AND status_aktif_obat = 'aktif' AND stok_obat >= 20;
SET @stok_ok_72 := ROW_COUNT();
SELECT @@in_transaction AS dalam_trx, @stok_ok_72 AS baris_stok_berubah,
       (@stok_ok_72 = 1) AS boleh_commit;
ROLLBACK;
SELECT id_kunjungan, diagnosa FROM kunjungan WHERE id_kunjungan = 72;
SELECT kode_obat, stok_obat FROM obat WHERE id_obat = 8;

-- === SKENARIO 4 (ROLLBACK): Poli beda & tanggal masa depan (melanggar AB-04 & utang P5) ===
START TRANSACTION;
INSERT INTO kunjungan (no_kunjungan, tanggal_kunjungan, id_pasien, id_jadwal, id_poli, id_petugas, keluhan, diagnosa, biaya_konsultasi)
VALUES ('KJ-9901', DATE_ADD(CURDATE(), INTERVAL 10 DAY), 9, 8, 1, 1, 'Uji validasi poli', NULL, 50000.00);
SET @id_kj := LAST_INSERT_ID();
SELECT (k.tanggal_kunjungan <= CURDATE()), (k.id_poli = d.id_poli)
INTO @tgl_ok_4, @poli_cocok_4
FROM kunjungan k
JOIN jadwal_praktik jp ON jp.id_jadwal = k.id_jadwal
JOIN dokter d ON d.id_dokter = jp.id_dokter
WHERE k.id_kunjungan = @id_kj;
SELECT @@in_transaction AS dalam_trx, @tgl_ok_4 AS tgl_ok, @poli_cocok_4 AS poli_cocok,
       (@tgl_ok_4 = 1 AND @poli_cocok_4 = 1) AS boleh_commit;
ROLLBACK;
SELECT * FROM kunjungan WHERE no_kunjungan = 'KJ-9901';