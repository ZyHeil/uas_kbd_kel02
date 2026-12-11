USE uas_toko_online_kel02;

-- Soal 4a
-- Pertanyaan bisnis: Bagaimana rincian lengkap pesanan yang masih
-- berjalan atau selesai (tidak dibatalkan): siapa pelanggannya, kota
-- tujuan, kurir, layanan, status, dan nilainya, dari yang terbaru?
SELECT
    p.id_pesanan,
    p.no_pesanan,
    p.tanggal_pesanan,
    pl.nama_pelanggan,
    ap.kota AS kota_tujuan,
    k.nama_kurir,
    k.jenis_layanan,
    sp.status_paket,
    p.total_belanja
FROM pesanan AS p
INNER JOIN pelanggan AS pl
    ON p.id_pelanggan = pl.id_pelanggan
INNER JOIN alamat_pelanggan AS ap
    ON p.id_alamat = ap.id_alamat_pelanggan
INNER JOIN kurir AS k
    ON p.id_kurir = k.id_kurir
INNER JOIN status_pesanan AS sp
    ON p.id_status = sp.id_status
WHERE sp.status_paket <> 'Dibatalkan'
ORDER BY p.tanggal_pesanan DESC;

-- Soal 4b
-- Pertanyaan bisnis: Produk mana yang belum pernah dipesan sama sekali?
-- Makna bisnis: produk tersebut perlu dievaluasi (harga, deskripsi,
-- promosi) atau memang sengaja tidak dijual (habis/diarsipkan).
SELECT
    pr.id_produk,
    pr.nama_produk,
    kt.nama_kategori,
    pj.nama_toko,
    pr.harga,
    pr.stok,
    pr.status_produk
FROM produk AS pr
LEFT JOIN detail_pesanan AS dp
    ON pr.id_produk = dp.id_produk
INNER JOIN kategori AS kt
    ON pr.id_kategori = kt.id_kategori
INNER JOIN penjual AS pj
    ON pr.id_penjual = pj.id_penjual
WHERE dp.id_detail_pesanan IS NULL
ORDER BY pr.id_produk ASC;

-- Soal 4c
-- Pertanyaan bisnis: Bagaimana kinerja tiap penjual (jumlah transaksi,
-- unit terjual, omzet) dari pesanan yang tidak dibatalkan, khusus
-- penjual dengan omzet minimal Rp300.000?
SELECT
    pj.id_penjual,
    pj.nama_toko,
    pj.asal_kota,
    COUNT(DISTINCT dp.id_pesanan) AS total_transaksi,
    SUM(dp.jumlah) AS total_unit_terjual,
    SUM(dp.subtotal) AS total_omzet
FROM penjual AS pj
INNER JOIN produk AS pr
    ON pj.id_penjual = pr.id_penjual
INNER JOIN detail_pesanan AS dp
    ON pr.id_produk = dp.id_produk
INNER JOIN pesanan AS p
    ON dp.id_pesanan = p.id_pesanan
WHERE p.id_status <> 6
GROUP BY pj.id_penjual, pj.nama_toko, pj.asal_kota
HAVING SUM(dp.subtotal) >= 300000
ORDER BY total_omzet DESC;

-- Soal 4d (SELF JOIN pada kategori)
-- Pertanyaan bisnis: Subkategori apa saja yang ada dan di bawah kategori
-- induk mana? Dipakai untuk menampilkan struktur menu katalog.
SELECT
    sub.id_kategori AS id_subkategori,
    sub.nama_kategori AS nama_subkategori,
    induk.id_kategori AS id_kategori_induk,
    induk.nama_kategori AS nama_kategori_induk,
    sub.deskripsi AS deskripsi_subkategori
FROM kategori AS sub
INNER JOIN kategori AS induk
    ON sub.induk_id_kategori = induk.id_kategori
ORDER BY induk.id_kategori ASC, sub.id_kategori ASC;

