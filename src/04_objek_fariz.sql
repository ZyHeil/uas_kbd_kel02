USE uas_toko_online_kel02;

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