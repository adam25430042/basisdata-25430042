-- p13_view_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Tugas Mandiri Proyek: Klinik Bunda_AMF (klinik_042) | Modul 13: View per Peran
USE klinik_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- 1. Peran PENDAFTARAN: akses identitas & kontak pasien serta jadwal praktik aktif
CREATE OR REPLACE VIEW v_daftar_pasien AS
  SELECT id_pasien, no_rekam_medis, nama_pasien, jenis_kelamin_pasien,
         tanggal_lahir_pasien, alamat_pasien, no_hp_pasien
  FROM pasien;

CREATE OR REPLACE VIEW v_daftar_jadwal_dokter AS
  SELECT jp.id_jadwal, jp.hari_praktik, jp.jam_mulai_sesi,
         d.kode_dokter, d.nama_dokter,
         pl.kode_poli, pl.nama_poli, pl.tarif_konsultasi_poli
  FROM jadwal_praktik jp
  JOIN dokter d ON d.id_dokter = jp.id_dokter
  JOIN poli pl ON pl.id_poli = d.id_poli
  WHERE d.status_aktif_dokter = 'aktif';

-- 2. Peran OBAT: akses resep tanpa data kontak/medis sensitif & kelola obat aktif (WITH CHECK OPTION)
CREATE OR REPLACE VIEW v_obat_resep AS
  SELECT k.no_kunjungan, k.tanggal_kunjungan,
         p.no_rekam_medis, p.nama_pasien,
         o.kode_obat, o.nama_obat, o.kekuatan_obat, o.satuan_obat,
         dr.aturan_pakai, dr.jumlah_obat
  FROM detail_resep dr
  JOIN kunjungan k ON k.id_kunjungan = dr.id_kunjungan
  JOIN pasien p ON p.id_pasien = k.id_pasien
  JOIN obat o ON o.id_obat = dr.id_obat;

CREATE OR REPLACE VIEW v_obat_aktif AS
  SELECT id_obat, kode_obat, nama_obat, kekuatan_obat, satuan_obat,
         harga_satuan_obat, stok_obat, stok_minimum_obat, status_aktif_obat
  FROM obat
  WHERE status_aktif_obat = 'aktif'
  WITH CHECK OPTION;

CREATE OR REPLACE VIEW v_obat_menipis AS
  SELECT kode_obat, nama_obat, kekuatan_obat, satuan_obat, stok_obat, stok_minimum_obat
  FROM obat
  WHERE stok_obat < stok_minimum_obat AND status_aktif_obat = 'aktif'
  WITH CHECK OPTION;

-- 3. Peran KASIR: rincian tagihan & riwayat kuitansi (tanpa alamat/HP/tgl lahir/keluhan/diagnosa)
CREATE OR REPLACE VIEW v_kasir_tagihan AS
  SELECT k.id_kunjungan, k.no_kunjungan, k.tanggal_kunjungan,
         p.no_rekam_medis, p.nama_pasien, pl.nama_poli,
         k.biaya_konsultasi,
         COALESCE(SUM(dr.jumlah_obat * dr.harga_satuan_saat_kunjungan), 0) AS total_biaya_obat,
         k.biaya_konsultasi + COALESCE(SUM(dr.jumlah_obat * dr.harga_satuan_saat_kunjungan), 0) AS total_tagihan,
         pb.no_kuitansi, pb.jumlah_dibayar,
         CASE WHEN pb.id_pembayaran IS NULL THEN 'Belum Lunas' ELSE 'Lunas' END AS status_bayar
  FROM kunjungan k
  JOIN pasien p ON p.id_pasien = k.id_pasien
  JOIN poli pl ON pl.id_poli = k.id_poli
  LEFT JOIN detail_resep dr ON dr.id_kunjungan = k.id_kunjungan
  LEFT JOIN pembayaran pb ON pb.id_kunjungan = k.id_kunjungan
  GROUP BY k.id_kunjungan, k.no_kunjungan, k.tanggal_kunjungan,
           p.no_rekam_medis, p.nama_pasien, pl.nama_poli,
           k.biaya_konsultasi, pb.id_pembayaran, pb.no_kuitansi, pb.jumlah_dibayar;

CREATE OR REPLACE VIEW v_kasir_pembayaran AS
  SELECT pb.no_kuitansi, k.no_kunjungan, pb.tanggal_jam_bayar,
         pb.jumlah_dibayar, pt.nama_petugas AS nama_kasir
  FROM pembayaran pb
  JOIN kunjungan k ON k.id_kunjungan = pb.id_kunjungan
  JOIN petugas pt ON pt.id_petugas = pb.id_petugas;

-- 4. Peran ADMIN: agregasi operasional & pendapatan anonim (tanpa data pribadi pasien)
CREATE OR REPLACE VIEW v_admin_pendapatan_harian AS
  SELECT k.tanggal_kunjungan,
         COUNT(k.id_kunjungan) AS jumlah_kunjungan,
         SUM(k.biaya_konsultasi) AS total_konsultasi,
         COALESCE(SUM(pb.jumlah_dibayar), 0) AS total_terbayar
  FROM kunjungan k
  LEFT JOIN pembayaran pb ON pb.id_kunjungan = k.id_kunjungan
  GROUP BY k.tanggal_kunjungan;

CREATE OR REPLACE VIEW v_admin_kinerja_poli AS
  SELECT pl.kode_poli, pl.nama_poli,
         COUNT(DISTINCT k.id_kunjungan) AS jumlah_kunjungan,
         COALESCE(SUM(k.biaya_konsultasi), 0) AS total_jasa_konsultasi
  FROM poli pl
  LEFT JOIN kunjungan k ON k.id_poli = pl.id_poli
  GROUP BY pl.id_poli, pl.kode_poli, pl.nama_poli;

-- Pemeriksaan daftar view & DEFINER
SHOW FULL TABLES WHERE Table_type = 'VIEW';
SHOW CREATE VIEW v_obat_aktif\G

-- Uji penolakan WITH CHECK OPTION (dijalankan terpisah; diharapkan ERROR 1369):
-- UPDATE v_obat_aktif SET status_aktif_obat = 'nonaktif' WHERE kode_obat = 'OB-001';