-- Soal 4e (a) - Subquery skalar pada WHERE
-- Pertanyaan bisnis: Pesanan mana yang nilainya di atas rata-rata nilai
-- pesanan yang tidak dibatalkan?
SELECT
    p.id_pesanan,
    p.no_pesanan,
    pl.nama_pelanggan,
    p.total_belanja
FROM pesanan AS p
INNER JOIN pelanggan AS pl
    ON p.id_pelanggan = pl.id_pelanggan
WHERE p.total_belanja > (
    SELECT AVG(total_belanja)
    FROM pesanan
    WHERE id_status <> 6
)
ORDER BY p.total_belanja DESC;

-- Soal 4e (b) - Subquery IN
-- Pertanyaan bisnis: Pelanggan mana yang pernah memakai voucher?
SELECT
    id_pelanggan,
    nama_pelanggan,
    username,
    email
FROM pelanggan
WHERE id_pelanggan IN (
    SELECT DISTINCT id_pelanggan
    FROM penggunaan_voucher
)
ORDER BY id_pelanggan ASC;

-- Soal 4e (c) - Derived table (subquery pada FROM)
-- Pertanyaan bisnis: Pelanggan mana saja yang termasuk kelompok
-- pelanggan bernilai tinggi (total belanja pesanan tidak batal
-- minimal Rp5.000.000), beserta jumlah transaksi dan total belanjanya?
SELECT
    pl.id_pelanggan,
    pl.nama_pelanggan,
    rekap.jumlah_transaksi,
    rekap.total_belanja_pelanggan
FROM pelanggan AS pl
INNER JOIN (
    SELECT
        id_pelanggan,
        COUNT(*) AS jumlah_transaksi,
        SUM(total_belanja) AS total_belanja_pelanggan
    FROM pesanan
    WHERE id_status <> 6
    GROUP BY id_pelanggan
) AS rekap
    ON pl.id_pelanggan = rekap.id_pelanggan
WHERE rekap.total_belanja_pelanggan >= 5000000
ORDER BY rekap.total_belanja_pelanggan DESC;

-- Soal 4f - Analisis (pendukung)
-- (1) Versi JOIN yang setara dengan subquery IN pada 4e (b).
--     Hasil sama; DISTINCT diperlukan agar pelanggan yang memakai voucher
--     lebih dari sekali tidak muncul ganda. Subquery lebih tepat bila
--     hanya perlu menyaring (tanpa menampilkan kolom tabel kedua) dan
--     lebih mudah dibaca; JOIN lebih tepat bila kolom tabel kedua juga
--     ditampilkan.
SELECT DISTINCT
    pl.id_pelanggan,
    pl.nama_pelanggan,
    pl.username,
    pl.email
FROM pelanggan AS pl
INNER JOIN penggunaan_voucher AS pv
    ON pl.id_pelanggan = pv.id_pelanggan
ORDER BY pl.id_pelanggan ASC;

-- (2) Perubahan hasil bila jenis JOIN diganti:
--     4b dengan INNER JOIN -> produk yang belum pernah dipesan tidak
--     pernah muncul (0 baris), sehingga tujuan query gagal.
SELECT COUNT(*) AS baris_4b_jika_inner_join
FROM produk AS pr
INNER JOIN detail_pesanan AS dp
    ON pr.id_produk = dp.id_produk
WHERE dp.id_detail_pesanan IS NULL;

--     4d dengan LEFT JOIN -> 4 kategori induk (induk_id_kategori NULL)
--     ikut tampil dengan kolom induk kosong (10 baris, bukan 6).
SELECT
    sub.id_kategori AS id_kategori,
    sub.nama_kategori AS nama_kategori,
    induk.nama_kategori AS nama_kategori_induk
FROM kategori AS sub
LEFT JOIN kategori AS induk
    ON sub.induk_id_kategori = induk.id_kategori
ORDER BY sub.id_kategori ASC;