CREATE TABLE stok_gudang (
    produk_id VARCHAR(5) PRIMARY KEY,
    nama_produk VARCHAR(50),
    stok INT,
    harga DECIMAL(12,2),
    status_produk VARCHAR(20)
);

INSERT INTO stok_gudang VALUES
('P001', 'Laptop',  20, 8000000, 'Aktif'),
('P002', 'Mouse',   50, 150000,  'Aktif'),
('P003', 'Keyboard', 0, 300000, 'Habis'),
('P004', 'Monitor', 10, 2000000, 'Aktif'),
('P005', 'Webcam',   0, 500000, 'Habis');

CREATE TABLE transaksi_gudang (
    transaksi_id VARCHAR(5) PRIMARY KEY,
    produk_id VARCHAR(5),
    jenis_transaksi VARCHAR(10),
    jumlah INT
);

INSERT INTO transaksi_gudang VALUES
('T001', 'P001', 'MASUK', 10),
('T002', 'P001', 'KELUAR', 5),
('T003', 'P002', 'KELUAR', 15),
('T004', 'P002', 'MASUK', 20),
('T005', 'P003', 'MASUK', 30),
('T006', 'P006', 'MASUK', 40),
('T007', 'P006', 'MASUK', 10),
('T008', 'P004', 'KELUAR', 10);



1. Source

Lakukan agregasi berdasarkan produk_id dengan menghitung total barang masuk dan keluar.

Gunakan conditional aggregation (SUM + CASE).

2. WHEN MATCHED

Jika produk ditemukan di kedua tabel:
- Update stok dengan rumus stok sebelumnya + barang masuk - barang keluar.
- Update status produk:
  - Stok > 0 → Aktif
  - Stok = 0 → Habis
3. WHEN NOT MATCHED BY TARGET

Jika produk hanya ditemukan di source:
- Masukkan produk baru.
- nama_produk = 'Produk Baru'.
- harga = 0.
- Stok = total barang masuk - total barang keluar.
- Status mengikuti ketentuan sebelumnya.
4. WHEN NOT MATCHED BY SOURCE

Jika produk di target tidak ditemukan di source:
- Hapus produk hanya jika stok = 0.
- Produk dengan stok lebih dari 0 tetap dipertahankan.


MERGE INTO stok_gudang AS t
USING (SELECT
			produk_id, 
			SUM(
				CASE 
					WHEN jenis_transaksi = 'MASUK' THEN jumlah
					WHEN jenis_transaksi = 'KELUAR' THEN -jumlah
					ELSE 0
				END
			) AS stok
			FROM transaksi_gudang
			GROUP BY produk_id
) AS s
ON t.produk_id = s.produk_id

WHEN MATCHED AND t.stok + s.stok >= 0 THEN  -- kondisi AND t.stok + s.stok >= 0 utk memfilter data, menolak transaksi negatif sbg update 
UPDATE SET
	stok = t.stok + s.stok,
	status_produk = CASE
		WHEN t.stok + s.stok > 0 THEN 'Aktif'
		ELSE 'Habis'
	END

WHEN NOT MATCHED BY TARGET AND s.stok >= 0 THEN -- AND s.stok >= 0 utk memfilter data, transaksi negatif tdk akan di-insert
INSERT (
		produk_id, 
		nama_produk,
		stok,
		harga, 
		status_produk 
)

VALUES (
		s.produk_id,
		'Produk Baru',
		s.stok, 
		0, 
		CASE
			WHEN s.stok > 0 THEN 'Aktif'
			ELSE 'Habis'
		END
)

WHEN NOT MATCHED BY SOURCE AND t.stok = 0 THEN DELETE;
