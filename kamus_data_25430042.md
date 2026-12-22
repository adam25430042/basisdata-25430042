# Kamus Data Final — Klinik `Bunda_AMF` (`klinik_042`)

- **Mahasiswa / NIM:** Adam Maulana Firmansyah / `25430042` (Kelas B)
- **Dosen Pengampu:** Dedi Irawan, S.Kom., M.T.I.
- **Mesin / Lingkungan:** MariaDB `10.4.32` | `InnoDB` | `utf8mb4`
- **Acuan Sumber:** `information_schema` basis data aktif `klinik_042` (kondisi akhir Pertemuan 16)

---

## 1. Ringkasan Tabel

| No | Tabel | Jenis | Baris (`klinik_042` aktif) | Baris Pasca-`install_uas` | Keterangan |
| :---: | :--- | :--- | :---: | :---: | :--- |
| 1 | `poli` | Master | 5 | 5 | Daftar poli layanan dan tarif dasar konsultasi |
| 2 | `dokter` | Master | 6 | 6 | Daftar dokter (termasuk `nonaktif`, retensi `AB-12`) |
| 3 | `jadwal_praktik` | Master | 12 | 12 | Sesi praktik per hari & jam mulai (`07:00`, `15:30`, `20:00`) |
| 4 | `petugas` | Master | 5 | 5 | Petugas operasional (`pendaftaran`, `obat`, `kasir`, `admin`) |
| 5 | `pasien` | Master | 17 | 17 | 12 pasien P06 + 5 pasien bersih P15 (`RM-00013`–`RM-00017`) |
| 6 | `obat` | Master | 10 | 10 | Katalog obat, harga satuan, stok, dan status aktif |
| 7 | `kunjungan` | Transaksi | 72 | 72 | Registrasi & rekam pemeriksaan (`KJ-0071` lunas pasca-P14) |
| 8 | `detail_resep` | Detail Transaksi | 22 | 20 | 20 baris P06 + 2 baris resep `KJ-0071` (P14) |
| 9 | `pembayaran` | Transaksi | 71 | 70 | 70 kuitansi P06 + `KW-2611-0071` (P14) |
| 10 | `pasien_impor` | Staging (P15) | 12 | 12 | Data mentah impor pasien untuk audit kualitas |
| 11 | `pasien_bersih` | Staging (P15) | 12 | 12 | Hasil pembersihan/standarisasi dari `pasien_impor` |

---

## 2. Struktur Kolom 9 Tabel Utama

### 2.1 `poli`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_poli` | `smallint(5) unsigned` | NO | `PK` | `auto_increment` | Kunci primer pengganti |
| `kode_poli` | `char(5)` | NO | `UNI` (`uq_poli_kode`) | `NULL` | Kode poli (`PL-01`..`PL-05`) |
| `nama_poli` | `varchar(50)` | NO | — | `NULL` | Nama layanan poli |
| `tarif_konsultasi_poli` | `decimal(12,2)` | NO | — | `NULL` | Tarif konsultasi (`>= 0`, `ck_poli_tarif`) |

### 2.2 `dokter`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_dokter` | `smallint(5) unsigned` | NO | `PK` | `auto_increment` | Kunci primer pengganti |
| `kode_dokter` | `char(5)` | NO | `UNI` (`uq_dokter_kode`) | `NULL` | Kode dokter (`DR-01`..`DR-06`) |
| `id_poli` | `smallint(5) unsigned` | NO | `FK` (`fk_dokter_poli`) | `NULL` | Merujuk `poli.id_poli` |
| `nama_dokter` | `varchar(100)` | NO | — | `NULL` | Nama lengkap dokter |
| `status_aktif_dokter` | `enum('aktif','nonaktif')` | NO | — | `'aktif'` | Status aktif praktik (`AB-12`) |

### 2.3 `jadwal_praktik`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_jadwal` | `smallint(5) unsigned` | NO | `PK` | `auto_increment` | Kunci primer jadwal |
| `id_dokter` | `smallint(5) unsigned` | NO | `FK` (`fk_jadwal_dokter`), `UNI` | `NULL` | Merujuk `dokter.id_dokter` |
| `hari_praktik` | `enum('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu')` | NO | `UNI` | `NULL` | Hari praktik dokter |
| `jam_mulai_sesi` | `time` | NO | `UNI` | `NULL` | Hanya `07:00:00`, `15:30:00`, `20:00:00` (`ck_jadwal_sesi`, `AB-03`) |

