USE uas_toko_online_kel02;

ALTER TABLE pelanggan
    ADD COLUMN poin_loyalitas INT NOT NULL DEFAULT 0,
    ADD COLUMN status_member ENUM('reguler', 'silver', 'gold') NOT NULL DEFAULT 'reguler',
    ADD CONSTRAINT chk_poin_loyalitas CHECK (poin_loyalitas >= 0);

ALTER TABLE kurir
    ADD COLUMN kode_kurir VARCHAR(10) NULL UNIQUE;

ALTER TABLE pesanan
    ADD COLUMN estimasi_sampai DATE NULL,
    ADD CONSTRAINT chk_estimasi_sampai
        CHECK (estimasi_sampai IS NULL OR estimasi_sampai >= '2026-01-01');

-- Soal 2b 
ALTER TABLE kurir
    MODIFY COLUMN estimasi_hari VARCHAR(30) NOT NULL;

-- Soal 2c 
ALTER TABLE voucher
    ADD CONSTRAINT chk_persen_maks
        CHECK (jenis_potongan = 'nominal' OR nilai_potongan <= 100);

INSERT INTO kategori (id_kategori, induk_id_kategori, nama_kategori, deskripsi) VALUES
(1, NULL, 'Elektronik', 'Perangkat elektronik dan gadget'),
(2, NULL, 'Fashion', 'Pakaian dan aksesoris pria maupun wanita'),
(3, NULL, 'Makanan & Minuman', 'Aneka camilan dan minuman kemasan'),
(4, NULL, 'Peralatan Rumah Tangga', 'Perlengkapan dapur dan kebutuhan rumah'),
(5, 1, 'Smartphone', 'Ponsel pintar dan aksesorisnya'),
(6, 1, 'Laptop', 'Laptop kerja, kuliah, dan gaming'),
(7, 2, 'Pakaian Pria', 'Kemeja, kaos, dan jaket pria'),
(8, 2, 'Pakaian Wanita', 'Blouse, gamis, dan outer wanita'),
(9, 3, 'Makanan Ringan', 'Keripik, biskuit, dan camilan kering'),
(10, 3, 'Minuman Kemasan', 'Kopi botol, teh, dan minuman siap saji');

INSERT INTO penjual (id_penjual, nama_toko, email_penjual, no_hp_penjual, asal_kota, status_toko, tanggal_gabung) VALUES
(1, 'TechZone Official', 'cs@techzone.id', '081210001001', 'Jakarta Pusat', 'aktif', '2025-03-10 09:00:00'),
(2, 'Nusantara Apparel', 'halo@nusantaraapparel.co.id', '081320002002', 'Bandung', 'aktif', '2025-05-18 11:30:00'),
(3, 'Dapur Camilan Bu Sari', 'busari.snack@gmail.com', '081530003003', 'Yogyakarta', 'aktif', '2025-07-02 08:15:00'),
(4, 'GadgetMurah SBY', 'sales@gadgetmurahsby.com', '081740004004', 'Surabaya', 'libur', '2025-08-21 14:45:00'),
(5, 'HomeLiving Store', 'support@homeliving.id', '081950005005', 'Depok', 'aktif', '2026-01-12 10:20:00');

INSERT INTO pelanggan (id_pelanggan, nama_pelanggan, username, no_hp, email, tanggal_daftar) VALUES
(1, 'Andi Pratama', 'andipratama', '081288881111', 'andi.pratama@gmail.com', '2026-02-01 10:00:00'),
(2, 'Siti Rahmawati', 'sitirahma', '081388882222', 'siti.rahma@yahoo.com', '2026-03-14 13:25:00'),
(3, 'Budi Santoso', 'budisantoso', '085688883333', 'budi.santoso@gmail.com', '2026-05-09 16:40:00'),
(4, 'Dewi Lestari', 'dewilestari', '087788884444', 'dewi.lestari@outlook.com', '2026-06-22 09:10:00'),
(5, 'Rizky Maulana', 'rizkymaulana', '082188885555', 'rizky.maulana@gmail.com', '2026-08-05 19:05:00'),
(6, 'Putri Anggraini', 'putrianggraini', '089688886666', 'putri.anggraini@gmail.com', '2026-10-11 11:50:00');

INSERT INTO kurir (id_kurir, nama_kurir, jenis_layanan, no_hp, tarif_dasar, estimasi_hari) VALUES
(1, 'JNE', 'Reguler', '02129278888', 15000.00, '2-3 hari'),
(2, 'J&T Express', 'EZ', '02180661888', 14000.00, '2-3 hari'),
(3, 'SiCepat', 'BEST', '02150200050', 22000.00, '1 hari'),
(4, 'AnterAja', 'Reguler', '02150603333', 12000.00, '2-4 hari'),
(5, 'GoSend', 'Instant', '02150849000', 30000.00, '1 hari');

