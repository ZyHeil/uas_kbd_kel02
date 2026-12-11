USE uas_toko_online_kel02;

/* VIEW */
-- 1. View laporan transaksi
CREATE v_laporan_transaksi AS
SELECT
    p.id_pesanan,
    p.no_pesanan,
    p.tanggal_pesanan,
    pl.nama_pelanggan,
    pr.nama_produk,
    dp.jumlah,
    dp.harga_saat_beli,
    (dp.jumlah * dp.harga_saat_beli) AS subtotal,
    k.nama_kurir,
    k.jenis_layanan,
    sp.status_paket,
    pb.metode_pembayaran,
    pb.status_pembayaran,
    p.total_belanja
FROM pesanan AS p
INNER JOIN pelanggan AS pl
    ON p.id_pelanggan = pl.id_pelanggan
INNER JOIN detail_pesanan AS dp
    ON p.id_pesanan = dp.id_pesanan
INNER JOIN produk AS pr
    ON dp.id_produk = pr.id_produk
INNER JOIN kurir AS k
    ON p.id_kurir = k.id_kurir
INNER JOIN status_pesanan AS sp
    ON p.id_status = sp.id_status
LEFT JOIN pembayaran AS pb
    ON p.id_pesanan = pb.id_pesanan;

-- 2. View katalog produk
CREATE v_katalog_produk AS
SELECT
    pr.id_produk,
    pr.nama_produk,
    k.nama_kategori,
    pj.nama_toko,
    pj.asal_kota,
    pr.harga,
    pr.stok
FROM produk AS pr
INNER JOIN kategori AS k
    ON pr.id_kategori = k.id_kategori
INNER JOIN penjual AS pj
    ON pr.id_penjual = pj.id_penjual
WHERE status_produk = 'aktif'
    AND status_toko = 'aktif';

/* SELECT DENGAN FILTER */
-- 1. Select view laporan transaksi
SELECT
    no_pesanan,
    tanggal_pesanan,
    nama_pelanggan,
    nama_produk,
    jumlah,
    subtotal,
    metode_pembayaran,
    status_pembayaran
FROM v_laporan_transaksi
WHERE status_pembayaran = 'berhasil'
ORDER BY tanggal_pesanan DESC;

-- 2. Select view katalog produk
SELECT
    id_produk,
    nama_produk,
    nama_kategori,
    nama_toko,
    asal_kota,
    harga,
    stok
FROM v_katalog_produk
WHERE stok > 5
ORDER BY harga ASC;

/* TRIGGER */
-- Tabel log stok produk (untuk trigger)
CREATE TABLE log_stok_produk (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    id_produk INT NOT NULL,
    id_pesanan INT NOT NULL,
    stok_lama INT NOT NULL,
    stok_baru INT NOT NULL,
    keterangan VARCHAR(150) NOT NULL,
    waktu_perubahan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 1. Trigger validasi status_produk dan stok sebelum item masuk detail_pesanan

-- 2. Trigger mengurangi stok, mengubah status_produk, 