*Unik komposit `uq_jadwal_dokter_sesi`: mencegah jadwal ganda untuk dokter dan sesi yang sama.*

### 2.4 `petugas`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_petugas` | `smallint(5) unsigned` | NO | `PK` | `auto_increment` | Kunci primer petugas |
| `kode_petugas` | `char(5)` | NO | `UNI` (`uq_petugas_kode`) | `NULL` | Kode petugas (`PT-01`..`PT-05`) |
| `nama_petugas` | `varchar(100)` | NO | — | `NULL` | Nama lengkap petugas |
| `peran_petugas` | `enum('pendaftaran','obat','kasir','admin')` | NO | — | `NULL` | Peran operasional klinik |

### 2.5 `pasien`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_pasien` | `int(10) unsigned` | NO | `PK` | `auto_increment` | Kunci primer pasien |
| `no_rekam_medis` | `char(8)` | NO | `UNI` (`uq_pasien_rm`) | `NULL` | Nomor RM unik `RM-xxxxx` (`AB-02`) |
| `nama_pasien` | `varchar(100)` | NO | — | `NULL` | Nama pasien (data pribadi) |
| `jenis_kelamin_pasien` | `enum('Laki-laki','Perempuan')` | NO | — | `NULL` | Jenis kelamin baku |
| `tanggal_lahir_pasien` | `date` | NO | — | `NULL` | Tanggal lahir (`<= CURDATE()` dijaga audit P15) |
| `alamat_pasien` | `varchar(200)` | YES | — | `NULL` | Alamat domisili opsional (data pribadi) |
| `no_hp_pasien` | `varchar(15)` | YES | — | `NULL` | Nomor HP baku `08...` opsional (data pribadi) |

### 2.6 `obat`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_obat` | `smallint(5) unsigned` | NO | `PK` | `auto_increment` | Kunci primer obat |
| `kode_obat` | `char(6)` | NO | `UNI` (`uq_obat_kode`) | `NULL` | Kode obat (`OB-001`..`OB-010`) |
| `nama_obat` | `varchar(100)` | NO | — | `NULL` | Nama obat |
| `kekuatan_obat` | `varchar(20)` | NO | — | `NULL` | Kekuatan/dosis sediaan |
| `satuan_obat` | `varchar(20)` | NO | — | `NULL` | Satuan penyerahan |
| `harga_satuan_obat` | `decimal(12,2)` | NO | — | `NULL` | Harga jual saat ini (`>= 0`, `ck_obat_harga`) |
| `stok_obat` | `int(11)` | NO | — | `0` | Stok tersedia (`>= 0`, `ck_obat_stok`, `AB-07`) |
| `stok_minimum_obat` | `int(11)` | NO | — | `0` | Batas peringatan restok (`>= 0`, `ck_obat_stokmin`) |
| `status_aktif_obat` | `enum('aktif','nonaktif')` | NO | — | `'aktif'` | Status aktif obat (`AB-12`) |

### 2.7 `kunjungan`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_kunjungan` | `int(10) unsigned` | NO | `PK` | `auto_increment` | Kunci primer kunjungan |
| `no_kunjungan` | `char(7)` | NO | `UNI` (`uq_kunjungan_no`) | `NULL` | Nomor kunjungan `KJ-xxxx` (`AB-01`) |
| `tanggal_kunjungan` | `date` | NO | — | `NULL` | Tanggal kunjungan |
| `id_pasien` | `int(10) unsigned` | NO | `FK` (`fk_kunjungan_pasien`) | `NULL` | Merujuk `pasien.id_pasien` |
| `id_jadwal` | `smallint(5) unsigned` | NO | `FK` (`fk_kunjungan_jadwal`) | `NULL` | Merujuk `jadwal_praktik.id_jadwal` (`AB-03`, `AB-13`) |
| `id_poli` | `smallint(5) unsigned` | NO | `FK` (`fk_kunjungan_poli`) | `NULL` | Snapshot poli saat kunjungan (`AB-04`) |
| `id_petugas` | `smallint(5) unsigned` | NO | `FK` (`fk_kunjungan_petugas`) | `NULL` | Petugas pendaftar |
| `keluhan` | `varchar(500)` | YES | — | `NULL` | Data kesehatan sensitif (`AB-10`) |
| `diagnosa` | `varchar(255)` | YES | — | `NULL` | `NULL` = belum diperiksa; sensitif (`AB-10`) |
| `biaya_konsultasi` | `decimal(12,2)` | NO | — | `NULL` | Snapshot tarif saat kunjungan (`>= 0`, `ck_kunjungan_biaya`, `AB-06`) |

