-- src/01_skema.sql
-- Skema basis data kunjungan wisata Bali (3 tabel, ternormalisasi)
PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS v_rekap_destinasi;
DROP VIEW  IF EXISTS v_kunjungan_lengkap;
DROP TABLE IF EXISTS kunjungan;
DROP TABLE IF EXISTS destinasi;
DROP TABLE IF EXISTS kategori;

-- Tabel referensi: jenis objek wisata
CREATE TABLE kategori (
    id_kategori   INTEGER PRIMARY KEY,
    nama_kategori TEXT    NOT NULL UNIQUE CHECK (length(trim(nama_kategori)) > 0)
);

-- Tabel referensi: objek wisata (satu destinasi -> satu kategori)
CREATE TABLE destinasi (
    id_destinasi   INTEGER PRIMARY KEY,
    nama_destinasi TEXT    NOT NULL UNIQUE CHECK (length(trim(nama_destinasi)) > 0),
    id_kategori    INTEGER NOT NULL
        REFERENCES kategori (id_kategori) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Tabel fakta: satu baris per transaksi kunjungan
CREATE TABLE kunjungan (
    id_transaksi      INTEGER PRIMARY KEY,
    tanggal           TEXT    NOT NULL
        CHECK (tanggal GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]' AND date(tanggal) IS tanggal),
    id_destinasi      INTEGER NOT NULL
        REFERENCES destinasi (id_destinasi) ON UPDATE CASCADE ON DELETE RESTRICT,
    asal_pengunjung   TEXT    NOT NULL CHECK (asal_pengunjung IN ('Domestik', 'Mancanegara')),
    jumlah_pengunjung INTEGER NOT NULL CHECK (jumlah_pengunjung > 0),
    pendapatan_rp     INTEGER NOT NULL CHECK (pendapatan_rp >= 0),
    ulasan            TEXT,
    sentimen          TEXT    NOT NULL CHECK (sentimen IN ('Positif', 'Netral', 'Negatif'))
);

CREATE INDEX idx_kunjungan_tanggal   ON kunjungan (tanggal);
CREATE INDEX idx_kunjungan_destinasi ON kunjungan (id_destinasi);
