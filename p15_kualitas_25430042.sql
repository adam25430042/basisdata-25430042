-- p15_kualitas_25430042.sql | Adam Maulana Firmansyah (25430042)
-- Proyek: Klinik Bunda_AMF (klinik_042) | MariaDB 10.4.32 (tanpa REGEXP_REPLACE)
-- Catatan: dijalankan satu kali pada kondisi awal 12 pasien (id_pasien 1-12, RM-00001..RM-00012).
USE klinik_042;

-- === 1. TABEL PENAMPUNG (STAGING): 12 BARIS IMPOR PASIEN BERMASALAH ===
DROP TABLE IF EXISTS pasien_bersih;
DROP TABLE IF EXISTS pasien_impor;

CREATE TABLE pasien_impor (
  baris INT NOT NULL PRIMARY KEY,
  nama VARCHAR(120) DEFAULT NULL,
  jenis_kelamin VARCHAR(30) DEFAULT NULL,
  tanggal_lahir VARCHAR(20) DEFAULT NULL,
  alamat VARCHAR(200) DEFAULT NULL,
  no_hp VARCHAR(30) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO pasien_impor (baris, nama, jenis_kelamin, tanggal_lahir, alamat, no_hp) VALUES
  (1,  '  ahmad fauzi  ', 'L',         '12/03/1991', 'Jl. Diponegoro No. 5, Metro',  '+62 812-7100-0001'),
  (2,  'mega puspita',    'Perempuan', '25/08/1997', 'Jl. Sudirman No. 12, Metro',   '6285271000002'),
  (3,  '   ',             'P',         '04/02/1993', 'Jl. Veteran No. 8, Metro',     '081371000003'),
  (4,  'Siti Rahmawati',  'Perempuan', '12/03/1995', 'Jl. Melati No. 3, Metro',      '081234500001'),
  (5,  'dimas prayoga',   'PRIA',      '31/02/1998', 'Jl. Kartini No. 4, Metro',     '81971000005'),
  (6,  'raka wijaya',     'L',         '19/07/1994', 'Jl. Imam Bonjol No. 7, Metro', '085671000006'),
  (7,  'Raka Wijaya',     'Laki-laki', '19/07/1994', 'Jl. Imam Bonjol No. 7, Metro', '0856-7100-0006'),
  (8,  'putri maharani',  'WANITA',    '10/11/2000', 'Jl. Soekarno No. 15, Metro',   NULL),
  (9,  'bayu setiawan',   'L',         '15/06/2027', 'Jl. Pemuda No. 2, Metro',      '081171000009'),
  (10, 'linda sari',      'X',         '22/09/1989', 'Jl. Hasanuddin No. 9, Metro',  '082171000010'),
  (11, 'wahyu hidayat',   'Laki-laki', '03/04/1986', '',                             '0812-345'),
  (12, 'citra dewi',      'Perempuan', '1999-05-18', 'Jl. Gajah Mada No. 21, Metro', '087871000012');

-- === 2. PROFIL KUALITAS AWAL (SEBELUM PEMBERSIHAN) ===
SELECT 'Kelengkapan: nama kosong' AS masalah, COUNT(*) AS jumlah
FROM pasien_impor WHERE nama IS NULL OR TRIM(nama) = ''
UNION ALL
SELECT 'Kelengkapan: alamat kosong', COUNT(*)
FROM pasien_impor WHERE alamat IS NULL OR TRIM(alamat) = ''
UNION ALL
SELECT 'Kelengkapan/Konsistensi: HP kosong atau tidak baku', COUNT(*)
FROM pasien_impor
WHERE no_hp IS NULL OR TRIM(no_hp) = ''
   OR no_hp NOT REGEXP '^08[0-9]{8,11}$'
UNION ALL
SELECT 'Konsistensi: jenis kelamin belum baku', COUNT(*)
FROM pasien_impor
WHERE jenis_kelamin NOT IN ('Laki-laki', 'Perempuan')
UNION ALL
SELECT 'Validitas: jenis kelamin di luar kamus', COUNT(*)
FROM pasien_impor
WHERE UPPER(TRIM(COALESCE(jenis_kelamin, ''))) NOT IN ('L', 'LAKI-LAKI', 'PRIA', 'P', 'PEREMPUAN', 'WANITA')
UNION ALL
SELECT 'Validitas/Konsistensi: format tgl salah atau mustahil', COUNT(*)
FROM pasien_impor
WHERE CASE
        WHEN tanggal_lahir REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
         AND CAST(SUBSTRING(tanggal_lahir, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
        THEN CASE
               WHEN CAST(LEFT(tanggal_lahir, 2) AS UNSIGNED) BETWEEN 1 AND
                    DAY(LAST_DAY(STR_TO_DATE(CONCAT('01/', SUBSTRING(tanggal_lahir, 4, 7)), '%d/%m/%Y')))
               THEN 0 ELSE 1
             END
        ELSE 1
      END = 1
UNION ALL
SELECT 'Akurasi: tanggal lahir di masa depan (> CURDATE)', COUNT(*)
FROM pasien_impor
WHERE CASE
        WHEN tanggal_lahir REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
         AND CAST(SUBSTRING(tanggal_lahir, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
         AND CAST(LEFT(tanggal_lahir, 2) AS UNSIGNED) BETWEEN 1 AND
             DAY(LAST_DAY(STR_TO_DATE(CONCAT('01/', SUBSTRING(tanggal_lahir, 4, 7)), '%d/%m/%Y')))
        THEN (STR_TO_DATE(tanggal_lahir, '%d/%m/%Y') > CURDATE())
        ELSE 0
      END = 1
UNION ALL
SELECT 'Keunikan: pasien sudah terdaftar di tabel pasien', COUNT(*)
FROM pasien_impor i
JOIN pasien p
  ON LOWER(TRIM(p.nama_pasien)) = LOWER(TRIM(i.nama))
 AND p.tanggal_lahir_pasien = CASE
       WHEN i.tanggal_lahir REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
        AND CAST(SUBSTRING(i.tanggal_lahir, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
        AND CAST(LEFT(i.tanggal_lahir, 2) AS UNSIGNED) BETWEEN 1 AND
            DAY(LAST_DAY(STR_TO_DATE(CONCAT('01/', SUBSTRING(i.tanggal_lahir, 4, 7)), '%d/%m/%Y')))
       THEN STR_TO_DATE(i.tanggal_lahir, '%d/%m/%Y')
       ELSE NULL
     END
UNION ALL
SELECT 'Keunikan: duplikat di dalam berkas impor (kelompok)', COUNT(*)
FROM (
  SELECT LOWER(TRIM(nama)) AS k_nama, tanggal_lahir AS k_tgl
  FROM pasien_impor
  WHERE TRIM(COALESCE(nama, '')) <> ''
  GROUP BY LOWER(TRIM(nama)), tanggal_lahir
  HAVING COUNT(*) > 1
) AS dup;

-- === 3. PEMBERSIHAN KE TABEL PENAMPUNG pasien_bersih ===
CREATE TABLE pasien_bersih AS
SELECT
  baris,
  CASE
    WHEN TRIM(COALESCE(nama, '')) = '' THEN ''
    ELSE CONCAT(
      UPPER(LEFT(SUBSTRING_INDEX(TRIM(nama), ' ', 1), 1)),
      LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(nama), ' ', 1), 2)),
      IF(INSTR(TRIM(nama), ' ') > 0,
         CONCAT(' ',
                UPPER(LEFT(TRIM(SUBSTRING(TRIM(nama), INSTR(TRIM(nama), ' ') + 1)), 1)),
                LOWER(SUBSTRING(TRIM(SUBSTRING(TRIM(nama), INSTR(TRIM(nama), ' ') + 1)), 2))),
         '')
    )
  END AS nama_pasien,
  CASE
    WHEN UPPER(TRIM(COALESCE(jenis_kelamin, ''))) IN ('L', 'LAKI-LAKI', 'PRIA') THEN 'Laki-laki'
    WHEN UPPER(TRIM(COALESCE(jenis_kelamin, ''))) IN ('P', 'PEREMPUAN', 'WANITA') THEN 'Perempuan'
    ELSE NULL
  END AS jenis_kelamin_pasien,
  CASE
    WHEN tanggal_lahir REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
     AND CAST(SUBSTRING(tanggal_lahir, 4, 2) AS UNSIGNED) BETWEEN 1 AND 12
     AND CAST(LEFT(tanggal_lahir, 2) AS UNSIGNED) BETWEEN 1 AND
         DAY(LAST_DAY(STR_TO_DATE(CONCAT('01/', SUBSTRING(tanggal_lahir, 4, 7)), '%d/%m/%Y')))
    THEN STR_TO_DATE(tanggal_lahir, '%d/%m/%Y')
    ELSE NULL
  END AS tanggal_lahir_pasien,
  NULLIF(TRIM(COALESCE(alamat, '')), '') AS alamat_pasien,
  CASE
    WHEN no_hp IS NULL OR TRIM(no_hp) = '' THEN NULL
    WHEN REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', '') REGEXP '^628[0-9]{7,10}$'
      THEN CONCAT('0', SUBSTRING(REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', ''), 3))
    WHEN REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', '') REGEXP '^8[0-9]{8,11}$'
      THEN CONCAT('0', REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', ''))
    WHEN REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', '') REGEXP '^08[0-9]{8,11}$'
      THEN REPLACE(REPLACE(REPLACE(TRIM(no_hp), ' ', ''), '-', ''), '+', '')
    ELSE NULL
  END AS no_hp_pasien
FROM pasien_impor;

SELECT * FROM pasien_bersih ORDER BY baris;

-- === 4. PEMINDAHAN DATA BERSIH KE TABEL UTAMA pasien ===
INSERT INTO pasien (
  no_rekam_medis, nama_pasien, jenis_kelamin_pasien,
  tanggal_lahir_pasien, alamat_pasien, no_hp_pasien
)
SELECT
  CONCAT('RM-', LPAD(maks.n + ROW_NUMBER() OVER (ORDER BY k.baris), 5, '0')),
  k.nama_pasien, k.jenis_kelamin_pasien,
  k.tanggal_lahir_pasien, k.alamat_pasien, k.no_hp_pasien
FROM (
  SELECT b.*,
         ROW_NUMBER() OVER (
           PARTITION BY LOWER(b.nama_pasien), b.tanggal_lahir_pasien
           ORDER BY b.baris
         ) AS urut
  FROM pasien_bersih b
  WHERE b.nama_pasien <> ''
    AND b.jenis_kelamin_pasien IS NOT NULL
    AND b.tanggal_lahir_pasien IS NOT NULL
    AND b.tanggal_lahir_pasien <= CURDATE()
    AND NOT EXISTS (
      SELECT 1 FROM pasien p
      WHERE LOWER(TRIM(p.nama_pasien)) = LOWER(b.nama_pasien)
        AND p.tanggal_lahir_pasien = b.tanggal_lahir_pasien
    )
) AS k
CROSS JOIN (
  SELECT COALESCE(MAX(CAST(SUBSTRING(no_rekam_medis, 4) AS UNSIGNED)), 0) AS n
  FROM pasien
) AS maks
WHERE k.urut = 1;

-- === 5. VERIFIKASI DATA MASUK, DAFTAR BARIS DITOLAK, DAN PROFIL ULANG ===
SELECT id_pasien, no_rekam_medis, nama_pasien, jenis_kelamin_pasien,
       tanggal_lahir_pasien, alamat_pasien, no_hp_pasien
FROM pasien WHERE id_pasien > 12 ORDER BY id_pasien;

SELECT
  b.baris,
  i.nama AS nama_asli,
  i.jenis_kelamin AS jk_asli,
  i.tanggal_lahir AS tgl_asli,
  i.no_hp AS hp_asli,
  CASE
    WHEN b.nama_pasien = '' THEN 'DITOLAK: nama kosong (Kelengkapan)'
    WHEN b.jenis_kelamin_pasien IS NULL THEN 'DITOLAK: JK di luar kamus (Validitas)'
    WHEN i.tanggal_lahir NOT REGEXP '^[0-9]{2}/[0-9]{2}/[0-9]{4}$' THEN 'DITOLAK: format tanggal bukan dd/mm/yyyy (Konsistensi)'
    WHEN b.tanggal_lahir_pasien IS NULL THEN 'DITOLAK: tanggal mustahil di kalender (Validitas)'
    WHEN b.tanggal_lahir_pasien > CURDATE() THEN 'DITOLAK: tanggal lahir di masa depan (Akurasi)'
    WHEN EXISTS (
      SELECT 1 FROM pasien p
      WHERE p.id_pasien <= 12
        AND LOWER(TRIM(p.nama_pasien)) = LOWER(b.nama_pasien)
        AND p.tanggal_lahir_pasien = b.tanggal_lahir_pasien
    ) THEN 'DITOLAK: sudah terdaftar RM-00001 (Keunikan)'
    WHEN b.baris > (
      SELECT MIN(b2.baris) FROM pasien_bersih b2
      WHERE LOWER(b2.nama_pasien) = LOWER(b.nama_pasien)
        AND b2.tanggal_lahir_pasien = b.tanggal_lahir_pasien
        AND b2.nama_pasien <> ''
        AND b2.jenis_kelamin_pasien IS NOT NULL
        AND b2.tanggal_lahir_pasien IS NOT NULL
        AND b2.tanggal_lahir_pasien <= CURDATE()
    ) THEN 'DITOLAK: duplikat di dalam berkas impor (Keunikan)'
    WHEN b.alamat_pasien IS NULL AND b.no_hp_pasien IS NULL THEN 'LOLOS (catatan: alamat & HP NULL)'
    WHEN b.no_hp_pasien IS NULL THEN 'LOLOS (catatan: HP NULL)'
    ELSE 'LOLOS'
  END AS keterangan_audit
FROM pasien_bersih b
JOIN pasien_impor i ON i.baris = b.baris
ORDER BY b.baris;

-- Profil ulang data baru (id_pasien > 12)
SELECT
  COUNT(*) AS total_baru,
  SUM(CASE WHEN TRIM(nama_pasien) = '' THEN 1 ELSE 0 END) AS nama_kosong,
  SUM(CASE WHEN jenis_kelamin_pasien NOT IN ('Laki-laki', 'Perempuan') THEN 1 ELSE 0 END) AS jk_invalid,
  SUM(CASE WHEN tanggal_lahir_pasien > CURDATE() THEN 1 ELSE 0 END) AS tgl_masa_depan,
  SUM(CASE WHEN alamat_pasien IS NULL THEN 1 ELSE 0 END) AS alamat_kosong,
  SUM(CASE WHEN no_hp_pasien IS NULL THEN 1 ELSE 0 END) AS hp_kosong,
  SUM(CASE WHEN no_hp_pasien IS NOT NULL AND no_hp_pasien NOT REGEXP '^08[0-9]{8,11}$' THEN 1 ELSE 0 END) AS hp_tidak_baku
FROM pasien WHERE id_pasien > 12;