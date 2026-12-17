# CHANGELOG - Dataset Kunjungan Wisata Bali
Format mengikuti Semantic Versioning (vMAJOR.MINOR.PATCH).

## [1.0.1] - 2026-12-17
### Diperbaiki (PATCH)
- `pendapatan_per_pengunjung` dibulatkan ke 2 desimal (satuan Rupiah).
- `jumlah_minmax`, `pendapatan_minmax`, `jumlah_zscore`, `pendapatan_zscore` dibulatkan ke 6 desimal.
- Alasan: uji mutu Q11 dan Q12 pada v1.0.0 gagal (presisi desimal berlebihan, tidak stabil antar aplikasi).
- Struktur, nama kolom, dan jumlah baris TIDAK berubah (60 baris x 26 kolom). Semua 13 uji mutu lulus.

## [1.0.0] - 2026-12-17
### Ditambahkan
- Rilis pertama: 60 baris x 26 kolom hasil `08_cleaning` dan `09_transformasi`.
- Catatan: uji mutu Q11 dan Q12 gagal pada versi ini (lihat 1.0.1).
