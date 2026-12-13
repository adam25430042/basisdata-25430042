-- ============================================================================
-- Praktikum Basis Data - Pertemuan 07 (Milestone Proyek 7: SELECT Satu Tabel)
-- Organisasi : Bunda_AMF (Klinik)
-- Basis Data : klinik_042 (Parameter Personal P = 7)
-- Mahasiswa  : ADAM MAULANA FIRMANSYAH (25430042)
-- ============================================================================

-- Kueri 1 | Kode KI: KI-01
-- Pertanyaan: Tampilkan daftar kunjungan pasien pada tanggal 14 Oktober 2026 beserta keluhannya.
-- Hasil harapan: 9 baris kunjungan (KJ-0007 s.d. KJ-0015) dengan format tanggal dd-mm-yyyy.
SELECT no_kunjungan,
       DATE_FORMAT(tanggal_kunjungan, '%d-%m-%Y') AS tgl_kunjungan,
       id_pasien, id_poli, keluhan
FROM kunjungan
WHERE tanggal_kunjungan = '2026-10-14'
ORDER BY no_kunjungan ASC;

-- Kueri 2 | Kode KI: KI-01b
-- Pertanyaan: Tampilkan seluruh kunjungan pada pekan pertama operasional (12-17 Oktober 2026).
-- Hasil harapan: 24 baris kunjungan (KJ-0001 s.d. KJ-0024) urut tanggal dan nomor kunjungan.
SELECT no_kunjungan, tanggal_kunjungan, id_pasien, id_poli, biaya_konsultasi
FROM kunjungan
WHERE tanggal_kunjungan BETWEEN '2026-10-12' AND '2026-10-17'
ORDER BY tanggal_kunjungan ASC, no_kunjungan ASC;

-- Kueri 3 | Kode KI: KI-02
-- Pertanyaan: Cari pasien yang namanya mengandung huruf 'a', tampilkan nomor RM, nama kapital, dan umur.
-- Hasil harapan: 12 baris pasien berurut abjad nama lengkap dengan kolom umur_tahun.
SELECT CONCAT(no_rekam_medis, ' - ', UPPER(nama_pasien)) AS identitas_pasien,
       jenis_kelamin_pasien,
       TIMESTAMPDIFF(YEAR, tanggal_lahir_pasien, CURDATE()) AS umur_tahun,
       no_hp_pasien
FROM pasien
WHERE nama_pasien LIKE '%a%'
ORDER BY nama_pasien ASC;

-- Kueri 4 | Kode KI: KI-03
-- Pertanyaan: Tampilkan jadwal praktik hari Senin dan Kamis beserta label sesinya (Pagi/Sore/Malam).
-- Hasil harapan: 6 baris jadwal (3 sesi Senin, 3 sesi Kamis).
SELECT id_jadwal, id_dokter, hari_praktik, jam_mulai_sesi,
       CASE
           WHEN jam_mulai_sesi < '12:00:00' THEN 'Sesi Pagi'
           WHEN jam_mulai_sesi < '17:00:00' THEN 'Sesi Sore'
           ELSE 'Sesi Malam'
       END AS label_sesi
FROM jadwal_praktik
WHERE hari_praktik IN ('Senin', 'Kamis')
ORDER BY FIELD(hari_praktik, 'Senin', 'Kamis'), jam_mulai_sesi ASC;

-- Kueri 5 | Kode KI: KI-04
-- Pertanyaan: Tampilkan antrean kunjungan yang belum memiliki diagnosa dokter.
-- Hasil harapan: 2 baris antrean (KJ-0071 dan KJ-0072) dengan status 'Belum diperiksa'.
SELECT no_kunjungan, tanggal_kunjungan, id_pasien, keluhan,
       IFNULL(diagnosa, 'Belum diperiksa') AS status_diagnosa
FROM kunjungan
WHERE diagnosa IS NULL
ORDER BY no_kunjungan ASC;

-- Kueri 6 | Kode KI: KI-05
-- Pertanyaan: Tampilkan obat aktif yang stoknya berada di bawah stok minimum beserta selisih kekurangannya.
-- Hasil harapan: 2 baris obat (OB-008 Antasida Doen kurang 12 tablet, OB-009 Cetirizine kurang 10 tablet).
SELECT kode_obat, nama_obat, stok_obat, stok_minimum_obat,
       CONCAT((stok_minimum_obat - stok_obat), ' ', satuan_obat) AS kekurangan_stok
