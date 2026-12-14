-- ============================================================================
-- Modul 6: Mengisi Data Sampel Proyek Klinik Bunda_AMF (Parameter P = 7)
-- Berkas : p06_data_25430042.sql
-- Akun   : dev_042@localhost | Basis Data: klinik_042
-- ============================================================================

-- USE klinik_042; (mengikuti basis data aktif pada sesi)
SET SESSION sql_safe_updates = 1;

-- ----------------------------------------------------------------------------
-- 1. Tabel Induk: poli (5 baris)
-- ----------------------------------------------------------------------------
INSERT INTO poli (kode_poli, nama_poli, tarif_konsultasi_poli) VALUES
  ('PL-01', 'Poli Umum', 50000.00),
  ('PL-02', 'Poli Kandungan', 75000.00),
  ('PL-03', 'Poli Anak', 65000.00),
  ('PL-04', 'Poli Gigi', 60000.00),
  ('PL-05', 'Poli Penyakit Dalam', 70000.00);

-- ----------------------------------------------------------------------------
-- 2. Tabel Induk: petugas (5 baris)
-- ----------------------------------------------------------------------------
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('PT-01', 'Adil Kurniawan', 'pendaftaran'),
  ('PT-02', 'Lisa Permata', 'obat'),
  ('PT-03', 'Ajeng Wulandari', 'kasir'),
  ('PT-04', 'Sofian Pratama', 'admin'),
  ('PT-05', 'Dewi Anggraini', 'pendaftaran');

-- ----------------------------------------------------------------------------
-- 3. Tabel Induk: pasien (12 baris, format RM-xxxxx 8 karakter)
-- ----------------------------------------------------------------------------
INSERT INTO pasien (no_rekam_medis, nama_pasien, jenis_kelamin_pasien, tanggal_lahir_pasien, alamat_pasien, no_hp_pasien) VALUES
  ('RM-00001', 'Siti Rahmawati', 'Perempuan', '1995-03-12', 'Jl. Melati No. 5, Terbanggi Besar', '081234500001'),
  ('RM-00002', 'Dewi Lestari', 'Perempuan', '1992-07-19', 'Jl. Anggrek No. 12, Bandar Jaya', '081234500002'),
  ('RM-00003', 'Rizki Ramadhan', 'Laki-laki', '1988-11-04', 'Jl. Ahmad Yani No. 24, Metro', '081234500003'),
  ('RM-00004', 'Nabila Khairunnisa', 'Perempuan', '2021-05-14', 'Jl. Kenanga No. 8, Gunung Sugih', '081234500004'),
  ('RM-00005', 'Hendra Saputra', 'Laki-laki', '1984-01-28', 'Jl. Sudirman No. 41, Bandar Lampung', '081234500005'),
  ('RM-00006', 'Fitriani Handayani', 'Perempuan', '1997-09-09', 'Jl. Mawar No. 3, Terbanggi Besar', '081234500006'),
  ('RM-00007', 'Arif Hidayat', 'Laki-laki', '1979-12-22', 'Jl. Diponegoro No. 17, Bandar Lampung', '081234500007'),
  ('RM-00008', 'Intan Maharani', 'Perempuan', '1994-04-03', 'Jl. Kartini No. 19, Metro', '081234500008'),
  ('RM-00009', 'Muhammad Alfarizi', 'Laki-laki', '2022-08-30', 'Jl. Cempaka No. 11, Bandar Jaya', '081234500009'),
  ('RM-00010', 'Ratna Sari Dewi', 'Perempuan', '1990-06-15', 'Jl. Flamboyan No. 7, Gunung Sugih', '081234500010'),
  ('RM-00011', 'Bagas Prasetyo', 'Laki-laki', '1999-10-27', 'Jl. Teuku Umar No. 33, Bandar Lampung', '081234500011'),
  ('RM-00012', 'Ayu Puspitasari', 'Perempuan', '1996-02-18', 'Jl. Dahlia No. 14, Terbanggi Besar', '081234500012');