INSERT INTO voucher (id_voucher, kode_voucher, nama_promo, jenis_potongan, nilai_potongan, min_belanja, kuota, tanggal_mulai, tanggal_berakhir) VALUES
(1, 'DISKON10', 'Diskon 10% Akhir Tahun', 'persen', 10.00, 100000.00, 50, '2026-12-01 00:00:00', '2026-12-31 23:59:59'),
(2, 'HEMAT25K', 'Potongan Langsung 25 Ribu', 'nominal', 25000.00, 150000.00, 100, '2026-11-15 00:00:00', '2026-12-31 23:59:59'),
(3, 'GAJIAN50K', 'Promo Gajian 50 Ribu', 'nominal', 50000.00, 500000.00, 30, '2026-11-25 00:00:00', '2026-12-15 23:59:59'),
(4, 'ELEKTRONIK5', 'Diskon 5% Gadget', 'persen', 5.00, 2000000.00, 20, '2026-12-01 00:00:00', '2026-12-25 23:59:59'),
(5, 'PROMOHABIS', 'Promo Kuota Nol', 'nominal', 10000.00, 50000.00, 0, '2026-11-01 00:00:00', '2026-11-30 23:59:59');

INSERT INTO status_pesanan (id_status, status_paket, estimasi_sampai) VALUES
(1, 'Menunggu Pembayaran', NULL),
(2, 'Diproses Penjual', '2026-12-14'),
(3, 'Dikemas', '2026-12-13'),
(4, 'Dalam Pengiriman', '2026-12-12'),
(5, 'Selesai', '2026-12-05'),
(6, 'Dibatalkan', NULL);

INSERT INTO produk (id_produk, id_penjual, id_kategori, nama_produk, harga, stok, status_produk) VALUES
(1, 1, 5, 'Samsung Galaxy A55 5G 8/256GB', 5999000.00, 25, 'aktif'),
(2, 1, 6, 'ASUS VivoBook 14 Core i5', 7499000.00, 12, 'aktif'),
(3, 2, 7, 'Kemeja Flanel Lengan Panjang', 145000.00, 50, 'aktif'),
(4, 2, 8, 'Blouse Katun Linen Casual', 165000.00, 40, 'aktif'),
(5, 3, 9, 'Keripik Tempe Renyah 250g', 25000.00, 100, 'aktif'),
(6, 3, 10, 'Kopi Susu Gula Aren 1 Liter', 65000.00, 0, 'habis'),
(7, 4, 5, 'Xiaomi Redmi Note 13 8/128GB', 2799000.00, 30, 'aktif'),
(8, 5, 4, 'Rice Cooker Mini 1.2L', 320000.00, 18, 'aktif'),
(9, 4, 1, 'TWS Earbuds Bluetooth 5.3', 249000.00, 60, 'aktif'),
(10, 2, 7, 'Jaket Denim Vintage (Edisi Lama)', 350000.00, 5, 'diarsipkan');

INSERT INTO alamat_pelanggan (id_alamat_pelanggan, id_pelanggan, nomor_rumah, nama_jalan, no_rt, no_rw, kode_pos, kelurahan, kecamatan, kota, provinsi, patokan) VALUES
(1, 1, '12A', 'Jl. Rawamangun Muka', '004', '008', '13220', 'Rawamangun', 'Pulo Gadung', 'Jakarta Timur', 'DKI Jakarta', 'Dekat gerbang kampus'),
(2, 1, '45', 'Jl. Pemuda Raya', '002', '005', '13220', 'Rawamangun', 'Pulo Gadung', 'Jakarta Timur', 'DKI Jakarta', 'Sebelah apotek'),
(3, 2, '08', 'Jl. Margonda Raya', '001', '003', '16424', 'Pondok Cina', 'Beji', 'Depok', 'Jawa Barat', 'Rumah pagar hitam'),
(4, 3, '27', 'Jl. Dago Atas', '005', '002', '40135', 'Dago', 'Coblong', 'Bandung', 'Jawa Barat', 'Depan minimarket'),
(5, 4, '19', 'Jl. Kaliurang KM 6', '003', '007', '55281', 'Caturtunggal', 'Depok', 'Sleman', 'DI Yogyakarta', 'Masuk gang melati 50m'),
(6, 5, '33B', 'Jl. Ahmad Yani', '006', '001', '60231', 'Wonokromo', 'Wonokromo', 'Surabaya', 'Jawa Timur', 'Belakang masjid'),
(7, 6, '10', 'Jl. Sudirman', '002', '004', '15118', 'Babakan', 'Tangerang', 'Tangerang', 'Banten', NULL);

