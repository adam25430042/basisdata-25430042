-- p13_role_kopma_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Kasus Latihan: Kopma Sejahtera (kopma_042) | Modul 13: Role & Hak Akses
-- CATATAN: Jalankan sebagai root; ganti placeholder password sebelum dieksekusi.

-- D.2 Role & akun kasir (hanya akses SELECT ke view kasir)
CREATE ROLE IF NOT EXISTS r_kasir_042;
GRANT SELECT ON kopma_042.v_kasir_anggota TO r_kasir_042;
GRANT SELECT ON kopma_042.v_kasir_barang TO r_kasir_042;
CREATE USER IF NOT EXISTS 'kasir_042'@'localhost' IDENTIFIED BY '<password_kasir>';
GRANT r_kasir_042 TO 'kasir_042'@'localhost';
SET DEFAULT ROLE r_kasir_042 FOR 'kasir_042'@'localhost';

-- E.1 Role & akun ketua (hanya akses SELECT ke view omzet harian & barang menipis)
CREATE ROLE IF NOT EXISTS r_ketua_042;
GRANT SELECT ON kopma_042.v_omzet_harian TO r_ketua_042;
GRANT SELECT ON kopma_042.v_barang_menipis TO r_ketua_042;
CREATE USER IF NOT EXISTS 'ketua_042'@'localhost' IDENTIFIED BY '<password_ketua>';
GRANT r_ketua_042 TO 'ketua_042'@'localhost';
SET DEFAULT ROLE r_ketua_042 FOR 'ketua_042'@'localhost';

FLUSH PRIVILEGES;

-- E.2 Pencabutan role & penguncian akun kasir (dijalankan setelah pengujian D.3 selesai):
-- REVOKE r_kasir_042 FROM 'kasir_042'@'localhost';
-- ALTER USER 'kasir_042'@'localhost' ACCOUNT LOCK;
