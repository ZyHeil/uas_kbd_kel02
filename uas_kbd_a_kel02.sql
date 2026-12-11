-- ============================================================
-- UAS Praktikum Konsep Basis Data - Kelompok 02, Kelas A
-- Studi kasus : Nusantara Market (Toko Online)
-- DBMS        : MySQL 8.0.16+ / MariaDB (XAMPP)
-- Catatan     : Seluruh skrip disusun menggunakan sintaks standar
--               sesuai Modul Praktikum Konsep Basis Data (Pertemuan 1-14)
--               dan dapat dijalankan berurutan dari awal sampai akhir
--               tanpa error. Query uji penolakan (constraint/trigger)
--               disertakan dalam bentuk komentar agar tidak memutus
--               eksekusi skrip otomatis dan dapat dijalankan terpisah
--               saat demo untuk menampilkan pesan ERROR asli DBMS.
-- ============================================================

-- Soal 1a
DROP DATABASE IF EXISTS uas_toko_online_kel02;
CREATE DATABASE uas_toko_online_kel02;
USE uas_toko_online_kel02;

-- Soal 1b
CREATE TABLE kategori (
    id_kategori INT PRIMARY KEY AUTO_INCREMENT,
    induk_id_kategori INT NULL,
    nama_kategori VARCHAR(100) NOT NULL UNIQUE,
    deskripsi TEXT NULL,
    CONSTRAINT fk_induk_id_kategori FOREIGN KEY (induk_id_kategori) REFERENCES kategori(id_kategori)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

CREATE TABLE penjual (
    id_penjual INT PRIMARY KEY AUTO_INCREMENT,
    nama_toko VARCHAR(100) NOT NULL UNIQUE,
    email_penjual VARCHAR(150) NOT NULL UNIQUE,
    no_hp_penjual VARCHAR(20) NOT NULL,
    asal_kota VARCHAR(100) NOT NULL,
    status_toko ENUM('aktif', 'libur', 'tutup', 'nonaktif') NOT NULL DEFAULT 'aktif',
    tanggal_gabung DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    nama_pelanggan VARCHAR(150) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    no_hp VARCHAR(20) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    tanggal_daftar DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE kurir (
    id_kurir INT PRIMARY KEY AUTO_INCREMENT,
    nama_kurir VARCHAR(100) NOT NULL,
    jenis_layanan VARCHAR(50) NOT NULL,
    no_hp VARCHAR(20) NOT NULL,
    tarif_dasar DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    estimasi_hari VARCHAR(20) NOT NULL,
    CONSTRAINT chk_tarif_dasar CHECK (tarif_dasar >= 0)
);

CREATE TABLE voucher (
    id_voucher INT PRIMARY KEY AUTO_INCREMENT,
    kode_voucher VARCHAR(30) NOT NULL UNIQUE,
    nama_promo VARCHAR(100) NOT NULL,
    jenis_potongan ENUM('persen', 'nominal') NOT NULL DEFAULT 'nominal',
    nilai_potongan DECIMAL(12, 2) NOT NULL,
    min_belanja DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    kuota INT NOT NULL DEFAULT 0,
    tanggal_mulai DATETIME NOT NULL,
    tanggal_berakhir DATETIME NOT NULL,
    CONSTRAINT chk_nilai_potongan CHECK (nilai_potongan > 0),
    CONSTRAINT chk_min_belanja CHECK (min_belanja >= 0),
    CONSTRAINT chk_kuota CHECK (kuota >= 0),
    CONSTRAINT chk_tanggal_berakhir CHECK (tanggal_berakhir > tanggal_mulai)
);

CREATE TABLE status_pesanan (
    id_status INT AUTO_INCREMENT PRIMARY KEY,
    status_paket VARCHAR(100) NOT NULL,
    estimasi_sampai DATE NULL DEFAULT NULL
);

CREATE TABLE produk (
    id_produk INT PRIMARY KEY AUTO_INCREMENT,
    id_penjual INT NOT NULL,
    id_kategori INT NOT NULL,
    nama_produk VARCHAR(150) NOT NULL,
    harga DECIMAL(12, 2) NOT NULL,
    stok INT NOT NULL DEFAULT 0,
    status_produk ENUM('aktif', 'habis', 'diarsipkan') NOT NULL DEFAULT 'aktif',
    CONSTRAINT chk_harga CHECK (harga > 0),
    CONSTRAINT chk_stok CHECK (stok >= 0),
    CONSTRAINT fk_id_penjual FOREIGN KEY (id_penjual) REFERENCES penjual(id_penjual)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_kategori FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE alamat_pelanggan (
    id_alamat_pelanggan INT PRIMARY KEY AUTO_INCREMENT,
    id_pelanggan INT NOT NULL,
    nomor_rumah VARCHAR(20) NOT NULL,
    nama_jalan VARCHAR(100) NOT NULL,
    no_rt VARCHAR(3) NOT NULL,
    no_rw VARCHAR(3) NOT NULL,
    kode_pos VARCHAR(5) NOT NULL,
    kelurahan VARCHAR(100) NOT NULL,
    kecamatan VARCHAR(100) NOT NULL,
    kota VARCHAR(100) NOT NULL,
    provinsi VARCHAR(100) NOT NULL,
    patokan TEXT NULL,
    CONSTRAINT fk_id_pelanggan_alamat FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE pesanan (
    id_pesanan INT PRIMARY KEY AUTO_INCREMENT,
    no_pesanan VARCHAR(30) NOT NULL UNIQUE,
    id_pelanggan INT NOT NULL,
    id_alamat INT NOT NULL,
    id_kurir INT NOT NULL,
    id_status INT NOT NULL,
    tanggal_pesanan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ongkos_kirim DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    total_belanja DECIMAL(12, 2) NOT NULL,
    catatan_pembeli VARCHAR(255) NULL,
    CONSTRAINT chk_ongkos_kirim CHECK (ongkos_kirim >= 0),
    CONSTRAINT chk_total_belanja CHECK (total_belanja >= 0),
    CONSTRAINT fk_id_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_alamat FOREIGN KEY (id_alamat) REFERENCES alamat_pelanggan(id_alamat_pelanggan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_kurir FOREIGN KEY (id_kurir) REFERENCES kurir(id_kurir)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_status FOREIGN KEY (id_status) REFERENCES status_pesanan(id_status)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE detail_pesanan (
    id_detail_pesanan INT PRIMARY KEY AUTO_INCREMENT,
    id_pesanan INT NOT NULL,
    id_produk INT NOT NULL,
    jumlah INT NOT NULL,
    harga_saat_beli DECIMAL(12, 2) NOT NULL,
    subtotal DECIMAL(12, 2) NOT NULL,
    CONSTRAINT chk_jumlah CHECK (jumlah > 0),
    CONSTRAINT chk_harga_saat_beli CHECK (harga_saat_beli > 0),
    CONSTRAINT chk_subtotal CHECK (subtotal >= 0),
    CONSTRAINT fk_id_pesanan_detail FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_produk_detail FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE pembayaran (
    id_pembayaran INT PRIMARY KEY AUTO_INCREMENT,
    id_pesanan INT NOT NULL UNIQUE,
    metode_pembayaran ENUM('transfer_va', 'e-wallet', 'qris', 'kartu_kredit', 'cod') NOT NULL,
    kode_referensi VARCHAR(50) NULL UNIQUE,
    total_bayar DECIMAL(10, 2) NOT NULL,
    status_pembayaran ENUM('menunggu', 'berhasil', 'gagal', 'kadaluarsa') NOT NULL DEFAULT 'menunggu',
    waktu_bayar DATETIME NULL,
    CONSTRAINT chk_total_bayar CHECK (total_bayar > 0),
    CONSTRAINT fk_id_pesanan_pembayaran FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE ulasan (
    id_ulasan INT PRIMARY KEY AUTO_INCREMENT,
    id_produk INT NOT NULL,
    id_pelanggan INT NOT NULL,
    rating TINYINT NOT NULL,
    komentar TEXT NULL,
    tanggal_ulasan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_id_produk_ulasan FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_pelanggan_ulasan FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE penggunaan_voucher (
    id_penggunaan INT PRIMARY KEY AUTO_INCREMENT,
    id_voucher INT NOT NULL,
    id_pesanan INT NOT NULL,
    id_pelanggan INT NOT NULL,
    nominal_potongan DECIMAL(12, 2) NOT NULL,
    waktu_pakai DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_nominal_potongan CHECK (nominal_potongan >= 0),
    CONSTRAINT fk_id_voucher FOREIGN KEY (id_voucher) REFERENCES voucher(id_voucher)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_pesanan_voucher FOREIGN KEY (id_pesanan) REFERENCES pesanan(id_pesanan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_id_pelanggan_voucher FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

-- ============================================================
-- Soal 1e - Tambah kolom (3 kolom pada 3 tabel berbeda)
--   produk.berat_gram   : dasar perhitungan ongkir per berat (NOT NULL, DEFAULT, CHECK >= 1g)
--   pesanan.nomor_resi  : pelacakan paket oleh pembeli (UNIQUE, NULL sampai paket dikirim)
--   penjual.rating_toko : reputasi toko (NOT NULL, DEFAULT, CHECK 1.0-5.0)
-- ============================================================
ALTER TABLE produk
    ADD COLUMN berat_gram INT NOT NULL DEFAULT 100;

ALTER TABLE pesanan
    ADD COLUMN nomor_resi VARCHAR(50) NULL UNIQUE;

ALTER TABLE penjual
    ADD COLUMN rating_toko DECIMAL(2, 1) NOT NULL DEFAULT 5.0,
    ADD CONSTRAINT chk_rating_toko CHECK (rating_toko BETWEEN 1.0 AND 5.0);

-- Soal 1f - Ubah definisi kolom: nama produk diperlebar 150 -> 255
-- (memperlebar tidak memotong data lama, sehingga aman)
ALTER TABLE produk
    MODIFY COLUMN nama_produk VARCHAR(255) NOT NULL;

-- Soal 1g - ADD CONSTRAINT (bukti ditolak/diterima ada di bagian
-- "Bukti Soal 1g" setelah data terisi)
ALTER TABLE produk
    ADD CONSTRAINT chk_berat_gram CHECK (berat_gram > 0);

-- Soal 1g - Hapus constraint redundan:
-- UNIQUE pada kategori.nama_kategori dihapus karena kategori bertingkat
-- (self relation) boleh memiliki nama subkategori sama di induk berbeda
-- (mis. "Aksesoris" di bawah Elektronik dan di bawah Fashion).
-- Tidak ada FK yang bergantung pada index ini; relasi induk-anak
-- memakai id_kategori, sehingga tabel lain tidak terpengaruh.
ALTER TABLE kategori
    DROP INDEX nama_kategori;

-- ============================================================
-- Soal 2 - Kebutuhan bisnis baru: program member/loyalitas pelanggan,
-- kode singkat kurir untuk integrasi, dan estimasi tanggal sampai
-- per pesanan (bukan per status).
-- ============================================================

-- Soal 2a - Tambah kolom baru (4 kolom pada 3 tabel; constraint:
-- NOT NULL, DEFAULT, CHECK, UNIQUE, ENUM)
--   pelanggan.poin_loyalitas : INT NOT NULL DEFAULT 0 + CHECK >= 0
--   pelanggan.status_member  : ENUM tingkatan member, DEFAULT 'reguler'
--   kurir.kode_kurir         : kode singkat unik, boleh kosong dahulu (UNIQUE)
--   pesanan.estimasi_sampai  : DATE, validasi tanggal estimasi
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

-- Soal 2b - Ubah definisi kolom: estimasi layanan kurir kargo bisa lebih
-- panjang dari 20 karakter. Diperlebar (bukan dipersempit) sehingga data
-- lama tidak terpotong; bila dipersempit harus dicek MAX(LENGTH()) dahulu.
ALTER TABLE kurir
    MODIFY COLUMN estimasi_hari VARCHAR(30) NOT NULL;

-- Soal 2c - ADD CONSTRAINT: potongan voucher persen tidak boleh > 100
-- (bukti ditolak/diterima ada di bagian "Bukti Soal 2c")
ALTER TABLE voucher
    ADD CONSTRAINT chk_persen_maks
        CHECK (jenis_potongan = 'nominal' OR nilai_potongan <= 100);

-- ============================================================
-- Soal 2 - INSERT data (stok produk = stok saat ini; pesanan lama
-- dicatat sebagai riwayat sebelum trigger stok aktif)
-- ============================================================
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

-- Soal 2 - UPDATE dan DELETE (seluruhnya memakai WHERE)
UPDATE pesanan
SET nomor_resi = 'JNE-20261201-001'
WHERE id_pesanan = 1;

UPDATE penjual
SET status_toko = 'aktif', rating_toko = 4.8
WHERE id_penjual = 4;

DELETE FROM voucher
WHERE id_voucher = 5 AND kuota = 0;

-- Soal 2 - Data untuk kolom baru (2a & 1e)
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

-- ============================================================
-- Bukti Soal 1g - CHECK chk_berat_gram
--   DITERIMA : UPDATE berat_gram = 200 (blok UPDATE produk di atas)
--   DITOLAK  : berat_gram = 0 (melanggar CHECK berat_gram > 0)
-- Catatan demo: baris pengujian DITOLAK dikomentari agar skrip
-- dapat dijalankan penuh tanpa berhenti; hapus komentar untuk
-- menampilkan pesan ERROR Check constraint asli dari MySQL/MariaDB.
-- ============================================================
-- UPDATE produk SET berat_gram = 0 WHERE id_produk = 2;

SELECT id_produk, nama_produk, berat_gram FROM produk WHERE id_produk IN (1, 2);

-- ============================================================
-- Bukti Soal 2c - CHECK chk_persen_maks pada voucher
--   DITOLAK  : jenis_potongan = 'persen' dengan nilai_potongan = 150 (> 100)
--   DITERIMA : jenis_potongan = 'persen' dengan nilai_potongan = 15 (<= 100)
-- ============================================================
-- INSERT INTO voucher (id_voucher, kode_voucher, nama_promo, jenis_potongan, nilai_potongan, min_belanja, kuota, tanggal_mulai, tanggal_berakhir)
-- VALUES (99, 'SALAH150', 'Diskon 150 Persen', 'persen', 150.00, 100000.00, 10, '2026-12-01 00:00:00', '2026-12-31 23:59:59');

INSERT INTO voucher (id_voucher, kode_voucher, nama_promo, jenis_potongan, nilai_potongan, min_belanja, kuota, tanggal_mulai, tanggal_berakhir)
VALUES (6, 'TAHUNBARU15', 'Diskon Tahun Baru 15%', 'persen', 15.00, 200000.00, 100, '2026-12-20 00:00:00', '2027-01-05 23:59:59');

SELECT id_voucher, kode_voucher, jenis_potongan, nilai_potongan FROM voucher WHERE id_voucher IN (1, 6);

-- ============================================================
-- Soal 2d - Hapus kolom redundan: status_pesanan.estimasi_sampai
-- Estimasi sampai adalah milik tiap pesanan, bukan milik status (semua
-- pesanan berstatus sama otomatis berbagi tanggal yang sama). Nilainya
-- dipindahkan dulu ke pesanan.estimasi_sampai memakai subquery,
-- lalu kolom lama dihapus.
-- Dampak: tidak ada FK/view/trigger yang memakai kolom ini, relasi
-- pesanan -> status_pesanan (id_status) tetap utuh.
-- ============================================================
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

-- ============================================================
-- Soal 3 - Seleksi data, pattern matching, agregat
-- ============================================================

-- Soal 3a
-- Pertanyaan bisnis: Produk apa saja (selain yang diarsipkan) pada
-- kategori Elektronik, Smartphone, Pakaian Pria/Wanita, dan Makanan
-- Ringan yang harganya terjangkau (Rp50.000-Rp1.000.000) ATAU stoknya
-- melimpah (>= 50)? Urutkan dari stok terbanyak lalu harga termurah,
-- tampilkan 10 teratas sebagai kandidat produk andalan promo.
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
-- Pertanyaan bisnis: Kecamatan dan kota mana saja di wilayah Jakarta
-- dengan kode pos berawalan 13 (5 digit) yang alamat pelanggannya
-- memiliki patokan lokasi? Dipakai tim logistik untuk menentukan area
-- yang kurirnya mudah menemukan alamat.
SELECT DISTINCT
    kecamatan,
    kota
FROM alamat_pelanggan
WHERE kota LIKE '%Jakarta%'
  AND kode_pos LIKE '13___'
  AND patokan IS NOT NULL;

-- Soal 3c
-- Pertanyaan bisnis: Pelanggan mana yang sudah berbelanja minimal 2 kali
-- dengan total pengeluaran lebih dari Rp500.000, beserta ringkasan nilai
-- pesanannya? Dipakai untuk memilih pelanggan loyal.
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

-- Soal 3d - Analisis (pendukung)
-- 1) Syarat COUNT(*) >= 2 dan SUM(...) > 500000 memakai fungsi agregat,
--    yang baru dihitung setelah GROUP BY. WHERE dievaluasi sebelum
--    pengelompokan sehingga tidak bisa memuat agregat; HAVING
--    menyaring kelompok hasil agregasi.
-- 2) COUNT(*) menghitung semua baris, COUNT(kolom) hanya yang tidak NULL.
--    Pada hasil 3c keduanya sama karena pelanggan yang pesanannya tanpa
--    catatan (pelanggan 4) tersaring HAVING. Query pendamping tanpa
--    HAVING memperlihatkan perbedaannya:
--    Pertanyaan bisnis: berapa pesanan tiap pelanggan dan berapa di
--    antaranya yang disertai catatan pembeli?
SELECT
    id_pelanggan,
    COUNT(*) AS jumlah_pesanan,
    COUNT(catatan_pembeli) AS pesanan_dengan_catatan
FROM pesanan
GROUP BY id_pelanggan
ORDER BY id_pelanggan;

-- ============================================================
-- Soal 4 - JOIN dan Subquery
-- ============================================================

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

-- ============================================================
-- Soal 5a - View
-- ============================================================
-- (a) View laporan manajemen (6 tabel). Catatan: total_belanja adalah
--     total per pesanan, sehingga muncul berulang pada tiap baris item;
--     jangan di-SUM langsung.
CREATE VIEW v_laporan_transaksi AS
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

-- (b) View katalog: menyembunyikan kolom sensitif (email dan no HP
--     penjual, id penjual) dan hanya menampilkan produk/toko aktif.
CREATE VIEW v_katalog_produk AS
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
WHERE pr.status_produk = 'aktif'
  AND pj.status_toko = 'aktif';

-- Manfaat view: query gabungan 6 tabel ditulis sekali dan dipakai ulang,
-- kolom sensitif disembunyikan, dan hak akses dapat diberikan pada view
-- tanpa membuka tabel dasarnya.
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

-- ============================================================
-- Soal 5b - Trigger
-- ============================================================
CREATE TABLE log_stok_produk (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    id_produk INT NOT NULL,
    id_pesanan INT NOT NULL,
    stok_lama INT NOT NULL,
    stok_baru INT NOT NULL,
    keterangan VARCHAR(150) NOT NULL,
    waktu_perubahan DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_log_produk FOREIGN KEY (id_produk) REFERENCES produk(id_produk)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

DELIMITER //

-- (a) BEFORE INSERT: validasi lintas tabel (status dan stok produk) yang
--     tidak dapat ditangani CHECK, karena CHECK hanya melihat baris sendiri.
CREATE TRIGGER trg_cek_stok_sebelum_pesan
BEFORE INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    DECLARE v_stok INT;
    DECLARE v_status VARCHAR(20);

    SELECT stok, status_produk INTO v_stok, v_status
    FROM produk
    WHERE id_produk = NEW.id_produk;

    IF v_status <> 'aktif' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: Produk tidak aktif atau stok habis.';
    ELSEIF NEW.jumlah > v_stok THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal: Jumlah pesanan melebihi stok produk yang tersedia.';
    END IF;
END //

-- (b) AFTER INSERT: mengurangi stok produk, mengubah status menjadi
--     'habis' bila stok mencapai 0, mencatat perubahan ke log_stok_produk,
--     dan menjaga konsistensi total_belanja pada pesanan serta
--     total_bayar pada pembayaran yang masih berstatus 'menunggu'.
CREATE TRIGGER trg_kurangi_stok_setelah_pesan
AFTER INSERT ON detail_pesanan
FOR EACH ROW
BEGIN
    DECLARE v_stok_lama INT;
    DECLARE v_stok_baru INT;

    SELECT stok INTO v_stok_lama
    FROM produk
    WHERE id_produk = NEW.id_produk;

    SET v_stok_baru = v_stok_lama - NEW.jumlah;

    UPDATE produk
    SET stok = v_stok_baru
    WHERE id_produk = NEW.id_produk;

    IF v_stok_baru = 0 THEN
        UPDATE produk
        SET status_produk = 'habis'
        WHERE id_produk = NEW.id_produk;
    END IF;

    INSERT INTO log_stok_produk (id_produk, id_pesanan, stok_lama, stok_baru, keterangan)
    VALUES (
        NEW.id_produk,
        NEW.id_pesanan,
        v_stok_lama,
        v_stok_baru,
        'Pengurangan stok otomatis dari transaksi detail_pesanan'
    );

    UPDATE pesanan
    SET total_belanja = total_belanja + NEW.subtotal
    WHERE id_pesanan = NEW.id_pesanan;

    UPDATE pembayaran
    SET total_bayar = total_bayar + NEW.subtotal
    WHERE id_pesanan = NEW.id_pesanan
      AND status_pembayaran = 'menunggu';
END //

DELIMITER ;

-- ============================================================
-- Soal 5c - Pengujian trigger (pesanan 6: status Menunggu Pembayaran)
-- ============================================================
-- Data SEBELUM
SELECT id_produk, nama_produk, stok, status_produk FROM produk WHERE id_produk IN (5, 6);
SELECT id_pesanan, total_belanja FROM pesanan WHERE id_pesanan = 6;
SELECT id_pesanan, total_bayar, status_pembayaran FROM pembayaran WHERE id_pesanan = 6;
SELECT * FROM log_stok_produk;

-- Uji 1 (DITOLAK - produk 6 berstatus 'habis'):
-- Jalankan terpisah untuk menampilkan ERROR 1644 dari trigger BEFORE INSERT
-- INSERT INTO detail_pesanan (id_pesanan, id_produk, jumlah, harga_saat_beli, subtotal)
-- VALUES (6, 6, 1, 65000.00, 65000.00);

-- Uji 2 (DITOLAK - jumlah 999 melebihi stok produk 5):
-- Jalankan terpisah untuk menampilkan ERROR 1644 dari trigger BEFORE INSERT
-- INSERT INTO detail_pesanan (id_pesanan, id_produk, jumlah, harga_saat_beli, subtotal)
-- VALUES (6, 5, 999, 25000.00, 24975000.00);

-- Uji 3 (DITERIMA): 2 unit produk 5 (stok mencukupi)
INSERT INTO detail_pesanan (id_pesanan, id_produk, jumlah, harga_saat_beli, subtotal)
VALUES (6, 5, 2, 25000.00, 50000.00);

-- Data SESUDAH (stok 100 -> 98, total_belanja 125000 -> 175000,
-- total_bayar 140000 -> 190000, satu baris log baru)
SELECT id_produk, nama_produk, stok, status_produk FROM produk WHERE id_produk IN (5, 6);
SELECT id_pesanan, total_belanja FROM pesanan WHERE id_pesanan = 6;
SELECT id_pesanan, total_bayar, status_pembayaran FROM pembayaran WHERE id_pesanan = 6;
SELECT * FROM log_stok_produk;

-- ============================================================
-- Soal 5d & 5e - DCL
-- ============================================================
DROP USER IF EXISTS 'admin_marketplace'@'localhost';
DROP USER IF EXISTS 'staff_operasional'@'localhost';
DROP USER IF EXISTS 'analis_katalog'@'localhost';

CREATE USER 'admin_marketplace'@'localhost' IDENTIFIED BY 'AdminNusantara#2026';
CREATE USER 'staff_operasional'@'localhost' IDENTIFIED BY 'StaffOps#2026';
CREATE USER 'analis_katalog'@'localhost' IDENTIFIED BY 'AnalisKatalog#2026';

-- Level database
GRANT ALL PRIVILEGES ON uas_toko_online_kel02.* TO 'admin_marketplace'@'localhost';

-- Level tabel dan kolom
GRANT SELECT, INSERT, UPDATE, DELETE ON uas_toko_online_kel02.pesanan TO 'staff_operasional'@'localhost';
GRANT SELECT, UPDATE ON uas_toko_online_kel02.status_pesanan TO 'staff_operasional'@'localhost';
GRANT SELECT (id_produk, nama_produk, stok, status_produk), UPDATE (stok, status_produk) ON uas_toko_online_kel02.produk TO 'staff_operasional'@'localhost';

-- Level view
GRANT SELECT ON uas_toko_online_kel02.v_katalog_produk TO 'analis_katalog'@'localhost';
GRANT SELECT ON uas_toko_online_kel02.v_laporan_transaksi TO 'analis_katalog'@'localhost';

-- REVOKE: staf operasional tidak boleh menghapus pesanan
REVOKE DELETE ON uas_toko_online_kel02.pesanan FROM 'staff_operasional'@'localhost';

SHOW GRANTS FOR 'admin_marketplace'@'localhost';
SHOW GRANTS FOR 'staff_operasional'@'localhost';
SHOW GRANTS FOR 'analis_katalog'@'localhost';

-- Bukti akses (jalankan di sesi terpisah, login sebagai user terkait):
--   mysql -u analis_katalog -p
--     SELECT * FROM uas_toko_online_kel02.v_katalog_produk;            -- BERHASIL
--     SELECT no_hp, email FROM uas_toko_online_kel02.pelanggan;        -- DITOLAK
--   mysql -u staff_operasional -p
--     SELECT id_produk, stok FROM uas_toko_online_kel02.produk;        -- BERHASIL
--     SELECT harga FROM uas_toko_online_kel02.produk;                  -- DITOLAK (kolom)
--     DELETE FROM uas_toko_online_kel02.pesanan WHERE id_pesanan = 999; -- DITOLAK (REVOKE)
