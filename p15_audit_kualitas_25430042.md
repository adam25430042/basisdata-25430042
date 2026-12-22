# Audit Kualitas Data Proyek — `klinik_042` (Pertemuan 15)

- **Nama / NIM:** Adam Maulana Firmansyah / 25430042
- **Kelas / Dosen:** B / Dedi Irawan, S.Kom., M.T.I.
- **Proyek / Basis Data:** Klinik Bunda_AMF (`klinik_042`) | MariaDB 10.4.32
- **Berkas Skrip:** `p15_kualitas_25430042.sql`
- **Objek Uji:** Tabel staging `pasien_impor` (12 baris) -> `pasien_bersih` -> tabel utama `pasien` (`id_pasien` 1–12 awal -> `RM-00013` s.d. `RM-00017`)

---

## 1. Kerangka Kualitas Data (Dimensi dan Target)

| Dimensi Kualitas | Definisi / Aturan Bisnis Klinik | Target pada Data Masuk `pasien` |
| :--- | :--- | :---: |
| **Kelengkapan** | `nama_pasien`, `jenis_kelamin_pasien`, dan `tanggal_lahir_pasien` wajib terisi bermakna (bukan spasi/kosong). `alamat_pasien` dan `no_hp_pasien` bersifat opsional (`NULL` diizinkan). | 100% atribut wajib terisi |
| **Keunikan** | Tidak boleh ada pasien ganda (kombinasi nama & tanggal lahir sama), baik di dalam berkas impor maupun terhadap data lama `pasien`. | 0 duplikat |
| **Validitas** | Jenis kelamin hanya boleh terpetakan ke `Laki-laki` atau `Perempuan`; tanggal lahir harus ada secara kalender (validasi `DAY(LAST_DAY(...))`); HP terisi harus memenuhi `^08[0-9]{8,11}$`. | 0 nilai tidak valid |
| **Konsistensi** | Format tanggal impor seragam `dd/mm/yyyy`, nama berformat *Title Case* tanpa spasi berlebih, jenis kelamin baku (`Laki-laki`/`Perempuan`), dan HP baku `08xxxxxxxxxx`. | 100% sesuai format baku |
| **Akurasi** | Tanggal lahir pasien tidak boleh berada di masa depan (`<= CURDATE()`). | 0 tanggal masa depan |

---

## 2. Profil Masalah Awal (`pasien_impor`, 12 Baris)

| Masalah | Dimensi Kualitas | Jumlah Kasus | Baris Terdampak |
| :--- | :--- | :---: | :--- |
| Nama kosong / hanya spasi (`'   '`) | Kelengkapan | 1 | Baris 3 |
| Alamat kosong (`''`) | Kelengkapan | 1 | Baris 11 |
| HP kosong atau tidak baku (`+62`, `628`, `8...`, `-`, terlalu pendek) | Kelengkapan & Konsistensi | 6 | Baris 1, 2, 5, 7, 8 (`NULL`), 11 (`0812-345`) |
| Jenis kelamin belum baku (`L`, `P`, `PRIA`, `WANITA`, `X`) | Konsistensi | 7 | Baris 1, 3, 5, 6, 8, 9, 10 |
| Jenis kelamin di luar kamus (`'X'`) | Validitas | 1 | Baris 10 |
| Format tanggal salah (`1999-05-18`) atau mustahil (`31/02/1998`) | Validitas & Konsistensi | 2 | Baris 5, Baris 12 |
| Tanggal lahir di masa depan (`15/06/2027` > `CURDATE()`) | Akurasi | 1 | Baris 9 |
| Pasien sudah terdaftar di tabel `pasien` (`RM-00001`) | Keunikan | 1 | Baris 4 (`Siti Rahmawati`, `12/03/1995`) |
| Duplikat di dalam berkas impor | Keunikan | 1 kelompok (2 baris) | Baris 6 & 7 (`raka wijaya` / `Raka Wijaya`, `19/07/1994`) |

### Masalah yang Lolos *Constraint* DDL Tabel Utama `pasien`
Struktur `pasien` hanya memiliki `NOT NULL`, `ENUM('Laki-laki','Perempuan')`, `DATE`, dan `UNIQUE(no_rekam_medis)`. Tiga masalah bisnis berikut **dapat lolos *constraint* DDL** jika tanpa audit staging:
1. **Baris 3 (Nama hanya spasi `'   '`):** lolos `NOT NULL`, tetapi melanggar kelengkapan identitas pasien.
2. **Baris 4 (`Siti Rahmawati`, `12/03/1995`):** lolos `UNIQUE(no_rekam_medis)` apabila sistem otomatis membuat nomor RM baru, tetapi membuat rekam medis ganda untuk pasien `RM-00001`.
3. **Baris 9 (`15/06/2027`):** lolos tipe `DATE NOT NULL`, tetapi melanggar aturan bisnis akurasi waktu (`tanggal_lahir_pasien <= CURDATE()`).

---

## 3. Tabel Prioritas dan Tindakan Perbaikan

