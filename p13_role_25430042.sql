-- p13_role_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Tugas Mandiri Proyek: Klinik Bunda_AMF (klinik_042) | Modul 13: Role & Hak Akses
-- CATATAN: Jalankan sebagai root; ganti placeholder password sebelum dieksekusi.

-- 1. Role & akun PENDAFTARAN
CREATE ROLE IF NOT EXISTS r_kln_daftar_042;
GRANT SELECT ON klinik_042.v_daftar_pasien TO r_kln_daftar_042;
GRANT SELECT ON klinik_042.v_daftar_jadwal_dokter TO r_kln_daftar_042;
CREATE USER IF NOT EXISTS 'kln_daftar_042'@'localhost' IDENTIFIED BY '<password_daftar>';
GRANT r_kln_daftar_042 TO 'kln_daftar_042'@'localhost';
SET DEFAULT ROLE r_kln_daftar_042 FOR 'kln_daftar_042'@'localhost';

-- 2. Role & akun OBAT (SELECT resep/menipis, SELECT + UPDATE terbatas pada v_obat_aktif)
CREATE ROLE IF NOT EXISTS r_kln_obat_042;
GRANT SELECT ON klinik_042.v_obat_resep TO r_kln_obat_042;
GRANT SELECT ON klinik_042.v_obat_menipis TO r_kln_obat_042;
GRANT SELECT, UPDATE ON klinik_042.v_obat_aktif TO r_kln_obat_042;
CREATE USER IF NOT EXISTS 'kln_obat_042'@'localhost' IDENTIFIED BY '<password_obat>';
GRANT r_kln_obat_042 TO 'kln_obat_042'@'localhost';
SET DEFAULT ROLE r_kln_obat_042 FOR 'kln_obat_042'@'localhost';

-- 3. Role & akun KASIR
CREATE ROLE IF NOT EXISTS r_kln_kasir_042;
GRANT SELECT ON klinik_042.v_kasir_tagihan TO r_kln_kasir_042;
GRANT SELECT ON klinik_042.v_kasir_pembayaran TO r_kln_kasir_042;
CREATE USER IF NOT EXISTS 'kln_kasir_042'@'localhost' IDENTIFIED BY '<password_kasir_klinik>';
GRANT r_kln_kasir_042 TO 'kln_kasir_042'@'localhost';
SET DEFAULT ROLE r_kln_kasir_042 FOR 'kln_kasir_042'@'localhost';

-- 4. Role & akun ADMIN
CREATE ROLE IF NOT EXISTS r_kln_admin_042;
GRANT SELECT ON klinik_042.v_admin_pendapatan_harian TO r_kln_admin_042;
GRANT SELECT ON klinik_042.v_admin_kinerja_poli TO r_kln_admin_042;
CREATE USER IF NOT EXISTS 'kln_admin_042'@'localhost' IDENTIFIED BY '<password_admin_klinik>';
GRANT r_kln_admin_042 TO 'kln_admin_042'@'localhost';
SET DEFAULT ROLE r_kln_admin_042 FOR 'kln_admin_042'@'localhost';

FLUSH PRIVILEGES;
