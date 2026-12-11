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