| Prioritas | Masalah | Dampak bagi Klinik | Tindakan |
| :---: | :--- | :--- | :--- |
| **Tinggi** | Duplikat pasien lama (`RM-00001`) & duplikat dalam berkas | Rekam medis terpecah, riwayat alergi/kontrol ulang (`AB-09`) tidak terbaca | Saring dengan `NOT EXISTS` dan `ROW_NUMBER()`; tolak baris ganda |
| **Tinggi** | Tanggal lahir masa depan (`2027-06-15`) | Usia negatif, merusak klasifikasi poli/resep | Validasi `<= CURDATE()` sebelum `INSERT`; tolak |
| **Tinggi** | Tanggal mustahil (`31/02/1998`) & format salah (`1999-05-18`) | Galat `ERROR 1292` saat penyimpanan atau salah tafsir hari/bulan | Validasi regex & `DAY(LAST_DAY(...))` sebelum `STR_TO_DATE`; tolak |
| **Tinggi** | Nama hanya spasi & jenis kelamin `'X'` | Identitas pasien tidak sah untuk pelayanan medis | Tolak dan kembalikan ke loket pendaftaran |
| **Sedang** | Format HP beragam (`+62`, `628`, `8...`, `-`) & pendek (`0812-345`) | Tidak bisa dihubungi untuk konfirmasi jadwal | Normalisasi otomatis ke `08xxxxxxxxxx`; jika gagal pola ubah ke `NULL` & terima dengan catatan |
| **Sedang** | Alamat / HP kosong | Data kontak kurang lengkap, namun tidak menghalangi rekam medis dasar | Terima dengan catatan (`NULL`), lengkapi saat kunjungan berikutnya |
| **Rendah** | Singkatan JK (`L`, `P`, `PRIA`, `WANITA`) & huruf/spasi nama | Tampilan daftar pasien tidak seragam | Perbaiki otomatis lewat `CASE` kamus JK & `TRIM` + kapitalisasi kata |

---

## 4. Hasil Sesudah Perbaikan (Sebelum vs Sesudah)

Lima pasien baru berhasil dipindahkan ke tabel `pasien` melanjutkan `RM-00012` -> **`RM-00013` s.d. `RM-00017`**:
- `RM-00013` (baris 1): `Ahmad Fauzi`, `Laki-laki`, `1991-03-12`, `081271000001`
- `RM-00014` (baris 2): `Mega Puspita`, `Perempuan`, `1997-08-25`, `085271000002`
- `RM-00015` (baris 6): `Raka Wijaya`, `Laki-laki`, `1994-07-19`, `085671000006`
- `RM-00016` (baris 8): `Putri Maharani`, `Perempuan`, `2000-11-10`, `no_hp_pasien = NULL`
- `RM-00017` (baris 11): `Wahyu Hidayat`, `Laki-laki`, `1986-04-03`, `alamat_pasien = NULL`, `no_hp_pasien = NULL`

| Indikator Profil | Sebelum (`pasien_impor`, 12 Baris) | Sesudah (`pasien` Baru, 5 Baris) |
| :--- | :---: | :---: |
| Nama kosong / spasi | 1 | **0** |
| Jenis kelamin tidak baku / invalid | 7 (1 di luar kamus) | **0** |
| Format tanggal salah / mustahil | 2 | **0** |
| Tanggal lahir di masa depan | 1 | **0** |
| Duplikat (lama / dalam berkas) | 1 lama + 1 kelompok | **0** |
| Alamat kosong (`NULL`) | 1 | **1** (`RM-00017`, opsional) |
| HP kosong (`NULL`) | 1 (awal `NULL`) | **2** (`RM-00016`, `RM-00017` karena `0812-345` tidak valid) |
| HP terisi tetapi tidak baku | 5 | **0** |

---

## 5. Daftar Baris yang Ditolak (Dikembalikan ke Loket Pendaftaran)

| Baris | Nama Asli | JK Asli | Tgl Asli | Dimensi & Alasan Penolakan | Tindak Lanjut |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 3 | *(spasi)* | `P` | `04/02/1993` | **Kelengkapan:** nama kosong | Lengkapi nama sesuai KTP/KK |
| 4 | `Siti Rahmawati` | `Perempuan` | `12/03/1995` | **Keunikan:** sudah terdaftar sebagai `RM-00001` | Gunakan nomor RM lama (`RM-00001`), jangan buat baru |
| 5 | `dimas prayoga` | `PRIA` | `31/02/1998` | **Validitas:** tanggal mustahil di kalender | Verifikasi tanggal lahir asli pada KTP |
| 7 | `Raka Wijaya` | `Laki-laki` | `19/07/1994` | **Keunikan:** duplikat dalam berkas dengan baris 6 | Cukup gunakan baris 6 (`RM-00015`) |
| 9 | `bayu setiawan` | `L` | `15/06/2027` | **Akurasi:** tanggal lahir di masa depan | Koreksi tahun lahir lalu impor ulang |
| 10 | `linda sari` | `X` | `22/09/1989` | **Validitas:** jenis kelamin di luar kamus | Konfirmasi jenis kelamin (`Laki-laki` / `Perempuan`) |
| 12 | `citra dewi` | `Perempuan` | `1999-05-18` | **Konsistensi:** format tanggal bukan `dd/mm/yyyy` | Seragamkan menjadi `18/05/1999` lalu impor ulang |