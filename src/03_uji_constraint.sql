-- src/03_uji_constraint.sql
-- Uji negatif: SETIAP pernyataan di bawah HARUS ditolak SQLite (kecuali U14 yang harus diterima).
-- Dijalankan dari notebook 11 di dalam transaksi lalu di-ROLLBACK.

-- [U01] PRIMARY KEY: id_transaksi kembar -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (1, '2026-03-05', 1, 'Domestik', 10, 1000, 'x', 'Netral');

-- [U02] CHECK: jumlah_pengunjung = -1 -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (100, '2026-03-05', 1, 'Domestik', -1, 1000, 'x', 'Netral');

-- [U03] CHECK: jumlah_pengunjung = 0 -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (101, '2026-03-05', 1, 'Domestik', 0, 1000, 'x', 'Netral');

-- [U04] CHECK: pendapatan_rp negatif -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (102, '2026-03-05', 1, 'Domestik', 10, -500, 'x', 'Netral');

-- [U05] CHECK: asal_pengunjung tidak baku ('Asing') -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (103, '2026-03-05', 1, 'Asing', 10, 1000, 'x', 'Netral');

-- [U06] CHECK: format tanggal salah (DD/MM/YYYY) -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (104, '05/03/2026', 1, 'Domestik', 10, 1000, 'x', 'Netral');

-- [U07] CHECK: tanggal tidak ada di kalender -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (105, '2026-02-30', 1, 'Domestik', 10, 1000, 'x', 'Netral');

-- [U08] CHECK: sentimen di luar daftar -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (106, '2026-03-05', 1, 'Domestik', 10, 1000, 'x', 'Senang');

-- [U09] NOT NULL: tanggal kosong -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (107, NULL, 1, 'Domestik', 10, 1000, 'x', 'Netral');

-- [U10] FOREIGN KEY: id_destinasi tidak ada -> harus DITOLAK
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (108, '2026-03-05', 99, 'Domestik', 10, 1000, 'x', 'Netral');

-- [U11] UNIQUE: nama_destinasi kembar -> harus DITOLAK
INSERT INTO destinasi (id_destinasi, nama_destinasi, id_kategori) VALUES (50, 'Sanur', 1);

-- [U12] FOREIGN KEY: hapus kategori yang dipakai -> harus DITOLAK
DELETE FROM kategori WHERE nama_kategori = 'Pantai';

-- [U13] FOREIGN KEY: destinasi dengan kategori tak ada -> harus DITOLAK
INSERT INTO destinasi (id_destinasi, nama_destinasi, id_kategori) VALUES (51, 'Uluwatu', 99);

-- [U14] POSITIF: data benar harus DITERIMA -> harus DITERIMA
INSERT INTO kunjungan (id_transaksi, tanggal, id_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp, ulasan, sentimen) VALUES (109, '2026-03-02', 1, 'Domestik', 10, 1000, 'ok', 'Netral');