-- ----------------------------------------------------------------------------
-- 4. Tabel Induk: obat (10 baris; OB-008 & OB-009 stok menipis KI-05; OB-010 nonaktif AB-12)
-- ----------------------------------------------------------------------------
INSERT INTO obat (kode_obat, nama_obat, kekuatan_obat, satuan_obat, harga_satuan_obat, stok_obat, stok_minimum_obat, status_aktif_obat) VALUES
  ('OB-001', 'Paracetamol', '500 mg', 'tablet', 500.00, 150, 30, 'aktif'),
  ('OB-002', 'Amoxicillin', '500 mg', 'kapsul', 1500.00, 100, 25, 'aktif'),
  ('OB-003', 'Vitamin C', '50 mg', 'tablet', 1000.00, 120, 30, 'aktif'),
  ('OB-004', 'Asam Folat', '400 mcg', 'tablet', 1200.00, 90, 20, 'aktif'),
  ('OB-005', 'Paracetamol Sirup', '60 ml', 'botol', 12000.00, 45, 10, 'aktif'),
  ('OB-006', 'Asam Mefenamat', '500 mg', 'kaplet', 1500.00, 80, 20, 'aktif'),
  ('OB-007', 'Amlodipine', '5 mg', 'tablet', 2000.00, 70, 15, 'aktif'),
  ('OB-008', 'Antasida Doen', '200 mg', 'tablet', 800.00, 8, 20, 'aktif'),
  ('OB-009', 'Cetirizine', '10 mg', 'tablet', 1500.00, 5, 15, 'aktif'),
  ('OB-010', 'Kloramfenikol', '250 mg', 'kapsul', 1200.00, 0, 10, 'nonaktif');

-- ----------------------------------------------------------------------------
-- 5. Tabel Induk: dokter (6 baris; DR-06 nonaktif sesuai AB-12)
-- ----------------------------------------------------------------------------
INSERT INTO dokter (kode_dokter, nama_dokter, id_poli, status_aktif_dokter) VALUES
  ('DR-01', 'dr. Budi Santoso', 1, 'aktif'),
  ('DR-02', 'dr. Rina Kartika, Sp.OG', 2, 'aktif'),
  ('DR-03', 'dr. Fauzi Hakim, Sp.A', 3, 'aktif'),
  ('DR-04', 'drg. Nisa Amalia', 4, 'aktif'),
  ('DR-05', 'dr. Hendra Wijaya, Sp.PD', 5, 'aktif'),
  ('DR-06', 'dr. Maya Sari', 1, 'nonaktif');

-- ----------------------------------------------------------------------------
-- 6. Tabel Induk: jadwal_praktik (12 baris pada Senin, Rabu, Kamis, Sabtu)
-- ----------------------------------------------------------------------------
INSERT INTO jadwal_praktik (id_dokter, hari_praktik, jam_mulai_sesi) VALUES
  (1, 'Senin', '07:00:00'),   -- id_jadwal = 1 (dr. Budi, Poli Umum)
  (2, 'Senin', '15:30:00'),   -- id_jadwal = 2 (dr. Rina, Poli Kandungan)
  (3, 'Senin', '20:00:00'),   -- id_jadwal = 3 (dr. Fauzi, Poli Anak)
  (1, 'Rabu', '07:00:00'),    -- id_jadwal = 4 (dr. Budi, Poli Umum)
  (2, 'Rabu', '15:30:00'),    -- id_jadwal = 5 (dr. Rina, Poli Kandungan)
  (4, 'Rabu', '20:00:00'),    -- id_jadwal = 6 (drg. Nisa, Poli Gigi)
  (5, 'Kamis', '07:00:00'),   -- id_jadwal = 7 (dr. Hendra, Poli Penyakit Dalam)
  (2, 'Kamis', '15:30:00'),   -- id_jadwal = 8 (dr. Rina, Poli Kandungan)
  (3, 'Kamis', '20:00:00'),   -- id_jadwal = 9 (dr. Fauzi, Poli Anak)
  (1, 'Sabtu', '07:00:00'),   -- id_jadwal = 10 (dr. Budi, Poli Umum)
  (4, 'Sabtu', '15:30:00'),   -- id_jadwal = 11 (drg. Nisa, Poli Gigi)
  (5, 'Sabtu', '20:00:00');   -- id_jadwal = 12 (dr. Hendra, Poli Penyakit Dalam)