INSERT INTO pesanan (id_pesanan, no_pesanan, id_pelanggan, id_alamat, id_kurir, id_status, tanggal_pesanan, ongkos_kirim, total_belanja, catatan_pembeli) VALUES
(1, 'ORD-20261201-001', 1, 1, 1, 5, '2026-12-01 10:15:00', 15000.00, 6248000.00, 'Packing kayu atau bubble wrap tebal ya'),
(2, 'ORD-20261202-002', 2, 3, 2, 5, '2026-12-02 14:20:00', 14000.00, 390000.00, 'Kemeja ukuran L dan XL'),
(3, 'ORD-20261204-003', 3, 4, 3, 4, '2026-12-04 09:45:00', 22000.00, 7499000.00, 'Kirim hari ini kalau bisa'),
(4, 'ORD-20261205-004', 4, 5, 4, 3, '2026-12-05 16:30:00', 12000.00, 650000.00, NULL),
(5, 'ORD-20261207-005', 5, 6, 5, 2, '2026-12-07 11:05:00', 30000.00, 2799000.00, 'Titip ke satpam kalau saya tidak di rumah'),
(6, 'ORD-20261209-006', 6, 7, 1, 1, '2026-12-09 20:10:00', 15000.00, 125000.00, 'Pastikan stok baru dan renyah'),
(7, 'ORD-20261210-007', 1, 2, 2, 6, '2026-12-10 08:00:00', 14000.00, 320000.00, 'Salah pilih warna'),
(8, 'ORD-20261211-008', 2, 3, 4, 4, '2026-12-11 13:15:00', 12000.00, 498000.00, 'Bayar di tempat');

INSERT INTO detail_pesanan (id_detail_pesanan, id_pesanan, id_produk, jumlah, harga_saat_beli, subtotal) VALUES
(1, 1, 1, 1, 5999000.00, 5999000.00),
(2, 1, 9, 1, 249000.00, 249000.00),
(3, 2, 3, 2, 145000.00, 290000.00),
(4, 2, 5, 4, 25000.00, 100000.00),
(5, 3, 2, 1, 7499000.00, 7499000.00),
(6, 4, 4, 2, 165000.00, 330000.00),
(7, 4, 8, 1, 320000.00, 320000.00),
(8, 5, 7, 1, 2799000.00, 2799000.00),
(9, 6, 5, 5, 25000.00, 125000.00),
(10, 7, 8, 1, 320000.00, 320000.00),
(11, 8, 9, 2, 249000.00, 498000.00);

INSERT INTO penggunaan_voucher (id_penggunaan, id_voucher, id_pesanan, id_pelanggan, nominal_potongan, waktu_pakai) VALUES
(1, 4, 1, 1, 312400.00, '2026-12-01 10:15:00'),
(2, 2, 2, 2, 25000.00, '2026-12-02 14:20:00'),
(3, 3, 3, 3, 50000.00, '2026-12-04 09:45:00'),
(4, 1, 4, 4, 65000.00, '2026-12-05 16:30:00');

INSERT INTO pembayaran (id_pembayaran, id_pesanan, metode_pembayaran, kode_referensi, total_bayar, status_pembayaran, waktu_bayar) VALUES
(1, 1, 'transfer_va', 'VA-BCA-20261201001', 5950600.00, 'berhasil', '2026-12-01 10:18:22'),
(2, 2, 'qris', 'QRIS-20261202002', 379000.00, 'berhasil', '2026-12-02 14:21:10'),
(3, 3, 'kartu_kredit', 'CC-20261204003', 7471000.00, 'berhasil', '2026-12-04 09:46:05'),
(4, 4, 'e-wallet', 'OVO-20261205004', 597000.00, 'berhasil', '2026-12-05 16:32:40'),
(5, 5, 'transfer_va', 'VA-BRI-20261207005', 2829000.00, 'berhasil', '2026-12-07 11:12:00'),
(6, 6, 'qris', NULL, 140000.00, 'menunggu', NULL),
(7, 7, 'transfer_va', 'VA-MANDIRI-20261210007', 334000.00, 'kadaluarsa', NULL),
(8, 8, 'cod', 'COD-20261211008', 510000.00, 'menunggu', NULL);

INSERT INTO ulasan (id_ulasan, id_produk, id_pelanggan, rating, komentar, tanggal_ulasan) VALUES
(1, 1, 1, 5, 'Barang original, segel aman, pengiriman cepat sekali.', '2026-12-05 14:00:00'),
(2, 9, 1, 4, 'Suara jernih untuk harganya, baterai lumayan awet.', '2026-12-05 14:05:00'),
(3, 3, 2, 5, 'Bahan flanelnya adem dan jahitan rapi.', '2026-12-06 09:30:00'),
(4, 5, 2, 5, 'Keripiknya renyah, tidak berminyak, langsung habis!', '2026-12-06 09:32:00');

