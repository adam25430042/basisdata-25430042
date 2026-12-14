-- p05_ddl_25430042.sql
-- DDL proyek Klinik Bunda_AMF (klinik_042). Dapat dijalankan ulang dari basis data kosong.
-- Kode AB-xx merujuk p02_kebutuhan_data_25430042.md.
-- AB-12: data kunjungan, resep, dan pembayaran tidak dihapus, sehingga tidak ada
-- ON DELETE CASCADE: semua kunci tamu memakai aksi bawaan (RESTRICT).
-- USE klinik_042; (mengikuti basis data aktif pada sesi)

DROP TABLE IF EXISTS pembayaran;
DROP TABLE IF EXISTS detail_resep;
DROP TABLE IF EXISTS kunjungan;
DROP TABLE IF EXISTS jadwal_praktik;
DROP TABLE IF EXISTS dokter;
DROP TABLE IF EXISTS obat;
DROP TABLE IF EXISTS pasien;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS poli;

CREATE TABLE poli (
  id_poli               SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode_poli             CHAR(5) NOT NULL,
  nama_poli             VARCHAR(50) NOT NULL,
  tarif_konsultasi_poli DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_poli),
  UNIQUE KEY uq_poli_kode (kode_poli),
  -- kamus data: tarif konsultasi bilangan bulat >= 0 (rupiah)
  CONSTRAINT ck_poli_tarif CHECK (tarif_konsultasi_poli >= 0)
) ENGINE=InnoDB;

CREATE TABLE petugas (
  id_petugas    SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode_petugas  CHAR(5) NOT NULL,
  nama_petugas  VARCHAR(100) NOT NULL,
  peran_petugas ENUM('pendaftaran','obat','kasir','admin') NOT NULL,
  PRIMARY KEY (id_petugas),
  UNIQUE KEY uq_petugas_kode (kode_petugas)
) ENGINE=InnoDB;

CREATE TABLE pasien (
  id_pasien            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  no_rekam_medis       CHAR(8) NOT NULL,
  nama_pasien          VARCHAR(100) NOT NULL,
  jenis_kelamin_pasien ENUM('Laki-laki','Perempuan') NOT NULL,
  tanggal_lahir_pasien DATE NOT NULL,
  alamat_pasien        VARCHAR(200) NULL,
  no_hp_pasien         VARCHAR(15) NULL,
  PRIMARY KEY (id_pasien),
  -- AB-02: nomor rekam medis unik (format RM-xxxxx)
  UNIQUE KEY uq_pasien_rm (no_rekam_medis)
) ENGINE=InnoDB;

CREATE TABLE obat (
  id_obat           SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode_obat         CHAR(6) NOT NULL,
  nama_obat         VARCHAR(100) NOT NULL,
  kekuatan_obat     VARCHAR(20) NOT NULL,
  satuan_obat       VARCHAR(20) NOT NULL,
  harga_satuan_obat DECIMAL(12,2) NOT NULL,
  stok_obat         INT NOT NULL DEFAULT 0,
  stok_minimum_obat INT NOT NULL DEFAULT 0,
  status_aktif_obat ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (id_obat),
  UNIQUE KEY uq_obat_kode (kode_obat),
  -- kamus data: harga satuan bilangan bulat >= 0 (rupiah)
  CONSTRAINT ck_obat_harga CHECK (harga_satuan_obat >= 0),
  -- AB-07: stok obat tidak boleh negatif
  CONSTRAINT ck_obat_stok CHECK (stok_obat >= 0),
  CONSTRAINT ck_obat_stokmin CHECK (stok_minimum_obat >= 0)
) ENGINE=InnoDB;

CREATE TABLE dokter (
  id_dokter           SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode_dokter         CHAR(5) NOT NULL,
  id_poli             SMALLINT UNSIGNED NOT NULL,
  nama_dokter         VARCHAR(100) NOT NULL,
  -- AB-12: dokter yang tidak lagi praktik ditandai nonaktif, tidak dihapus
  status_aktif_dokter ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',
  PRIMARY KEY (id_dokter),
  UNIQUE KEY uq_dokter_kode (kode_dokter),
  CONSTRAINT fk_dokter_poli FOREIGN KEY (id_poli)
    REFERENCES poli (id_poli)
) ENGINE=InnoDB;

CREATE TABLE jadwal_praktik (
  id_jadwal      SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_dokter      SMALLINT UNSIGNED NOT NULL,
  hari_praktik   ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  jam_mulai_sesi TIME NOT NULL,
  PRIMARY KEY (id_jadwal),
  -- AB-03: satu dokter tidak punya dua jadwal yang sama pada hari dan sesi yang sama
  UNIQUE KEY uq_jadwal_dokter_sesi (id_dokter, hari_praktik, jam_mulai_sesi),
  CONSTRAINT fk_jadwal_dokter FOREIGN KEY (id_dokter)
    REFERENCES dokter (id_dokter),
  -- AB-03: hanya ada tiga sesi praktik (07.00, 15.30, 20.00)
  CONSTRAINT ck_jadwal_sesi CHECK (jam_mulai_sesi IN ('07:00:00','15:30:00','20:00:00'))
) ENGINE=InnoDB;