-- ----------------------------------------------------------------------------
-- 7. Tabel Transaksi Utama: kunjungan (72 baris >= 10 x P = 70 baris, 6 tanggal)
-- ----------------------------------------------------------------------------
INSERT INTO kunjungan (no_kunjungan, tanggal_kunjungan, id_pasien, id_jadwal, id_poli, id_petugas, keluhan, diagnosa, biaya_konsultasi) VALUES
  -- Tanggal 1: 2026-10-12 (Senin -> jadwal 1, 2, 3)
  ('KJ-0001', '2026-10-12', 1, 1, 1, 1, 'Sakit kepala dan pegal ringan', 'Cephalgia ringan', 50000.00),
  ('KJ-0002', '2026-10-12', 2, 2, 2, 1, 'Kontrol kehamilan trimester kedua', 'Kehamilan normal 20 minggu', 75000.00),
  ('KJ-0003', '2026-10-12', 4, 3, 3, 5, 'Batuk pilek sejak 2 hari lalu', 'Rhinofaringitis akut', 65000.00),
  ('KJ-0004', '2026-10-12', 3, 1, 1, 1, 'Nyeri ulu hati setelah makan pedas', 'Dispepsia fungsional', 50000.00),
  ('KJ-0005', '2026-10-12', 6, 2, 2, 5, 'Konsultasi program kehamilan', 'Pemeriksaan prakonsepsi', 75000.00),
  ('KJ-0006', '2026-10-12', 9, 3, 3, 1, 'Demam ringan pasca imunisasi', 'Reaksi pasca imunisasi', 65000.00),

  -- Tanggal 2: 2026-10-14 (Rabu -> jadwal 4, 5, 6)
  ('KJ-0007', '2026-10-14', 1, 4, 1, 1, 'Demam 3 hari, batuk, pusing', 'Infeksi saluran pernapasan atas (ISPA)', 50000.00),
  ('KJ-0008', '2026-10-14', 2, 5, 2, 1, 'Mual pagi hari dan lemas', 'Emesis gravidarum ringan', 75000.00),
  ('KJ-0009', '2026-10-14', 5, 6, 4, 5, 'Gigi geraham bawah berlubang', 'Pulpitis reversibel', 60000.00),
  ('KJ-0010', '2026-10-14', 7, 4, 1, 1, 'Gatal kulit kemerahan pada lengan', 'Dermatitis kontak alergi', 50000.00),
  ('KJ-0011', '2026-10-14', 8, 5, 2, 5, 'Pemeriksaan USG kandungan rutin', 'Kehamilan normal 28 minggu', 75000.00),
  ('KJ-0012', '2026-10-14', 10, 6, 4, 1, 'Pembersihan karang gigi', 'Kalkulus supragingiva', 60000.00),
  ('KJ-0013', '2026-10-14', 11, 4, 1, 5, 'Badan meriang dan tenggorokan kering', 'Faringitis akut', 50000.00),
  ('KJ-0014', '2026-10-14', 12, 5, 2, 1, 'Kontrol kehamilan dan keluhan flu', 'Kehamilan 16 minggu dengan ISPA', 75000.00),
  ('KJ-0015', '2026-10-14', 3, 6, 4, 1, 'Ngilu saat minum dingin', 'Hipersensitivitas dentin', 60000.00),

  -- Tanggal 3: 2026-10-17 (Sabtu -> jadwal 10, 11, 12)
  ('KJ-0016', '2026-10-17', 5, 12, 5, 1, 'Kontrol tekanan darah rutin', 'Hipertensi derajat 1 terkontrol', 70000.00),
  ('KJ-0017', '2026-10-17', 7, 12, 5, 5, 'Nyeri sendi lutut dan pegal', 'Osteoartritis ringan', 70000.00),
  ('KJ-0018', '2026-10-17', 11, 10, 1, 1, 'Pusing dan kurang tidur', 'Tension headache', 50000.00),
  ('KJ-0019', '2026-10-17', 6, 11, 4, 5, 'Kontrol tambalan gigi', 'Kondisi tambalan baik', 60000.00),
  ('KJ-0020', '2026-10-17', 8, 10, 1, 1, 'Surat keterangan sehat kerja', 'Sehat jasmani', 50000.00),
  ('KJ-0021', '2026-10-17', 10, 11, 4, 5, 'Gusi mudah berdarah saat sikat gigi', 'Gingivitis ringan', 60000.00),
  ('KJ-0022', '2026-10-17', 12, 10, 1, 1, 'Sakit tenggorokan ringan', 'Faringitis ringan', 50000.00),
  ('KJ-0023', '2026-10-17', 3, 12, 5, 1, 'Pemeriksaan kolesterol dan gula darah', 'Profil metabolik normal', 70000.00),
  ('KJ-0024', '2026-10-17', 4, 10, 1, 5, 'Ruam merah ringan di pipi', 'Miliaria rubra', 50000.00),

  -- Tanggal 4: 2026-10-19 (Senin -> jadwal 1, 2, 3) | KJ-0037 & KJ-0038 kontrol ulang <= 7 hari (AB-09)
  ('KJ-0025', '2026-10-19', 4, 3, 3, 1, 'Kontrol tumbuh kembang balita', 'Pertumbuhan sesuai usia', 65000.00),
  ('KJ-0026', '2026-10-19', 6, 2, 2, 5, 'Pemeriksaan awal kehamilan', 'Gravid 6 minggu', 75000.00),
  ('KJ-0027', '2026-10-19', 9, 3, 3, 1, 'Nafsu makan menurun 3 hari', 'Anoreksia ringan pada anak', 65000.00),
  ('KJ-0028', '2026-10-19', 10, 2, 2, 1, 'Kontrol nifas minggu kedua', 'Masa nifas normal', 75000.00),
  ('KJ-0029', '2026-10-19', 11, 1, 1, 5, 'Nyeri otot bahu kanan', 'Myalgia akut', 50000.00),
  ('KJ-0030', '2026-10-19', 12, 2, 2, 1, 'Konsultasi nutrisi ibu hamil', 'Kehamilan sehat', 75000.00),
  ('KJ-0031', '2026-10-19', 5, 1, 1, 1, 'Pemeriksaan kesehatan berkala', 'Kondisi umum baik', 50000.00),
  ('KJ-0032', '2026-10-19', 7, 1, 1, 5, 'Kelelahan dan pegal linu', 'Fatigue ringan', 50000.00),
  ('KJ-0033', '2026-10-19', 8, 2, 2, 1, 'Kontrol rutin kehamilan', 'Kehamilan 29 minggu normal', 75000.00),
  ('KJ-0034', '2026-10-19', 3, 1, 1, 1, 'Batuk ringan tanpa demam', 'Bronkitis ringan', 50000.00),
  ('KJ-0035', '2026-10-19', 9, 3, 3, 5, 'Imunisasi booster anak', 'Imunisasi lengkap sesuai jadwal', 65000.00),
  ('KJ-0036', '2026-10-19', 4, 3, 3, 1, 'Konsultasi gizi anak', 'Status gizi baik', 65000.00),
  ('KJ-0037', '2026-10-19', 1, 1, 1, 1, 'Kontrol ulang ISPA hari ke-5', 'ISPA membaik', 50000.00),
  ('KJ-0038', '2026-10-19', 2, 2, 2, 5, 'Kontrol ulang keluhan mual hari ke-5', 'Emesis gravidarum teratasi', 75000.00),

  -- Tanggal 5: 2026-11-02 (Senin -> jadwal 1, 2, 3)
  ('KJ-0039', '2026-11-02', 1, 1, 1, 1, 'Pemeriksaan tekanan darah dan kebugaran', 'Tekanan darah normal', 50000.00),
  ('KJ-0040', '2026-11-02', 2, 2, 2, 1, 'Kontrol kehamilan trimester ketiga', 'Kehamilan 31 minggu normal', 75000.00),
  ('KJ-0041', '2026-11-02', 3, 1, 1, 5, 'Sakit pinggang setelah mengangkat beban', 'Low back pain mekanik', 50000.00),
  ('KJ-0042', '2026-11-02', 4, 3, 3, 1, 'Pemeriksaan kesehatan anak bulanan', 'Anak sehat aktif', 65000.00),
  ('KJ-0043', '2026-11-02', 5, 1, 1, 1, 'Pusing ringan saat bangun tidur', 'Hipotensi ortostatik ringan', 50000.00),
  ('KJ-0044', '2026-11-02', 6, 2, 2, 5, 'USG kehamilan bulan kedua', 'Gravid 8 minggu janin tunggal', 75000.00),
  ('KJ-0045', '2026-11-02', 7, 1, 1, 1, 'Batuk kering 2 hari', 'Iritasi saluran napas', 50000.00),
  ('KJ-0046', '2026-11-02', 8, 2, 2, 1, 'Kontrol kehamilan 31 minggu', 'Janin presentasi kepala', 75000.00),
  ('KJ-0047', '2026-11-02', 9, 3, 3, 5, 'Pilek ringan tanpa demam', 'Common cold', 65000.00),
  ('KJ-0048', '2026-11-02', 10, 2, 2, 1, 'Konsultasi KB pasca melahirkan', 'Konseling kontrasepsi', 75000.00),
  ('KJ-0049', '2026-11-02', 11, 1, 1, 1, 'Pemeriksaan mata dan tensi rutin', 'Kondisi kesehatan baik', 50000.00),
  ('KJ-0050', '2026-11-02', 12, 2, 2, 5, 'Kontrol kehamilan 19 minggu', 'Kehamilan normal', 75000.00),
  ('KJ-0051', '2026-11-02', 1, 1, 1, 1, 'Konsultasi pola makan sehat', 'Gizi seimbang', 50000.00),
  ('KJ-0052', '2026-11-02', 2, 2, 2, 1, 'Pemeriksaan laboratorium kehamilan', 'Hemoglobin normal', 75000.00),
  ('KJ-0053', '2026-11-02', 3, 1, 1, 5, 'Kontrol kebugaran', 'Sehat', 50000.00),
  ('KJ-0054', '2026-11-02', 4, 3, 3, 1, 'Konsultasi alergi makanan anak', 'Observasi alergi ringan', 65000.00),
  ('KJ-0055', '2026-11-02', 5, 1, 1, 1, 'Pegal pada tengkuk', 'Spasme otot servikal', 50000.00),

  -- Tanggal 6: 2026-11-05 (Kamis -> jadwal 7, 8, 9) | KJ-0071 & KJ-0072 belum diperiksa (diagnosa NULL)
  ('KJ-0056', '2026-11-05', 5, 7, 5, 1, 'Evaluasi tekanan darah bulanan', 'Hipertensi terkontrol baik', 70000.00),
  ('KJ-0057', '2026-11-05', 7, 7, 5, 5, 'Kontrol gula darah puasa', 'Gula darah dalam batas normal', 70000.00),
  ('KJ-0058', '2026-11-05', 6, 8, 2, 1, 'Pemeriksaan rutin kehamilan', 'Kehamilan berkembang baik', 75000.00),
  ('KJ-0059', '2026-11-05', 8, 8, 2, 1, 'Konsultasi persiapan persalinan', 'Edukasi persalinan', 75000.00),
  ('KJ-0060', '2026-11-05', 9, 9, 3, 5, 'Pemeriksaan berat dan tinggi badan anak', 'Tumbuh kembang optimal', 65000.00),
  ('KJ-0061', '2026-11-05', 4, 9, 3, 1, 'Kontrol kesehatan anak', 'Sehat', 65000.00),
  ('KJ-0062', '2026-11-05', 10, 8, 2, 1, 'Pemeriksaan kesehatan ibu', 'Kondisi baik', 75000.00),
  ('KJ-0063', '2026-11-05', 11, 7, 5, 5, 'Konsultasi nyeri lambung ringan', 'Gastritis ringan', 70000.00),
  ('KJ-0064', '2026-11-05', 12, 8, 2, 1, 'Pemeriksaan denyut jantung janin', 'DJJ 144 kali/menit normal', 75000.00),
  ('KJ-0065', '2026-11-05', 1, 7, 5, 1, 'Pemeriksaan kesehatan umum', 'Normal', 70000.00),
  ('KJ-0066', '2026-11-05', 2, 8, 2, 5, 'Kontrol kehamilan mingguan', 'Normal', 75000.00),
  ('KJ-0067', '2026-11-05', 3, 7, 5, 1, 'Evaluasi kolesterol', 'Kolesterol total normal', 70000.00),
  ('KJ-0068', '2026-11-05', 4, 9, 3, 1, 'Pemeriksaan gigi dan mulut anak', 'Gigi susu sehat', 65000.00),
  ('KJ-0069', '2026-11-05', 6, 8, 2, 5, 'Kontrol vitamin kehamilan', 'Kondisi ibu baik', 75000.00),
  ('KJ-0070', '2026-11-05', 7, 7, 5, 1, 'Pemeriksaan rutin penyakit dalam', 'Stabil', 70000.00),
  ('KJ-0071', '2026-11-05', 8, 8, 2, 1, 'Kontrol rutin kehamilan sore', NULL, 75000.00),
  ('KJ-0072', '2026-11-05', 9, 9, 3, 5, 'Pemeriksaan anak sesi malam', NULL, 65000.00);

