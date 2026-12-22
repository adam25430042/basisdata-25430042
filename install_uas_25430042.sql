-- ============================================================================
-- install_uas_25430042.sql — Skrip Instalasi Bersih UAS Proyek Final (P16)
-- Proyek     : Klinik Bunda_AMF (klinik_042) | Parameter Personal P = 7
-- Mahasiswa  : Adam Maulana Firmansyah (25430042) | Kelas B
-- Lingkungan : XAMPP / MariaDB 10.4.32 (simpan UTF-8 tanpa BOM)
--
-- Cara pakai (dari folder root repositori):
--   1. Buat database terlebih dahulu lewat p01_lingkungan_25430042.sql
--      (atau CREATE DATABASE IF NOT EXISTS klinik_042; sebagai root).
--   2. Jalankan: mysql -u root < install_uas_25430042.sql
--      (atau di CLI mysql: SOURCE install_uas_25430042.sql;)
-- ============================================================================

USE klinik_042;

-- Tahap 1: Skema tabel 3NF, PK, FK (RESTRICT), UNIQUE, dan CHECK
SOURCE p05_ddl_25430042.sql;

-- Tahap 2: Populasi data sampel dasar (212 baris di 9 tabel utama)
SOURCE p06_data_25430042.sql;

-- Tahap 3: 9 View pembatasan akses per peran (pendaftaran, obat, kasir, admin)
SOURCE p13_view_25430042.sql;

-- Tahap 4: Siklus kualitas data pasien (12 baris staging -> 5 pasien baru RM-00013..RM-00017)
SOURCE p15_kualitas_25430042.sql;

-- Opsional (transaksi P14):
-- SOURCE p14_transaksi_25430042.sql;
-- Catatan: Skenario 1 di atas mengubah KJ-0071 menjadi selesai & lunas (KW-2611-0071),
-- sehingga detail_resep menjadi 22 baris dan pembayaran menjadi 71 baris.

-- Terpisah sebagai root (tanpa password asli di repositori):
-- SOURCE p13_role_25430042.sql;
-- Ganti placeholder <password_...> dengan password kuat saat provisioning produksi.