-- ============================================================================
-- Praktikum Basis Data - Pertemuan 07 (SELECT dan Fungsi Skalar)
-- Basis Data : kopma_042
-- Mahasiswa  : ADAM MAULANA FIRMANSYAH (25430042)
-- ============================================================================

-- KI-03: Barang di bawah stok minimum yang perlu dipesan ulang
-- Hasil harapan: 1 baris (MKN-001 Roti Cokelat, stok 4, stok_min 10, kurang 6)
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       (stok_min_barang - stok_barang) AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC, kode_barang ASC;

-- D.1.2a: Daftar barang kategori ATK atau minuman
-- Hasil harapan: 3 baris (ATK-001, ATK-002, MNM-001)
SELECT kode_barang, nama_barang, kategori_barang, harga_jual_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman')
ORDER BY kategori_barang ASC, kode_barang ASC;

-- D.1.2b: Nota penjualan pada rentang tanggal 20-22 September 2026
-- Hasil harapan: 0 baris (Empty set, nota September bertanggal 24-09-2026)
SELECT id_penjualan, no_nota_penjualan, tgl_penjualan, id_anggota
FROM penjualan
WHERE tgl_penjualan BETWEEN '2026-09-20 00:00:00' AND '2026-09-22 23:59:59'
ORDER BY tgl_penjualan ASC;

-- D.1.2c: Anggota yang belum memiliki nomor HP
-- Hasil harapan: 0 baris (Empty set, seluruh anggota memiliki nomor HP)
SELECT no_anggota, nama_anggota, no_hp_anggota, status_anggota
FROM anggota
WHERE no_hp_anggota IS NULL
ORDER BY no_anggota ASC;

-- D.2: Pencarian pola nama LIKE, CONCAT, IFNULL, DATE_FORMAT, CASE, LIMIT
-- Hasil harapan: 3 baris anggota yang namanya mengandung huruf 'a'
SELECT no_anggota,
       CONCAT(nama_anggota, ' (', prodi_anggota, ')') AS profil,
       IFNULL(no_hp_anggota, 'Belum diisi') AS kontak,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y') AS tgl_daftar,
       CASE WHEN status_anggota = 'aktif' THEN 'Diskon 5%' ELSE 'Normal' END AS hak_diskon
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY nama_anggota ASC
LIMIT 5;

-- D.3a: Lama keanggotaan dalam hari menggunakan DATEDIFF
-- Hasil harapan: 3 baris dengan klasifikasi status_lama ('lama' >= 180 hari)
SELECT no_anggota, nama_anggota, tgl_daftar_anggota,
       DATEDIFF(CURDATE(), tgl_daftar_anggota) AS lama_hari,
       CASE WHEN DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180 THEN 'baru' ELSE 'lama' END AS status_lama
FROM anggota
ORDER BY lama_hari ASC;

-- D.3b: Subtotal per baris pada nota PJ-2609-0142 (id_penjualan = 1)
-- Hasil harapan: 3 baris item dengan subtotal 12.000,00; 13.000,00; dan 4.000,00
SELECT id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan,
       FORMAT(qty_detail_penjualan * harga_satuan_detail_penjualan, 2, 'id_ID') AS subtotal
FROM detail_penjualan
WHERE id_penjualan = 1
ORDER BY id_barang ASC;

-- E.1: Nama barang huruf kapital dan harga format Rupiah
-- Hasil harapan: 5 baris barang dengan nama kapital dan harga format Rp
SELECT kode_barang,
       UPPER(nama_barang) AS nama_kapital,
       kategori_barang,
       CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID')) AS harga_rupiah,
       stok_barang
FROM barang
ORDER BY kode_barang ASC;

-- E.2: Perbaikan prioritas operator OR dan AND menggunakan tanda kurung
-- Hasil harapan: 3 baris barang ATK atau minuman dengan stok di atas 20
SELECT kode_barang, nama_barang, kategori_barang, stok_barang
FROM barang
WHERE (kategori_barang = 'ATK' OR kategori_barang = 'minuman')
  AND stok_barang > 20
ORDER BY kode_barang ASC;
