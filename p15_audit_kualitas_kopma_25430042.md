# Audit Kualitas Data Latihan — `kopma_042` (Pertemuan 15)

- **Nama / NIM:** Adam Maulana Firmansyah / 25430042
- **Kelas / Dosen:** B / Dedi Irawan, S.Kom., M.T.I.
- **Basis Data / Lingkungan:** `kopma_042` (`MariaDB 10.4.32`)
- **Catatan Sumber & Versi:** Berkas `kopma_impor_kotor.sql` tidak ditemukan di direktori kerja, sehingga tabel staging `anggota_impor` disusun berisi 10 baris simulasi sesuai skenario Modul 15. Karena MariaDB 10.4.32 belum mendukung `REGEXP_REPLACE()`, pembersihan string disesuaikan memakai `TRIM()` dan `REPLACE()`. Nomor anggota melanjutkan `MAX(no_anggota)` yang ada (`A-0508` -> `A-0509` s.d. `A-0514`).

---

## 1. Profil Masalah Awal (`anggota_impor`, 10 Baris)

| Masalah | Dimensi Kualitas | Jumlah Kasus | Baris Terdampak |
| :--- | :--- | :---: | :--- |
| Nama kosong / hanya spasi | Kelengkapan | 1 | Baris 2 (`'  '`) |
| NIM bukan 10 digit | Validitas | 0 | — |
| NIM sudah terdaftar di `anggota` | Keunikan | 0 | — |
| HP tidak baku / kosong (hasil kueri profil `REPLACE`) | Konsistensi & Kelengkapan | 5 | Baris 2 (`+62 813-555-0102`), 3 (`81987654321`), 5 (`NULL`), 7 (`''`), 9 (`6285712345678`); selain itu Baris 6 memakai tanda hubung (`0852-1122-3344`) |
| NIM ganda di dalam berkas impor | Keunikan | 1 kelompok (2 baris) | Baris 3 & 4 (`2543002003`) |
| Tanggal daftar tidak valid / beda format | Validitas & Konsistensi | 2 | Baris 3 (`31/09/2026`), Baris 10 (`2026-10-21`) |
| Program studi di luar kamus referensi | Validitas | 1 | Baris 8 (`Teknik Mesin`) |
| Huruf kecil pada nama & singkatan prodi | Konsistensi | 9 (nama) / 5 (prodi) | Baris 1, 3, 5–10 (`SI`, `TI`, `ILKOM`, `IK`, `PEND. MATEMATIKA`) |
| Awalan NIM (`25`) berbeda dengan tahun daftar (`26`) | Akurasi | 8 (tgl valid) | Baris 1, 2, 4–9 (angkatan 2025 mendaftar tahun 2026) |

---

## 2. Tabel Prioritas dan Tindakan Perbaikan (D.2)

| Prioritas | Masalah | Dampak bagi Kopma | Tindakan |
| :---: | :--- | :--- | :--- |
| **Tinggi** | NIM ganda & NIM sudah terdaftar | Diskon anggota ganda, melanggar keunikan `AB-05` | Saring dengan `ROW_NUMBER()` dan `NOT EXISTS`; tolak duplikat & kembalikan ke panitia |
| **Tinggi** | Tanggal mustahil (`31/09/2026`) & format salah (`2026-10-21`) | Galat `ERROR 1292` / pencatatan tanggal bergabung tidak akurat | Validasi pola & kalender sebelum `STR_TO_DATE`; ubah ke `NULL` lalu tolak |
| **Tinggi** | Nama kosong & prodi tidak dikenali | Anggota tidak dapat diidentifikasi / laporan per prodi rusak | Tolak & kembalikan ke panitia untuk dilengkapi |
| **Sedang** | Format HP beragam (`+62`, `628`, `8...`, tanda hubung) | Gagal dihubungi / tidak seragam dengan kamus data | Perbaiki otomatis ke pola `08xxxxxxxxxx` |
| **Sedang** | HP kosong (`NULL` / `''`) | Sulit mengirim info mendesak, namun tidak menghalangi transaksi | Terima dengan catatan (`no_hp_anggota = NULL`), lengkapi saat kunjungan |
| **Sedang** | Angkatan NIM (`25`) berbeda dari tahun daftar (`26`) | Berpotensi salah ketik NIM atau memang mendaftar di tahun ke-2 | Tinjau manual oleh panitia (cocokkan dengan KTM) |
| **Rendah** | Singkatan prodi & huruf kapital nama | Tampilan laporan kurang rapi | Perbaiki otomatis (`CASE` kamus prodi & kapitalisasi nama) |

---

## 3. Hasil Sebelum–Sesudah Pemindahan ke `anggota` (D.3–D.4)

