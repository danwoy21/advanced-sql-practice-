CREATE TABLE inventory (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    stock INT,
    stock_status VARCHAR(20),
    last_updated DATE
);

INSERT INTO inventory VALUES
('P001', 'Laptop', 20, 'AVAILABLE', '2026-12-28'),
('P002', 'Mouse', 15, 'AVAILABLE', '2026-12-28'),
('P003', 'Keyboard', 10, 'LOW_STOCK', '2026-12-28'),
('P004', 'Monitor', 8, 'AVAILABLE', '2026-12-28'),
('P005', 'Headset', 5, 'LOW_STOCK', '2026-12-28');


CREATE TABLE daily_transactions (
    transaction_id SERIAL PRIMARY KEY,
    product_id VARCHAR(10),
    product_name VARCHAR(100),
    transaction_type VARCHAR(10),
    quantity INT,
    transaction_date DATE
);

INSERT INTO daily_transactions
(product_id, product_name, transaction_type, quantity, transaction_date)
VALUES
('P001', 'Laptop', 'IN', 10, '2026-12-29'),
('P001', 'Laptop', 'OUT', 3, '2026-12-29'),
('P002', 'Mouse', 'OUT', 5, '2026-12-29'),
('P003', 'Keyboard', 'IN', 20, '2026-12-29'),
('P004', 'Monitor', 'OUT', 7, '2026-12-29'),
('P006', 'Webcam', 'IN', 12, '2026-12-29'),
('P001', 'Laptop', 'OUT', 4, '2026-12-30'),
('P002', 'Mouse', 'IN', 10, '2026-12-30'),
('P003', 'Keyboard', 'OUT', 8, '2026-12-30'),
('P005', 'Headset', 'IN', 15, '2026-12-30'),
('P006', 'Webcam', 'OUT', 2, '2026-12-30'),
('P007', 'Printer', 'IN', 6, '2026-12-30');

=================================================================================
Tantangan MERGE
Tugas utama: Perbarui tabel inventory menggunakan transaksi tanggal 30 Desember 2026.
A. Source aggregation
Buat subquery menggunakan USING.

Ketentuannya:
1. Agregasikan transaksi berdasarkan product_id.
2. IN → menambah stok.
3. OUT → mengurangi stok.
4. Gunakan SUM(CASE WHEN ...).
5. Gunakan GROUP BY.
6. Hanya ambil transaksi tanggal 2026-12-30.
7. Source harus menghasilkan satu baris untuk setiap produk.
    
B. WHEN MATCHED
Jika produk ditemukan di tabel target dan source:
1. Perbarui stok berdasarkan stok lama + perubahan stok.
2. Perbarui stock_status dengan ketentuan:
   - Stok 0 → OUT_OF_STOCK
   - Stok di bawah 10 → LOW_STOCK
   - Stok 10 atau lebih → AVAILABLE
3. Perbarui last_updated menjadi tanggal transaksi.
    
C. WHEN NOT MATCHED
Jika produk tidak ditemukan di tabel target:
1. Masukkan produk baru.
2. Isi product_id dan product_name.
3. Isi stok berdasarkan hasil agregasi transaksi.
4. Tentukan stock_status menggunakan ketentuan yang sama.
5. Isi last_updated dengan tanggal transaksi.

4. Bonus challenge
Advanced
Setelah berhasil menyelesaikan soal utama, coba modifikasi query dengan ketentuan tambahan:
1. Jangan update produk jika total perubahan stok = 0.
2. Jangan insert produk baru jika hasil akhir stok = 0.
3. Gunakan WHEN MATCHED AND untuk memberikan kondisi tambahan.
4. Gunakan RETURNING untuk melihat baris yang terkena operasi MERGE.

===============================================================================
MERGE INTO inventory AS t
USING (
		SELECT 
			product_id, 
			MAX(product_name) AS product_name,
			SUM(
				CASE 
					WHEN transaction_type = 'IN' THEN quantity
					WHEN transaction_type = 'OUT' THEN -quantity
				END
			) AS total_quantity,
			transaction_date
		FROM daily_transactions 
		WHERE transaction_date = '2026-12-30'
		GROUP BY product_id, transaction_date	
) AS s 
ON t.product_id = s.product_id 

WHEN MATCHED AND s.total_quantity != 0
THEN UPDATE SET
	stock = t.stock + s.total_quantity,
	stock_status = CASE
		WHEN t.stock + s.total_quantity = 0  THEN 'OUT_OF_STOCK'
		WHEN t.stock + s.total_quantity < 10 THEN 'LOW_STOCK'
		ELSE 'AVAILABLE'
	END,
	last_updated = s.transaction_date
	
WHEN NOT MATCHED BY TARGET AND s.total_quantity > 0
THEN 
INSERT(
	product_id,
	product_name,
	stock,
	stock_status,
	last_updated
)
VALUES (
	s.product_id,
	s.product_name,
	s.total_quantity, 
	CASE
		WHEN s.total_quantity = 0 THEN 'OUT_OF_STOCK'
		WHEN s.total_quantity < 10 THEN 'LOW_STOCK'
		ELSE 'AVAILABLE'
	END,
	s.transaction_date
);
	


	
	

