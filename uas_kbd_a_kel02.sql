CREATE DATABASE uas_toko_online_kel02

uas_kbd_a_kel02.sql

CREATE TABLE kategori 
  (
  id_kategori INT PRIMARY KEY AUTO_INCREMENT,
  induk_id_kategori INT NULL,
  nama_kategori ,
  deskripsi
  );

CREATE TABLE penjual 
  (
  id_penjual INT PRIMARY KEY AUTO_INCREMENT,
  nama_toko,
  email_penjual,
  no_hp_penjual,
  status_toko,
  asal_kota
  );

CREATE TABLE produk (
  id_produk,
  id_penjual,
  id_kategori,
  nama_produk,
  harga,
  stok,
  status_produk,
  );

CREATE TABLE pelanggan 
  (
  id_pelanggan,
  nama_pelanggan,
  no_hp,
  email,
  );

CREATE TABLE kurir 
  (
  id_kurir,
  nama_kurir,
  no_hp,
  );

CREATE TABLE pesanan 
  (
  id_pesanan,
  no_pesanan,
  id_pelanggan,
  id_alamat,
  id_kurir,
  tanggal_pesanan,
  ongkos_kirim,
  );

CREATE TABLE pembayaran 
  (
  id_pembayaran
  );

CREATE TABLE ulasan 
  (
  id_ulasan,
  id_produk,
  id_pelanggan,
  rating,
  komentar,
  tanggal_ulasan
  );

CREATE TABLE voucher (
  id_voucher
  );

CREATE TABLE alamat_pelanggan 
  (
  id_alamat_pelanggan,
  nomor_rumah,
  nama_jalan VARCHAR(100),
  no_rt INT(3),
  no_rw INT(3),
  kode_pos INT(5),
  kelurahan VARCHAR(100),
  kecamatan VARCHAR(100),
  kota VARCHAR(100),
  provinsi VARCHAR(100),
  patokan TEXT NULL
  );

CREATE TABLE detail_pesanan 
  (
  
  );

CREATE TABLE penggunaan_voucher 
  (
  
  );