-- ----------------------------------------------------------------------------
-- 8. Tabel Detail Transaksi: detail_resep (menggunakan INSERT ... SELECT AB-06)
-- ----------------------------------------------------------------------------
INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 sesudah makan', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0001' AND o.kode_obat = 'OB-001';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '1x1 pagi hari', 30, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0002' AND o.kode_obat = 'OB-004';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 sendok takar', 1, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0003' AND o.kode_obat = 'OB-005';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 sebelum makan', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0004' AND o.kode_obat = 'OB-008';

-- KJ-0007 (Lembar Kunjungan Siti Rahmawati): 3 item obat = 37.500
INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 sesudah makan', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0007' AND o.kode_obat = 'OB-001';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 dihabiskan', 15, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0007' AND o.kode_obat = 'OB-002';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '1x1 pagi hari', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0007' AND o.kode_obat = 'OB-003';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 bila nyeri', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0009' AND o.kode_obat = 'OB-006';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '1x1 malam hari', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0010' AND o.kode_obat = 'OB-009';

-- KJ-0014: Tepat 9 jenis obat (batas maksimum P + 2 = 9 pada AB-05)
INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT 14, id_obat, '1x1 sesudah makan', 1, harga_satuan_obat
FROM obat WHERE id_obat BETWEEN 1 AND 9;

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '1x1 pagi hari', 30, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0016' AND o.kode_obat = 'OB-007';