### 2.8 `detail_resep`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_kunjungan` | `int(10) unsigned` | NO | `PK`, `FK` (`fk_resep_kunjungan`) | `NULL` | Merujuk `kunjungan.id_kunjungan` |
| `id_obat` | `smallint(5) unsigned` | NO | `PK`, `FK` (`fk_resep_obat`) | `NULL` | Merujuk `obat.id_obat` (`PK` komposit mencegah duplikat obat, `AB-05`) |
| `aturan_pakai` | `varchar(30)` | NO | — | `NULL` | Aturan pakai obat (sensitif, `AB-10`) |
| `jumlah_obat` | `smallint(6)` | NO | — | `NULL` | Jumlah obat (`> 0`, `ck_resep_jumlah`) |
| `harga_satuan_saat_kunjungan` | `decimal(12,2)` | NO | — | `NULL` | Snapshot harga saat resep (`>= 0`, `ck_resep_harga`, `AB-06`) |

### 2.9 `pembayaran`
| Kolom | Tipe Data | Null | Kunci | Default / Extra | Keterangan |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `id_pembayaran` | `int(10) unsigned` | NO | `PK` | `auto_increment` | Kunci primer pembayaran |
| `no_kuitansi` | `char(12)` | NO | `UNI` (`uq_bayar_kuitansi`) | `NULL` | Nomor kuitansi `KW-yymm-xxxx` (`AB-11`) |
| `id_kunjungan` | `int(10) unsigned` | NO | `UNI` (`uq_bayar_kunjungan`), `FK` | `NULL` | Relasi 1:1 ke `kunjungan.id_kunjungan` |
| `id_petugas` | `smallint(5) unsigned` | NO | `FK` (`fk_bayar_petugas`) | `NULL` | Petugas kasir |
| `tanggal_jam_bayar` | `datetime` | NO | — | `NULL` | Waktu pelunasan |
| `jumlah_dibayar` | `decimal(12,2)` | NO | — | `NULL` | Total setelah diskon bila kontrol <= 7 hari (`>= 0`, `ck_bayar_jumlah`) |

---

## 3. Tabel Staging Kualitas Data (P15)

### 3.1 `pasien_impor`
`baris` (`int(11)`, `PK`), `nama` (`varchar(120)`, `NULL`), `jenis_kelamin` (`varchar(30)`, `NULL`), `tanggal_lahir` (`varchar(20)`, `NULL`), `alamat` (`varchar(200)`, `NULL`), `no_hp` (`varchar(30)`, `NULL`).

### 3.2 `pasien_bersih`
`baris` (`int(11)`, `NO`), `nama_pasien` (`text`, `NULL`), `jenis_kelamin_pasien` (`varchar(9)`, `NULL`), `tanggal_lahir_pasien` (`date`, `NULL`), `alamat_pasien` (`varchar(200)`, `NULL`), `no_hp_pasien` (`varchar(119)`, `NULL`).

---

## 4. Daftar Constraint Aktif