CREATE TABLE kunjungan (
  id_kunjungan      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  no_kunjungan      CHAR(7) NOT NULL,
  tanggal_kunjungan DATE NOT NULL,
  id_pasien         INT UNSIGNED NOT NULL,
  id_jadwal         SMALLINT UNSIGNED NOT NULL,
  id_poli           SMALLINT UNSIGNED NOT NULL,
  id_petugas        SMALLINT UNSIGNED NOT NULL,
  keluhan           VARCHAR(500) NULL,
  diagnosa          VARCHAR(255) NULL,
  biaya_konsultasi  DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_kunjungan),
  -- AB-01: nomor kunjungan unik (format KJ-xxxx)
  UNIQUE KEY uq_kunjungan_no (no_kunjungan),
  -- AB-01: setiap kunjungan tepat satu pasien
  CONSTRAINT fk_kunjungan_pasien FOREIGN KEY (id_pasien)
    REFERENCES pasien (id_pasien),
  -- AB-13: jadwal praktik menentukan dokter, sehingga kunjungan tidak menyimpan dokter
  CONSTRAINT fk_kunjungan_jadwal FOREIGN KEY (id_jadwal)
    REFERENCES jadwal_praktik (id_jadwal),
  -- AB-04: poli saat kunjungan dicatat per kunjungan (potret historis)
  CONSTRAINT fk_kunjungan_poli FOREIGN KEY (id_poli)
    REFERENCES poli (id_poli),
  -- petugas pendaftaran yang mencatat kunjungan
  CONSTRAINT fk_kunjungan_petugas FOREIGN KEY (id_petugas)
    REFERENCES petugas (id_petugas),
  -- AB-06: tarif konsultasi disimpan per kunjungan dan tidak negatif
  CONSTRAINT ck_kunjungan_biaya CHECK (biaya_konsultasi >= 0)
) ENGINE=InnoDB;

CREATE TABLE detail_resep (
  id_kunjungan                INT UNSIGNED NOT NULL,
  id_obat                     SMALLINT UNSIGNED NOT NULL,
  aturan_pakai                VARCHAR(30) NOT NULL,
  jumlah_obat                 SMALLINT NOT NULL,
  harga_satuan_saat_kunjungan DECIMAL(12,2) NOT NULL,
  -- AB-05: satu obat tidak diresepkan dua kali pada kunjungan yang sama
  PRIMARY KEY (id_kunjungan, id_obat),
  CONSTRAINT fk_resep_kunjungan FOREIGN KEY (id_kunjungan)
    REFERENCES kunjungan (id_kunjungan),
  CONSTRAINT fk_resep_obat FOREIGN KEY (id_obat)
    REFERENCES obat (id_obat),
  -- AB-05: jumlah obat positif
  CONSTRAINT ck_resep_jumlah CHECK (jumlah_obat > 0),
  -- AB-06: harga satuan saat kunjungan disimpan per baris resep dan tidak negatif
  CONSTRAINT ck_resep_harga CHECK (harga_satuan_saat_kunjungan >= 0)
) ENGINE=InnoDB;

CREATE TABLE pembayaran (
  id_pembayaran     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  no_kuitansi       CHAR(12) NOT NULL,
  id_kunjungan      INT UNSIGNED NOT NULL,
  id_petugas        SMALLINT UNSIGNED NOT NULL,
  tanggal_jam_bayar DATETIME NOT NULL,
  jumlah_dibayar    DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_pembayaran),
  -- AB-11: nomor kuitansi unik, dan satu kunjungan hanya punya satu pembayaran
  UNIQUE KEY uq_bayar_kuitansi (no_kuitansi),
  UNIQUE KEY uq_bayar_kunjungan (id_kunjungan),
  CONSTRAINT fk_bayar_kunjungan FOREIGN KEY (id_kunjungan)
    REFERENCES kunjungan (id_kunjungan),
  -- kasir yang menerima pembayaran
  CONSTRAINT fk_bayar_petugas FOREIGN KEY (id_petugas)
    REFERENCES petugas (id_petugas),
  -- AB-11: jumlah dibayar tidak negatif
  CONSTRAINT ck_bayar_jumlah CHECK (jumlah_dibayar >= 0)
) ENGINE=InnoDB;

-- Belum dapat dijaga constraint (melibatkan banyak baris atau lebih dari satu tabel,
-- atau bergantung pada waktu), ditandai untuk Modul 14:
-- AB-04 (poli kunjungan sama dengan poli dokter saat kunjungan),
-- AB-05 (paling banyak 9 jenis obat per kunjungan, P + 2),
-- AB-07 (obat tidak diserahkan melebihi stok),
-- AB-08 dan AB-09 (total biaya dan diskon 7% untuk kontrol ulang dalam 7 hari, dihitung),
-- AB-10 (pembatasan akses per peran, dibahas pada modul hak akses),
-- AB-11 (jumlah dibayar sama dengan total setelah diskon; pembayaran setelah pemeriksaan selesai),
-- kamus data (tanggal lahir dan tanggal kunjungan tidak boleh di masa depan).


