# Proyek Kunjungan Wisata Bali — dari Data Mentah sampai Dataset Final

| | |
|---|---|
| **Nama** | Ni Kadek Rahayu Windari |
| **NIM** | 2501010176 |
| **Email** | 2501010176@instiki.ac.id |
| **Program Studi** | Informatika, Institut Bisnis dan Teknologi Indonesia (INSTIKI) |
| **Mata Kuliah** | BIFP-243 Akuisisi dan Manajemen Data |
| **Dosen** | Dr. I Gede Totok Suryawan, S.Kom., M.T. (@igets.suryawan) |

> Seluruh data dalam proyek ini adalah **data contoh fiktif** untuk praktikum (tidak memuat data pribadi). Lisensi: hanya untuk keperluan pembelajaran.

---

## 1. Maksud tugas

Tugas ini mensimulasikan pekerjaan nyata seorang *data engineer / data analyst*: menerima data **mentah dan kotor** dari lapangan,
lalu mengubahnya menjadi **dataset final yang bersih, terdokumentasi, berversi, dan tersimpan di basis data** sehingga orang lain dapat memakainya tanpa bertanya.

Data awal adalah ekspor formulir input petugas loket objek wisata Bali: **69 baris x 9 kolom**, periode 1 Januari – 1 Maret 2026, 4 destinasi
(Pantai Kuta, Sanur, Tanah Lot, Ubud Palace). Data ini sengaja kotor. Masalah yang ada di dalamnya:

| Masalah | Contoh di data |
|---|---|
| Spasi berlebih & huruf besar/kecil campur | `"  ubud palace "`, `"Pantai  Kuta "`, `"SANUR"` |
| Penulisan kategori berbeda untuk arti sama | `domestik / DOMESTIK`, `Mancanegara / Asing` |
| Angka bercampur teks | `Rp 4.854.964`, `1,984,722`, `127 orang` |
| Tiga format tanggal + ada yang kosong | `2026-02-19`, `12/01/2026`, `2026/01/10`, (kosong) |
| Nilai kosong | kategori kosong pada 6 baris unik, kolom `Keterangan` kosong 100% |
| Baris uji coba / tidak valid | ID `9001` (TEST), ID `61` (jumlah `-1`, tanggal di luar periode) |
| Duplikat persis | ID 50, 53, 49, 22 muncul dua kali dengan isi sama |
| ID sama tetapi isi berbeda (konflik) | ID 1 (319 vs 344 pengunjung) dan ID 27 (260 vs 285) |

**Hasil akhir yang diharapkan:** 60 baris bersih (ID 1–60, satu transaksi per hari) → 26 kolom siap analisis → dataset berversi (v1.0.0 dan v1.0.1)
→ database SQLite 3 tabel yang menolak data salah → 9 query analitik, ERD, dan 3 grafik.

## 2. Kondisi awal & penjelasan setiap folder

Di awal, hanya `data/raw/` yang berisi data. Folder lain kosong dan terisi saat notebook dijalankan **berurutan**.

```
Proyek_Kunjungan_Wisata_Bali/
├── data/
│   ├── raw/        transaksi_wisata_raw_2026-12-11.csv             (69 baris, kotor, READ-ONLY)
│   │               transaksi_wisata_raw_2026-12-11.provenance.json (asal-usul + checksum)
│   │               event_budaya_latihan.csv                        (data latihan, 150 baris)
│   │               event_budaya_bersih.xlsx                        (pembanding latihan)
│   ├── interim/    <- diisi 08_cleaning
│   ├── processed/  <- diisi 09_transformasi
│   └── final/      <- diisi 10_dataset_final dan 11_sqlite
├── docs/           erd_contoh.png (+ dokumentasi yang dibuat notebook)
├── src/            01_skema.sql ... 04_query_analitik.sql
├── notebooks/      08_cleaning -> 09_transformasi -> 10_dataset_final -> 11_sqlite   (+ 08b_latihan_event_budaya)
├── reports/figures/
└── logs/
```

