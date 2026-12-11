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
    dp.subtotal,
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

-- 2. View