UPDATE pesanan
SET nomor_resi = 'JNE-20261201-001'
WHERE id_pesanan = 1;

UPDATE penjual
SET status_toko = 'aktif', rating_toko = 4.8
WHERE id_penjual = 4;

DELETE FROM voucher
WHERE id_voucher = 5 AND kuota = 0;

UPDATE pelanggan SET poin_loyalitas = 2500, status_member = 'gold'   WHERE id_pelanggan = 1;
UPDATE pelanggan SET poin_loyalitas = 900,  status_member = 'silver' WHERE id_pelanggan = 2;
UPDATE pelanggan SET poin_loyalitas = 1500, status_member = 'silver' WHERE id_pelanggan = 3;

UPDATE kurir SET kode_kurir = 'JNE'      WHERE id_kurir = 1;
UPDATE kurir SET kode_kurir = 'JNT'      WHERE id_kurir = 2;
UPDATE kurir SET kode_kurir = 'SICEPAT'  WHERE id_kurir = 3;
UPDATE kurir SET kode_kurir = 'ANTERAJA' WHERE id_kurir = 4;
UPDATE kurir SET kode_kurir = 'GOSEND'   WHERE id_kurir = 5;

UPDATE produk SET berat_gram = 200  WHERE id_produk = 1;
UPDATE produk SET berat_gram = 1400 WHERE id_produk = 2;
UPDATE produk SET berat_gram = 400  WHERE id_produk = 3;
UPDATE produk SET berat_gram = 300  WHERE id_produk = 4;
UPDATE produk SET berat_gram = 250  WHERE id_produk = 5;
UPDATE produk SET berat_gram = 1000 WHERE id_produk = 6;
UPDATE produk SET berat_gram = 190  WHERE id_produk = 7;
UPDATE produk SET berat_gram = 2500 WHERE id_produk = 8;
UPDATE produk SET berat_gram = 50   WHERE id_produk = 9;
UPDATE produk SET berat_gram = 900  WHERE id_produk = 10;


SELECT id_produk, nama_produk, berat_gram FROM produk WHERE id_produk IN (1, 2);

INSERT INTO voucher (id_voucher, kode_voucher, nama_promo, jenis_potongan, nilai_potongan, min_belanja, kuota, tanggal_mulai, tanggal_berakhir)
VALUES (6, 'TAHUNBARU15', 'Diskon Tahun Baru 15%', 'persen', 15.00, 200000.00, 100, '2026-12-20 00:00:00', '2027-01-05 23:59:59');

SELECT id_voucher, kode_voucher, jenis_potongan, nilai_potongan FROM voucher WHERE id_voucher IN (1, 6);

UPDATE pesanan
SET estimasi_sampai = (
    SELECT estimasi_sampai
    FROM status_pesanan
    WHERE status_pesanan.id_status = pesanan.id_status
)
WHERE id_status IN (
    SELECT id_status
    FROM status_pesanan
    WHERE estimasi_sampai IS NOT NULL
);

SELECT id_pesanan, no_pesanan, id_status, estimasi_sampai FROM pesanan ORDER BY id_pesanan;

ALTER TABLE status_pesanan
    DROP COLUMN estimasi_sampai;


SELECT
    id_produk,
    nama_produk,
    id_kategori,
    harga,
    stok,
    status_produk
FROM produk
WHERE id_kategori IN (1, 5, 7, 8, 9)
  AND (harga BETWEEN 50000 AND 1000000 OR stok >= 50)
  AND status_produk <> 'diarsipkan'
ORDER BY stok DESC, harga ASC
LIMIT 10;

-- Soal 3b
SELECT DISTINCT
    kecamatan,
    kota
FROM alamat_pelanggan
WHERE kota LIKE '%Jakarta%'
  AND kode_pos LIKE '13___'
  AND patokan IS NOT NULL;

-- Soal 3c
SELECT
    id_pelanggan,
    COUNT(*) AS jumlah_pesanan,
    COUNT(catatan_pembeli) AS pesanan_dengan_catatan,
    SUM(total_belanja) AS total_pengeluaran,
    AVG(total_belanja) AS rata_rata_belanja,
    MIN(total_belanja) AS belanja_terendah,
    MAX(total_belanja) AS belanja_tertinggi
FROM pesanan
GROUP BY id_pelanggan
HAVING COUNT(*) >= 2
   AND SUM(total_belanja) > 500000
ORDER BY total_pengeluaran DESC, jumlah_pesanan DESC;

-- Soal 3d 
SELECT
    id_pelanggan,
    COUNT(*) AS jumlah_pesanan,
    COUNT(catatan_pembeli) AS pesanan_dengan_catatan
FROM pesanan
GROUP BY id_pelanggan
ORDER BY id_pelanggan;
