# Basis Data Klinik `Bunda_AMF` (`klinik_042`)

Repositori praktikum dan serah terima proyek akhir **Basis Data** (Pertemuan 1–16) untuk sistem operasional (OLTP) layanan kesehatan ibu dan anak **Klinik Bunda_AMF**.

> **Catatan retensi Buku 2:** Repositori dan basis data `klinik_042` **jangan dihapus** karena akan dimigrasikan ke **MariaDB 12.3** pada Pertemuan 1 Buku 2.

## Identitas Proyek

| Atribut | Nilai |
| :--- | :--- |
| **Mahasiswa** | Adam Maulana Firmansyah (`25430042`) — Kelas B |
| **Dosen Pengampu** | Dedi Irawan, S.Kom., M.T.I. |
| **Tema / Organisasi** | Klinik — `Bunda_AMF` |
| **Basis Data Proyek** | `klinik_042` (latihan paralel: `kopma_042`) |
| **Parameter Personal** | $P = 7$ (maksimal item resep $P+2 = 9$; diskon kontrol ulang $\le 7$ hari = `7%`) |
| **Lingkungan** | XAMPP / MariaDB `10.4.32` (`InnoDB`, `utf8mb4`) |
| **Repositori** | <https://github.com/adam25430042/basisdata-25430042> |

## Lingkup Data & Skema Akhir

- **9 tabel utama (3NF):** `poli`, `dokter`, `jadwal_praktik`, `petugas`, `pasien`, `obat`, `kunjungan`, `detail_resep`, `pembayaran`.
- **2 tabel staging kualitas data (P15):** `pasien_impor`, `pasien_bersih`.
- **9 view per peran (P13):** `v_daftar_pasien`, `v_daftar_jadwal_dokter`, `v_obat_resep`, `v_obat_aktif`, `v_obat_menipis`, `v_kasir_tagihan`, `v_kasir_pembayaran`, `v_admin_pendapatan_harian`, `v_admin_kinerja_poli`.
- **Rincian kolom, tipe data, `CHECK`, `FK`, dan `UNIQUE`:** lihat [`kamus_data_25430042.md`](kamus_data_25430042.md).

## Cara Instalasi Bersih dari Nol

1. Pastikan layanan MySQL/MariaDB pada XAMPP aktif dan berada di folder root repositori.
2. Buat basis data `klinik_042` dan akun kerja/tamu (ganti seluruh placeholder `<password_...>` terlebih dahulu):
   ```sql
   SOURCE p01_lingkungan_25430042.sql;
   ```
3. Jalankan skrip instalasi terintegrasi (DDL → data dasar → view → kualitas data):
   ```sql
   SOURCE install_uas_25430042.sql;
   ```
   Hasil instalasi menghasilkan **217 baris** di 9 tabel utama (`212` baris P06 + `5` pasien bersih P15 `RM-00013`–`RM-00017`), `24` baris di 2 tabel staging (`pasien_impor` 12, `pasien_bersih` 12), dan `9` view.
4. *(Opsional)* Jalankan transaksi P14 (`SOURCE p14_transaksi_25430042.sql;`) bila ingin menerapkan Skenario 1 (`KJ-0071` menjadi lunas `KW-2611-0071`, sehingga `detail_resep` = `22` baris, `pembayaran` = `71` baris, total `220` baris di 9 tabel utama) serta demo `ROLLBACK`.
5. Jalankan `p13_role_25430042.sql` **secara terpisah sebagai `root`** setelah mengganti seluruh placeholder `<password_...>`. Jangan pernah meng-*commit* password asli ke Git.

## Daftar Peran dan Hak Akses (`p13_role_25430042.sql`)

| Role | Akun Contoh | Objek yang Diberi Akses | Hak | Pembatasan Privasi / Data Pribadi |
| :--- | :--- | :--- | :--- | :--- |
| `r_kln_daftar_042` | `kln_daftar_042@localhost` | `v_daftar_pasien`, `v_daftar_jadwal_dokter` | `SELECT` | Tanpa `keluhan`, `diagnosa`, resep, maupun rincian pembayaran |
| `r_kln_obat_042` | `kln_obat_042@localhost` | `v_obat_resep`, `v_obat_menipis` (`SELECT`); `v_obat_aktif` (`SELECT, UPDATE`) | Terbatas (`WITH CHECK OPTION` pada `v_obat_aktif`) | Tanpa kontak pasien, alamat, maupun `keluhan`/`diagnosa` |
| `r_kln_kasir_042` | `kln_kasir_042@localhost` | `v_kasir_tagihan`, `v_kasir_pembayaran` | `SELECT` | Tanpa alamat, nomor HP, tanggal lahir, `keluhan`, dan `diagnosa` |
| `r_kln_admin_042` | `kln_admin_042@localhost` | `v_admin_pendapatan_harian`, `v_admin_kinerja_poli` | `SELECT` | Agregasi anonim tanpa identitas pribadi pasien |