- **Baris berhasil masuk:** **6 anggota baru** (`A-0509` s.d. `A-0514`, `id_anggota` 13–18).
  - Baris 1 -> `A-0509` (`2543002001`, `Nadia putri`, `Sistem Informasi`, `081234567890`)
  - Baris 4 -> `A-0510` (`2543002003`, `Budi santoso`, `Teknik Informatika`, `081987654321`) — *lolos karena baris 3 tersaring lebih dulu akibat tanggal `NULL`*
  - Baris 5 -> `A-0511` (`2543002004`, `Siti aminah`, `Pendidikan Matematika`, `NULL`)
  - Baris 6 -> `A-0512` (`2543002099`, `Rina kusuma`, `Ilmu Komputer`, `085211223344`)
  - Baris 7 -> `A-0513` (`2543002005`, `Dedi kurniawan`, `Sistem Informasi`, `NULL`)
  - Baris 9 -> `A-0514` (`2543002007`, `Fitri handayani`, `Ilmu Komputer`, `085712345678`)

| Indikator Profil (Data Baru) | Sebelum (10 Baris Impor) | Sesudah (6 Baris Masuk `anggota`) |
| :--- | :---: | :---: |
| Nama kosong | 1 | **0** |
| NIM tidak valid / bukan 10 digit | 0 | **0** |
| NIM ganda dalam data masuk | 1 kelompok | **0** |
| Tanggal tidak valid (`NULL` / mustahil) | 2 | **0** |
| Prodi di luar kamus | 1 | **0** |
| HP tidak baku / kosong | 5 (kueri profil) | **2** (`NULL` yang diizinkan: `A-0511`, `A-0513`) |

### Daftar Baris yang Ditolak (Dikembalikan ke Panitia)

| Baris | NIM | Nama | Alasan Penolakan | Tindak Lanjut Panitia |
| :---: | :--- | :--- | :--- | :--- |
| 2 | `2543002002` | *(kosong)* | Nama kosong | Lengkapi nama sesuai KTM lalu kirim ulang |
| 3 | `2543002003` | `budi santoso` | Tanggal mustahil (`31/09/2026`); juga ganda dengan baris 4 | Konfirmasi bahwa data sah sudah masuk di baris 4 (`A-0510`) |
| 8 | `2543002006` | `eko prasetyo` | Prodi `Teknik Mesin` tidak ada di kamus referensi | Verifikasi apakah masuk prodi di luar daftar anggota Kopma |
| 10 | `2543002008` | `ghani saputra` | Format tanggal `2026-10-21` tidak sesuai baku `dd/mm/yyyy` | Perbaiki format tanggal menjadi `dd/mm/yyyy` lalu impor ulang |

---

## 4. Jawaban Titik Analisis & Ringkasan Latihan E

- **Titik Analisis 1 (`STR_TO_DATE('31/09/2026', '%d/%m/%Y')`):** Fungsi mengembalikan `2026-09-31` (bukan `NULL`) karena parser format hanya mencocokkan struktur angka tanpa memeriksa jumlah hari kalender bulan tersebut; kesalahan baru tertolak oleh kolom `DATE` mode ketat (`ERROR 1292`). Pelajarannya: validasi format dan rentang hari kalender (`DAY(LAST_DAY(...))`) wajib dilakukan sebelum konversi agar tidak memicu galat saat pemuatan massal.
- **Titik Analisis 2 (Kapitalisasi nama):** Dampaknya rendah karena tidak merusak integritas kunci, perhitungan transaksi, maupun aturan bisnis utama. Risiko jika dipaksakan secara otomatis berlebihan adalah merusak penulisan nama bermarga/partikel atau singkatan gelar (misalnya `de Jong`, `al-Faruq`, `S.Kom.`, `M.T.I.`, `O'Connor`, atau `D.K.`).
- **Titik Analisis 3 (Menerima 2 anggota tanpa HP):** Keputusan **tepat**. Dimensi kelengkapan tidak menuntut atribut opsional selalu terisi 100%; aturan bisnis Kopma hanya mewajibkan identitas unik (NIM), nama, prodi, dan tanggal daftar. Menyimpan `NULL` juga sejalan dengan prinsip *data minimization* (tidak memaksa/mengarangkan nomor fiktif dan hanya mengumpulkan data pribadi saat benar-benar diperlukan).
- **Latihan E.1 (*Title Case* CTE Rekursif):** Berhasil mengubah seluruh 9 nama terisi (`Nadia Putri`, `Budi Santoso`, dst.). Batasannya: berisiko salah pada gelar/singkatan, partikel marga, tanda hubung (`Al-Faruq`), apostrof, serta spasi ganda di tengah kata dan batas kedalaman rekursi (`langkah < 10`).
- **Latihan E.2 (Akurasi NIM vs tahun daftar):** 8 baris bertanggal valid memiliki `yy_nim = 25` dan `yy_daftar = 26` -> ditandai **`TINJAU`** (bukan ditolak otomatis karena mahasiswa angkatan 2025 bisa mendaftar pada 2026). Baris 3 dan 10 ditandai **`TOLAK`** karena tanggal tidak valid.