### 4.1 `CHECK` (9 Constraint)
| Tabel | Nama Constraint | Ekspresi |
| :--- | :--- | :--- |
| `detail_resep` | `ck_resep_harga` | `harga_satuan_saat_kunjungan >= 0` |
| `detail_resep` | `ck_resep_jumlah` | `jumlah_obat > 0` |
| `jadwal_praktik` | `ck_jadwal_sesi` | `jam_mulai_sesi in ('07:00:00','15:30:00','20:00:00')` |
| `kunjungan` | `ck_kunjungan_biaya` | `biaya_konsultasi >= 0` |
| `obat` | `ck_obat_harga` | `harga_satuan_obat >= 0` |
| `obat` | `ck_obat_stok` | `stok_obat >= 0` |
| `obat` | `ck_obat_stokmin` | `stok_minimum_obat >= 0` |
| `pembayaran` | `ck_bayar_jumlah` | `jumlah_dibayar >= 0` |
| `poli` | `ck_poli_tarif` | `tarif_konsultasi_poli >= 0` |

### 4.2 `FOREIGN KEY` (10 Constraint — Semua `ON DELETE RESTRICT`)
| Tabel Asal | Nama Constraint | Kolom Asal | Tabel & Kolom Tujuan |
| :--- | :--- | :--- | :--- |
| `detail_resep` | `fk_resep_kunjungan` | `id_kunjungan` | `kunjungan.id_kunjungan` |
| `detail_resep` | `fk_resep_obat` | `id_obat` | `obat.id_obat` |
| `dokter` | `fk_dokter_poli` | `id_poli` | `poli.id_poli` |
| `jadwal_praktik` | `fk_jadwal_dokter` | `id_dokter` | `dokter.id_dokter` |
| `kunjungan` | `fk_kunjungan_jadwal` | `id_jadwal` | `jadwal_praktik.id_jadwal` |
| `kunjungan` | `fk_kunjungan_pasien` | `id_pasien` | `pasien.id_pasien` |
| `kunjungan` | `fk_kunjungan_petugas` | `id_petugas` | `petugas.id_petugas` |
| `kunjungan` | `fk_kunjungan_poli` | `id_poli` | `poli.id_poli` |
| `pembayaran` | `fk_bayar_kunjungan` | `id_kunjungan` | `kunjungan.id_kunjungan` |
| `pembayaran` | `fk_bayar_petugas` | `id_petugas` | `petugas.id_petugas` |

### 4.3 `UNIQUE` (9 Constraint)
`uq_poli_kode` (`poli.kode_poli`), `uq_dokter_kode` (`dokter.kode_dokter`), `uq_jadwal_dokter_sesi` (`jadwal_praktik`), `uq_petugas_kode` (`petugas.kode_petugas`), `uq_pasien_rm` (`pasien.no_rekam_medis`), `uq_obat_kode` (`obat.kode_obat`), `uq_kunjungan_no` (`kunjungan.no_kunjungan`), `uq_bayar_kuitansi` (`pembayaran.no_kuitansi`), `uq_bayar_kunjungan` (`pembayaran.id_kunjungan`).

---

## 5. Daftar View per Peran (9 View — `p13_view_25430042.sql`)

| View | Peran | Fungsi & Perlindungan Data |
| :--- | :--- | :--- |
| `v_daftar_pasien` | `r_kln_daftar_042` | Identitas & kontak pasien tanpa rekam medis (`keluhan`/`diagnosa`) |
| `v_daftar_jadwal_dokter` | `r_kln_daftar_042` | Jadwal praktik dokter aktif per hari/sesi |
| `v_obat_resep` | `r_kln_obat_042` | Rincian resep obat tanpa alamat/HP/`keluhan`/`diagnosa` |
| `v_obat_aktif` | `r_kln_obat_042` | Master obat aktif (`UPDATE` dibatasi `WITH CHECK OPTION`) |
| `v_obat_menipis` | `r_kln_obat_042` | Daftar obat aktif di bawah stok minimum |
| `v_kasir_tagihan` | `r_kln_kasir_042` | Rincian biaya konsultasi & obat tanpa data medis/kontak pribadi |
| `v_kasir_pembayaran` | `r_kln_kasir_042` | Riwayat kuitansi pembayaran |
| `v_admin_pendapatan_harian` | `r_kln_admin_042` | Rekap pendapatan harian anonim |
| `v_admin_kinerja_poli` | `r_kln_admin_042` | Rekap kinerja poli anonim |