| Folder | Fungsi | Isi pada proyek ini | Aturan |
|---|---|---|---|
| `data/raw/` | **Arsip data asli** persis seperti diterima dari sumber. Dasar semua pekerjaan dan bukti bahwa kita tidak memalsukan data. | CSV mentah 69 baris, berkas provenance (asal, metode akuisisi, periode, lisensi, checksum SHA-256), data latihan event budaya | **READ-ONLY**. Tidak boleh diedit/ditimpa. Dibuktikan dengan checksum. |
| `data/interim/` | Hasil **antara**: data yang sudah dibersihkan tetapi belum diolah lebih lanjut. | `transaksi_bersih.csv` (60 baris, 8 kolom), `event_budaya_bersih_mandiri.csv` (latihan) | Diisi `08_cleaning` dan `08b`. Semua perbaikan disimpan di sini, bukan di raw. |
| `data/processed/` | Hasil **transformasi**: kolom turunan, skala, encoding, bentuk wide/long. | `transaksi_transformed.csv` (60 x 26), `rekap_wide.csv`, `transaksi_long.csv` | Diisi `09_transformasi`. |
| `data/final/` | **Produk akhir** yang siap dibagikan: dataset berversi dan database. | `dataset_kunjungan_wisata_v1.0.0.csv`, `v1.0.1.csv`, `kunjungan_wisata.db` | Diisi `10` dan `11`. Nomor versi `vX.Y.Z`. |
| `docs/` | **Dokumentasi** yang menjelaskan data dan proses. | `cleaning_log.csv`, `mapping_kategori.json`, `scaler_params.json`, `data_dictionary.csv`, `metadata.json`, `CHANGELOG.md`, `hasil_uji_constraint.csv`, `erd_contoh.png` | Dokumentasi adalah bagian dari hasil, bukan tambahan. |
| `src/` | **Kode SQL** terpisah dari notebook agar bisa dipakai ulang dan ditinjau. | `01_skema.sql` (tabel+constraint), `02_views.sql`, `03_uji_constraint.sql`, `04_query_analitik.sql` | Dijalankan oleh `11_sqlite`. |
| `notebooks/` | **Alur kerja** yang bisa diulang, berisi kode + penjelasan + hasil. | `08` → `09` → `10` → `11` (+ `08b` latihan) | Harus dijalankan **berurutan**. |
| `reports/figures/` | **Grafik** untuk laporan. | `fig1_pengunjung_per_destinasi.png`, `fig2_pendapatan_mingguan.png`, `fig3_sentimen.png` | Dibuat oleh `11`. |
| `logs/` | **Catatan eksekusi** (waktu & peristiwa penting tiap notebook) untuk audit. | `08_cleaning_<tanggal>.log`, dst. | Otomatis. |

## 3. Urutan menjalankan

| No | Notebook | Masukan | Keluaran utama |
|---|---|---|---|
| 1 | `08_cleaning.ipynb` | `data/raw/transaksi_wisata_raw_2026-12-11.csv` | `data/interim/transaksi_bersih.csv` (60 baris), `docs/cleaning_log.csv` |
| 2 | `09_transformasi.ipynb` | `data/interim/transaksi_bersih.csv` | `data/processed/transaksi_transformed.csv` (26 kolom), wide/long, `docs/mapping_kategori.json`, `docs/scaler_params.json` |
| 3 | `10_dataset_final.ipynb` | `data/processed/transaksi_transformed.csv` | `data/final/dataset_kunjungan_wisata_v1.0.0.csv` & `v1.0.1.csv`, `docs/data_dictionary.csv`, `docs/metadata.json`, `docs/CHANGELOG.md` |
| 4 | `11_sqlite.ipynb` | `data/final/dataset_kunjungan_wisata_v1.0.1.csv` | `data/final/kunjungan_wisata.db`, `docs/hasil_uji_constraint.csv`, ERD, grafik |
| (latihan) | `08b_latihan_event_budaya.ipynb` | `event_budaya_latihan.csv`, `event_budaya_bersih.xlsx` | `data/interim/event_budaya_bersih_mandiri.csv` |

**Rekonsiliasi jumlah baris (69 → 60):** buang 2 baris uji/tidak valid (ID 9001, 61) → 67; buang 1 baris tanpa tanggal (ID 62) → 66;
hapus 4 duplikat persis (ID 50, 53, 49, 22) → 62; hapus 2 entri ID ganda berisi beda (ID 1, 27) → **60**.

## 4. Penjelasan tiap tahap

**08 Cleaning** — memperbaiki *kesalahan*. Verifikasi checksum → baca semua kolom sebagai teks → rapikan spasi → standarkan nama & asal → ubah angka → urai tanggal
(format `DD/MM/YYYY` dibuktikan lewat pola ID = hari ke-n sejak 1 Januari) → buang baris tidak valid → hapus duplikat → isi kategori dari destinasi → validasi akhir (assert) → simpan.
Setiap perubahan dicatat per baris di `cleaning_log.csv` (langkah, ID, kolom, nilai sebelum/sesudah, tindakan, alasan).

