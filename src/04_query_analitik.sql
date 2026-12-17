-- src/04_query_analitik.sql
-- Tiap query diawali penanda "-- [Qn] judul" (dipakai notebook untuk menjalankan satu per satu)

-- [Q1] Total kunjungan dan pendapatan per destinasi
SELECT nama_destinasi, kategori, jumlah_transaksi, total_pengunjung, total_pendapatan_rp,
       ROUND(1.0 * total_pendapatan_rp / total_pengunjung, 2) AS rata2_pendapatan_per_pengunjung
FROM   v_rekap_destinasi
ORDER  BY total_pengunjung DESC;

-- [Q2] Ringkasan per kategori
SELECT kategori, COUNT(*) AS jumlah_transaksi, SUM(jumlah_pengunjung) AS total_pengunjung,
       SUM(pendapatan_rp) AS total_pendapatan_rp
FROM   v_kunjungan_lengkap
GROUP  BY kategori
ORDER  BY total_pengunjung DESC;

-- [Q3] Domestik vs Mancanegara per destinasi (pivot dengan CASE)
SELECT nama_destinasi,
       SUM(CASE WHEN asal_pengunjung = 'Domestik'    THEN jumlah_pengunjung ELSE 0 END) AS pengunjung_domestik,
       SUM(CASE WHEN asal_pengunjung = 'Mancanegara' THEN jumlah_pengunjung ELSE 0 END) AS pengunjung_mancanegara,
       ROUND(100.0 * SUM(CASE WHEN asal_pengunjung = 'Mancanegara' THEN jumlah_pengunjung ELSE 0 END)
             / SUM(jumlah_pengunjung), 1) AS persen_mancanegara
FROM   v_kunjungan_lengkap
GROUP  BY nama_destinasi
ORDER  BY persen_mancanegara DESC;

-- [Q4] Tren bulanan
SELECT bulan, COUNT(*) AS hari_tercatat, SUM(jumlah_pengunjung) AS total_pengunjung,
       SUM(pendapatan_rp) AS total_pendapatan_rp,
       ROUND(AVG(jumlah_pengunjung), 1) AS rata2_pengunjung_per_transaksi
FROM   v_kunjungan_lengkap
GROUP  BY bulan
ORDER  BY bulan;

-- [Q5] Distribusi sentimen ulasan per destinasi
SELECT nama_destinasi,
       SUM(sentimen = 'Positif') AS positif,
       SUM(sentimen = 'Netral')  AS netral,
       SUM(sentimen = 'Negatif') AS negatif,
       ROUND(100.0 * SUM(sentimen = 'Positif') / COUNT(*), 1) AS persen_positif
FROM   v_kunjungan_lengkap
GROUP  BY nama_destinasi
ORDER  BY persen_positif DESC;

-- [Q6] Lima hari dengan pengunjung terbanyak
SELECT tanggal, nama_destinasi, asal_pengunjung, jumlah_pengunjung, pendapatan_rp
FROM   v_kunjungan_lengkap
ORDER  BY jumlah_pengunjung DESC, tanggal
LIMIT  5;

-- [Q7] Peringkat destinasi per bulan (fungsi jendela RANK)
SELECT bulan, nama_destinasi, total_pengunjung,
       RANK() OVER (PARTITION BY bulan ORDER BY total_pengunjung DESC) AS peringkat
FROM  (SELECT bulan, nama_destinasi, SUM(jumlah_pengunjung) AS total_pengunjung
       FROM v_kunjungan_lengkap GROUP BY bulan, nama_destinasi)
ORDER BY bulan, peringkat;

-- [Q8] Akhir pekan vs hari kerja
SELECT CASE WHEN CAST(strftime('%w', tanggal) AS INTEGER) IN (0, 6) THEN 'Akhir pekan' ELSE 'Hari kerja' END AS jenis_hari,
       COUNT(*) AS jumlah_transaksi, ROUND(AVG(jumlah_pengunjung), 1) AS rata2_pengunjung,
       ROUND(AVG(pendapatan_rp), 0) AS rata2_pendapatan_rp
FROM   v_kunjungan_lengkap
GROUP  BY jenis_hari;

-- [Q9] Total pengunjung kumulatif (running total) per destinasi
SELECT nama_destinasi, tanggal, jumlah_pengunjung,
       SUM(jumlah_pengunjung) OVER (PARTITION BY nama_destinasi ORDER BY tanggal, id_transaksi) AS kumulatif
FROM   v_kunjungan_lengkap
ORDER  BY nama_destinasi, tanggal
LIMIT  12;
