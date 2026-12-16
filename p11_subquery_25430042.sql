-- p11_subquery_25430042.sql | Mahasiswa: Adam Maulana Firmansyah (25430042)
-- Tugas Mandiri Proyek: Klinik Bunda_AMF (klinik_042) | Modul 11: Subquery & Operasi Himpunan
USE klinik_042;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- 1. Subquery Skalar: Obat dengan harga satuan di atas rata-rata semua obat
SELECT kode_obat, nama_obat, satuan_obat, harga_satuan_obat
FROM obat
WHERE harga_satuan_obat > (SELECT AVG(harga_satuan_obat) FROM obat)
ORDER BY harga_satuan_obat DESC;

-- 2. Subquery Berkorelasi NOT EXISTS: Obat di master yang belum pernah diresepkan
SELECT o.kode_obat, o.nama_obat, o.stok_obat, o.status_aktif_obat
FROM obat o
WHERE NOT EXISTS (
  SELECT 1 FROM detail_resep dr WHERE dr.id_obat = o.id_obat
);

-- 3. Uji Jebakan NOT IN pada data proyek klinik_042 (perbandingan dengan NOT EXISTS)
-- Catatan: detail_resep.id_obat dan kunjungan.id_pasien bertipe NOT NULL, sehingga NOT IN aman di tabel ini.
SELECT kode_obat, nama_obat
FROM obat
WHERE id_obat NOT IN (SELECT id_obat FROM detail_resep);

-- Simulasi kasus uji jebakan NULL pada kolom diagnosa / sub-daftar yang mengandung NULL:
SELECT kode_obat, nama_obat
FROM obat
WHERE id_obat NOT IN (SELECT id_obat FROM detail_resep WHERE id_obat IS NOT NULL
                      UNION ALL SELECT NULL);

-- 4. Tabel Turunan (Derived Table): Rata-rata nilai transaksi obat per kunjungan beresep
SELECT COUNT(*) AS jumlah_kunjungan_beresep,
       ROUND(AVG(t.total_resep), 2) AS rata_nilai_resep_per_kunjungan,
       MAX(t.total_resep) AS resep_tertinggi
FROM (
  SELECT dr.id_kunjungan,
         SUM(dr.jumlah_obat * dr.harga_satuan_saat_kunjungan) AS total_resep
  FROM detail_resep dr
  GROUP BY dr.id_kunjungan
) AS t;

-- 5. Operasi Himpunan EXCEPT: Obat yang ada di master tetapi belum pernah masuk detail_resep
SELECT id_obat FROM obat
EXCEPT
SELECT id_obat FROM detail_resep;

-- 6. Operasi Himpunan UNION ALL: Daftar kontak gabungan pasien dan nama dokter aktif klinik
SELECT nama_pasien AS nama, COALESCE(no_hp_pasien, '-') AS info_kontak, 'Pasien' AS kategori
FROM pasien
UNION ALL
SELECT nama_dokter AS nama, kode_dokter AS info_kontak, 'Dokter' AS kategori
FROM dokter
WHERE status_aktif_dokter = 'aktif'
ORDER BY kategori ASC, nama ASC;