**09 Transformasi** — menambah *nilai*. 8 kolom bersih menjadi 26 kolom: fitur waktu (`bulan`, `minggu_ke`, `nama_hari`, `is_akhir_pekan`), `asal_mancanegara`,
`pendapatan_per_pengunjung`, penanda outlier IQR, skala min-max & z-score, `kelas_pengunjung`, kode label, one-hot kategori, dan `sentimen` ulasan. Dibuat juga bentuk wide dan long beserta uji bolak-balik.

**10 Dataset Final** — membungkus data menjadi produk rilis. Uji mutu 13 aturan; v1.0.0 sengaja dirilis dulu, uji menemukan presisi desimal berlebihan,
lalu diperbaiki di v1.0.1 (PATCH). Dibuat kamus data (26 kolom), metadata (asal, lisensi, checksum, keterbatasan), dan changelog.

**11 SQLite** — memindahkan CSV ke basis data relasional 3 tabel (`kategori` → `destinasi` → `kunjungan`) dengan PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, CHECK.
14 uji constraint (13 uji negatif harus ditolak, 1 uji positif harus diterima), 9 query analitik, ERD, 3 grafik.

## 5. Ketentuan / aturan tugas

- `data/raw/` **tidak boleh diedit atau ditimpa**. Checksum di berkas provenance membuktikannya.
- Semua perbaikan dilakukan di notebook dan disimpan ke `data/interim/`.
- Jangan menulis API key atau password di notebook.
- Nama berkas: huruf kecil, garis bawah; tanggal `YYYY-MM-DD` untuk data mentah; nomor versi `vX.Y.Z` untuk dataset final.
- Notebook dijalankan **berurutan** (08 → 09 → 10 → 11).
- Setiap keputusan pembersihan harus punya alasan dan tercatat (audit trail).

## 6. Cara menjalankan di Google Colab + Google Drive

1. Ekstrak ZIP, unggah folder `Proyek_Kunjungan_Wisata_Bali` ke Google Drive, misalnya `My Drive/DAM/`.
2. Klik kanan notebook → **Open with → Google Colaboratory**.
3. Pada sel **Langkah 0**, sesuaikan `FOLDER_PROYEK` (contoh: `/content/drive/MyDrive/DAM/Proyek_Kunjungan_Wisata_Bali`), jalankan, izinkan akses Drive.
4. Jalankan sel berikutnya berurutan. Hasil langsung tersimpan di Drive.

**Cara cepat tanpa Drive:** buka `PROYEK_LENGKAP_Colab.ipynb` di Colab dan pilih *Runtime → Run all*. Data sudah tertanam di dalam notebook. Hasil ada di `/content/Proyek_Kunjungan_Wisata_Bali`
dan otomatis diunduh sebagai ZIP di sel terakhir.

Di Jupyter/Anaconda/VS Code: buka notebook dari folder `notebooks/`. Sel Langkah 0 tidak berpengaruh di luar Colab.

## 7. Checklist pengumpulan

- [ ] Semua notebook dijalankan berurutan tanpa error (output tampil)
- [ ] `data/raw/` tidak berubah (checksum cocok)
- [ ] `transaksi_bersih.csv` = 60 baris, `transaksi_transformed.csv` = 26 kolom
- [ ] `cleaning_log.csv`, `data_dictionary.csv`, `metadata.json`, `CHANGELOG.md` ada
- [ ] `kunjungan_wisata.db` ada dan 14/14 uji constraint LULUS
- [ ] Identitas (nama, NIM, email) terisi di setiap notebook dan di `metadata.json`
- [ ] Pertanyaan refleksi di akhir tiap notebook sudah dijawab

## 8. Struktur repositori Git

- Setiap folder memiliki `README.md` sendiri (Git tidak menyimpan folder kosong, sehingga README ini juga membuat folder tetap tercatat).
- `data/raw/` **harus ikut di-commit** dan tidak boleh diubah (checksum di berkas provenance).
- Jangan menyimpan API key/password. `.gitignore` sudah menolak `.env`.
- Perintah dasar (dijalankan di terminal komputer, bukan di Colab):

```bash
cd Proyek_Kunjungan_Wisata_Bali
git init
git add .
git commit -m "Proyek kunjungan wisata Bali: struktur awal + notebook 08-11"
git branch -M main
git remote add origin https://github.com/<username>/<nama-repo>.git
git push -u origin main
```