FROM obat
WHERE stok_obat < stok_minimum_obat
  AND status_aktif_obat = 'aktif'
ORDER BY (stok_minimum_obat - stok_obat) DESC;

-- Kueri 7 | Kode KI: KI-06
-- Pertanyaan: Tampilkan poli dengan tarif konsultasi di atas Rp60.000 dalam format Rupiah.
-- Hasil harapan: 3 baris poli (PL-02 Rp75.000, PL-05 Rp70.000, PL-03 Rp65.000).
SELECT kode_poli,
       UPPER(nama_poli) AS nama_poli_kapital,
       CONCAT('Rp', FORMAT(tarif_konsultasi_poli, 0, 'id_ID')) AS tarif_rupiah
FROM poli
WHERE tarif_konsultasi_poli > 60000
ORDER BY tarif_konsultasi_poli DESC;

-- Kueri 8 | Kode KI: KI-07
-- Pertanyaan: Hitung subtotal per item obat pada resep kunjungan id_kunjungan = 7.
-- Hasil harapan: 3 baris item obat dengan subtotal 5.000, 22.500, dan 10.000.
SELECT id_kunjungan, id_obat, aturan_pakai, jumlah_obat, harga_satuan_saat_kunjungan,
       FORMAT(jumlah_obat * harga_satuan_saat_kunjungan, 0, 'id_ID') AS subtotal_rupiah
FROM detail_resep
WHERE id_kunjungan = 7
ORDER BY id_obat ASC;

-- Kueri 9 | Kode KI: KI-08
-- Pertanyaan: Kelompokkan seluruh pasien ke dalam kategori usia Anak (< 17 tahun) dan Dewasa.
-- Hasil harapan: 12 baris pasien (2 Anak: RM-00009 & RM-00004, dan 10 Dewasa).
SELECT no_rekam_medis, nama_pasien,
       TIMESTAMPDIFF(YEAR, tanggal_lahir_pasien, CURDATE()) AS umur_tahun,
       CASE
           WHEN TIMESTAMPDIFF(YEAR, tanggal_lahir_pasien, CURDATE()) < 17 THEN 'Anak'
           ELSE 'Dewasa'
       END AS kategori_usia
FROM pasien
ORDER BY umur_tahun ASC, no_rekam_medis ASC;

-- Kueri 10 | Kode KI: KI-09
-- Pertanyaan: Tampilkan 10 kuitansi pembayaran pertama pada bulan November 2026.
-- Hasil harapan: 10 baris kuitansi mulai KW-2611-0039 pada tanggal 02-11-2026.
SELECT no_kuitansi, id_kunjungan,
       DATE_FORMAT(tanggal_jam_bayar, '%d-%m-%Y %H:%i') AS waktu_bayar,
       CONCAT('Rp', FORMAT(jumlah_dibayar, 0, 'id_ID')) AS nominal_bayar
FROM pembayaran
WHERE tanggal_jam_bayar >= '2026-11-01 00:00:00'
  AND tanggal_jam_bayar < '2026-12-01 00:00:00'
ORDER BY tanggal_jam_bayar ASC
LIMIT 10;

-- Kueri 11 | Kode KI: KI-10
-- Pertanyaan: Tampilkan daftar dokter beserta status penjadwalannya (Dapat Dijadwalkan vs Arsip / Nonaktif).
-- Hasil harapan: 6 baris dokter (5 Dapat Dijadwalkan dan 1 Arsip / Nonaktif yaitu DR-06).
SELECT kode_dokter, nama_dokter, id_poli, status_aktif_dokter,
       CASE
           WHEN status_aktif_dokter = 'aktif' THEN 'Dapat Dijadwalkan'
           ELSE 'Arsip / Nonaktif'
       END AS status_jadwal
FROM dokter
ORDER BY status_aktif_dokter ASC, kode_dokter ASC;

-- Kueri 12 | Kode KI: KI-11
-- Pertanyaan: Tampilkan petugas operasional bagian pendaftaran dan kasir dengan nama kapital.
-- Hasil harapan: 3 baris petugas (PT-01, PT-05 di pendaftaran; PT-03 di kasir).
SELECT kode_petugas,
       UPPER(nama_petugas) AS nama_petugas_kapital,
       peran_petugas
FROM petugas
WHERE peran_petugas IN ('pendaftaran', 'kasir')
ORDER BY peran_petugas ASC, kode_petugas ASC;
