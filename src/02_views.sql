-- src/02_views.sql
-- View = "tabel virtual" hasil JOIN, supaya query analitik tidak perlu mengulang JOIN
CREATE VIEW v_kunjungan_lengkap AS
SELECT  k.id_transaksi,
        k.tanggal,
        CAST(strftime('%m', k.tanggal) AS INTEGER)               AS bulan,
        d.nama_destinasi,
        c.nama_kategori                                           AS kategori,
        k.asal_pengunjung,
        k.jumlah_pengunjung,
        k.pendapatan_rp,
        ROUND(1.0 * k.pendapatan_rp / k.jumlah_pengunjung, 2)     AS pendapatan_per_pengunjung,
        k.ulasan,
        k.sentimen
FROM    kunjungan k
JOIN    destinasi d ON d.id_destinasi = k.id_destinasi
JOIN    kategori  c ON c.id_kategori  = d.id_kategori;

CREATE VIEW v_rekap_destinasi AS
SELECT  nama_destinasi, kategori,
        COUNT(*)                  AS jumlah_transaksi,
        SUM(jumlah_pengunjung)    AS total_pengunjung,
        SUM(pendapatan_rp)        AS total_pendapatan_rp
FROM    v_kunjungan_lengkap
GROUP BY nama_destinasi, kategori;
