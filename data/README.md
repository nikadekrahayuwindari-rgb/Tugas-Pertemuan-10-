# data/

Semua data proyek, dibagi per tahap pemrosesan.

| Subfolder | Isi | Diisi oleh |
|---|---|---|
| `raw/` | data mentah asli (READ-ONLY) | sumber data |
| `interim/` | data bersih | `08_cleaning` |
| `processed/` | data hasil transformasi | `09_transformasi` |
| `final/` | dataset berversi + database | `10`, `11` |

Alur satu arah: raw → interim → processed → final. Data tidak pernah mundur atau menimpa tahap sebelumnya.

---
Pembuat: Ni Kadek Rahayu Windari · NIM 2501010176 · 2501010176@instiki.ac.id

BIFP-243 Akuisisi dan Manajemen Data · Informatika INSTIKI · Data contoh FIKTIF untuk pembelajaran.