INSERT INTO detail_resep (id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan)
SELECT k.id_kunjungan, o.id_obat, '3x1 bila demam', 10, o.harga_satuan_obat
FROM kunjungan k, obat o WHERE k.no_kunjungan = 'KJ-0037' AND o.kode_obat = 'OB-001';

-- ----------------------------------------------------------------------------
-- 9. Tabel Pembayaran: pembayaran (70 baris selesai; KJ-0071 & KJ-0072 belum bayar)
-- ----------------------------------------------------------------------------
INSERT INTO pembayaran (no_kuitansi, id_kunjungan, id_petugas, tanggal_jam_bayar, jumlah_dibayar) VALUES
  ('KW-2610-0001', 1, 3, '2026-10-12 08:15:00', 55000.00),
  ('KW-2610-0002', 2, 3, '2026-10-12 16:20:00', 111000.00),
  ('KW-2610-0003', 3, 3, '2026-10-12 20:30:00', 77000.00),
  ('KW-2610-0004', 4, 3, '2026-10-12 08:45:00', 58000.00),
  ('KW-2610-0005', 5, 3, '2026-10-12 16:50:00', 75000.00),
  ('KW-2610-0006', 6, 3, '2026-10-12 20:55:00', 65000.00),
  ('KW-2610-0007', 7, 3, '2026-10-14 08:45:00', 87500.00),
  ('KW-2610-0008', 8, 3, '2026-10-14 16:15:00', 75000.00),
  ('KW-2610-0009', 9, 3, '2026-10-14 20:40:00', 75000.00),
  ('KW-2610-0010', 10, 3, '2026-10-14 09:10:00', 65000.00),
  ('KW-2610-0011', 11, 3, '2026-10-14 16:45:00', 75000.00),
  ('KW-2610-0012', 12, 3, '2026-10-14 21:05:00', 60000.00),
  ('KW-2610-0013', 13, 3, '2026-10-14 09:35:00', 50000.00),
  ('KW-2610-0014', 14, 3, '2026-10-14 17:15:00', 96000.00),
  ('KW-2610-0015', 15, 3, '2026-10-14 21:25:00', 60000.00),
  ('KW-2610-0016', 16, 3, '2026-10-17 20:30:00', 130000.00),
  ('KW-2610-0017', 17, 3, '2026-10-17 20:50:00', 70000.00),
  ('KW-2610-0018', 18, 3, '2026-10-17 08:20:00', 50000.00),
  ('KW-2610-0019', 19, 3, '2026-10-17 16:10:00', 60000.00),
  ('KW-2610-0020', 20, 3, '2026-10-17 08:40:00', 50000.00),
  ('KW-2610-0021', 21, 3, '2026-10-17 16:35:00', 60000.00),
  ('KW-2610-0022', 22, 3, '2026-10-17 09:05:00', 50000.00),
  ('KW-2610-0023', 23, 3, '2026-10-17 21:10:00', 70000.00),
  ('KW-2610-0024', 24, 3, '2026-10-17 09:30:00', 50000.00),
  ('KW-2610-0025', 25, 3, '2026-10-19 20:20:00', 65000.00),
  ('KW-2610-0026', 26, 3, '2026-10-19 16:05:00', 75000.00),
  ('KW-2610-0027', 27, 3, '2026-10-19 20:40:00', 65000.00),
  ('KW-2610-0028', 28, 3, '2026-10-19 16:25:00', 75000.00),
  ('KW-2610-0029', 29, 3, '2026-10-19 08:15:00', 50000.00),
  ('KW-2610-0030', 30, 3, '2026-10-19 16:45:00', 75000.00),
  ('KW-2610-0031', 31, 3, '2026-10-19 08:35:00', 50000.00),
  ('KW-2610-0032', 32, 3, '2026-10-19 08:55:00', 50000.00),
  ('KW-2610-0033', 33, 3, '2026-10-19 17:05:00', 75000.00),
  ('KW-2610-0034', 34, 3, '2026-10-19 09:15:00', 50000.00),
  ('KW-2610-0035', 35, 3, '2026-10-19 21:00:00', 65000.00),
  ('KW-2610-0036', 36, 3, '2026-10-19 21:20:00', 65000.00),
  ('KW-2610-0037', 37, 3, '2026-10-19 09:40:00', 51500.00),
  ('KW-2610-0038', 38, 3, '2026-10-19 17:25:00', 69750.00),
  ('KW-2611-0039', 39, 3, '2026-11-02 08:10:00', 50000.00),
  ('KW-2611-0040', 40, 3, '2026-11-02 16:10:00', 75000.00),
  ('KW-2611-0041', 41, 3, '2026-11-02 08:30:00', 50000.00),
  ('KW-2611-0042', 42, 3, '2026-11-02 20:20:00', 65000.00),
  ('KW-2611-0043', 43, 3, '2026-11-02 08:50:00', 50000.00),
  ('KW-2611-0044', 44, 3, '2026-11-02 16:30:00', 75000.00),
  ('KW-2611-0045', 45, 3, '2026-11-02 09:10:00', 50000.00),
  ('KW-2611-0046', 46, 3, '2026-11-02 16:50:00', 75000.00),
  ('KW-2611-0047', 47, 3, '2026-11-02 20:40:00', 65000.00),
  ('KW-2611-0048', 48, 3, '2026-11-02 17:10:00', 75000.00),
  ('KW-2611-0049', 49, 3, '2026-11-02 09:30:00', 50000.00),
  ('KW-2611-0050', 50, 3, '2026-11-02 17:30:00', 75000.00),
  ('KW-2611-0051', 51, 3, '2026-11-02 09:50:00', 50000.00),
  ('KW-2611-0052', 52, 3, '2026-11-02 17:50:00', 75000.00),
  ('KW-2611-0053', 53, 3, '2026-11-02 10:10:00', 50000.00),
  ('KW-2611-0054', 54, 3, '2026-11-02 21:00:00', 65000.00),
  ('KW-2611-0055', 55, 3, '2026-11-02 10:30:00', 50000.00),
  ('KW-2611-0056', 56, 3, '2026-11-05 08:15:00', 70000.00),
  ('KW-2611-0057', 57, 3, '2026-11-05 08:35:00', 70000.00),
  ('KW-2611-0058', 58, 3, '2026-11-05 16:15:00', 75000.00),
  ('KW-2611-0059', 59, 3, '2026-11-05 16:35:00', 75000.00),
  ('KW-2611-0060', 60, 3, '2026-11-05 20:20:00', 65000.00),
  ('KW-2611-0061', 61, 3, '2026-11-05 20:40:00', 65000.00),
  ('KW-2611-0062', 62, 3, '2026-11-05 16:55:00', 75000.00),
  ('KW-2611-0063', 63, 3, '2026-11-05 08:55:00', 70000.00),
  ('KW-2611-0064', 64, 3, '2026-11-05 17:15:00', 75000.00),
  ('KW-2611-0065', 65, 3, '2026-11-05 09:15:00', 70000.00),
  ('KW-2611-0066', 66, 3, '2026-11-05 17:35:00', 75000.00),
  ('KW-2611-0067', 67, 3, '2026-11-05 09:35:00', 70000.00),
  ('KW-2611-0068', 68, 3, '2026-11-05 21:00:00', 65000.00),
  ('KW-2611-0069', 69, 3, '2026-11-05 17:55:00', 75000.00),
  ('KW-2611-0070', 70, 3, '2026-11-05 09:55:00', 70000.00);