Akun teknis pada `p01_lingkungan_25430042.sql`: `dev_042@localhost` (`ALL PRIVILEGES` pada `klinik_042.*`), `mhs_042@localhost` (`ALL PRIVILEGES` pada `kopma_042.*`), dan `tamu_042@localhost` (`SELECT` pada `kopma_042.*`).

## Daftar Perubahan Sejak UTS (Pertemuan 9–16)

| Pertemuan | Ringkasan Perubahan | Berkas Utama | Commit Terkait |
| :--- | :--- | :--- | :--- |
| **P09** | Agregasi, `GROUP BY`, `HAVING`, dan `WITH ROLLUP` (6 laporan proyek) | `p09_agregasi_25430042.sql`, `laporan/p09_laporan_25430042.md` | `4f7ca39`, `1df0d49`, `82298d1` |
| **P10** | `INNER JOIN` multi-tabel, `LEFT JOIN` data tanpa pasangan, `SELF JOIN` | `p10_join_25430042.sql`, `laporan/p10_laporan_25430042.md` | `56d6b1f`, `a2d6cdf` |
| **P11** | Subquery skalar, `NOT EXISTS`, uji jebakan `NOT IN`/`NULL`, *derived table*, `EXCEPT`/`UNION ALL` | `p11_subquery_25430042.sql`, `laporan/p11_laporan_25430042.md` | `5b6933a`, `b7cc46a` |
| **P12** | CTE, CTE rekursif deteksi hari kosong, `RANK`/`DENSE_RANK`/`ROW_NUMBER`, *running total*, `LAG` | `p12_cte_window_25430042.sql`, `laporan/p12_laporan_25430042.md` | `d81e470`, `bfd2458` |
| **P13** | 9 view per peran, `WITH CHECK OPTION`, 4 role & user terpisah, pembersihan UTF-8 BOM | `p13_view_25430042.sql`, `p13_role_25430042.sql`, `laporan/p13_laporan_25430042.md` | `85f8b14`, `938bb10`, `0bb09dc` |
| **P14** | Transaksi ACID `COMMIT`/`ROLLBACK` (Skenario 1 `KJ-0071` lunas; Skenario 2–4 uji `AB-05`, `AB-07`, `AB-04`) | `p14_transaksi_25430042.sql`, `laporan/p14_laporan_25430042.md` | `8acb72a`, `9f1261e` |
| **P15** | Audit & pembersihan kualitas data 12 baris `pasien_impor` -> 5 pasien baru (`RM-00013`–`RM-00017`) | `p15_kualitas_25430042.sql`, `p15_audit_kualitas_25430042.md`, `laporan/p15_laporan_25430042.md` | `814da6a`, `1694664` |
| **P16** | Paket serah terima UAS, skrip instalasi terintegrasi, kamus data final, peta KI/AB & refleksi | `install_uas_25430042.sql`, `kamus_data_25430042.md`, `p16_uas_25430042.md`, `laporan/p16_laporan_25430042.md` | *(commit P16)* |

*(Koreksi dokumentasi dari P08: `p02_kebutuhan_data_25430042.md` mendefinisikan 13 aturan bisnis `AB-01`–`AB-13` dan 8 KI inti `KI-01`–`KI-08`; `KI-01b` serta `KI-09`–`KI-11` ditambahkan sebagai perluasan kueri satu tabel pada P07.)*

## Berkas Serah Terima Utama

- [`install_uas_25430042.sql`](install_uas_25430042.sql) — instalasi bersih terintegrasi
- [`kamus_data_25430042.md`](kamus_data_25430042.md) — kamus data final sesuai skema terakhir
- [`p16_uas_25430042.md`](p16_uas_25430042.md) — peta KI/AB, keamanan peran, catatan modifikasi, dan refleksi P1–P16
- [`laporan/p16_laporan_25430042.md`](laporan/p16_laporan_25430042.md) — laporan akhir Pertemuan 16