CREATE TABLE inventory (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    stock INT,
    stock_status VARCHAR(20),
    last_updated DATE
);

CREATE TABLE daily_transactions (
    transaction_id SERIAL PRIMARY KEY,
    product_id VARCHAR(10),
    product_name VARCHAR(100),
    transaction_type VARCHAR(10),
    quantity INT,
    transaction_date DATE
);

INSERT INTO inventory VALUES
('P001', 'Laptop', 20, 'AVAILABLE', '2026-12-22'),
('P002', 'Mouse', 15, 'AVAILABLE', '2026-12-22'),
('P003', 'Keyboard', 8, 'LOW_STOCK', '2026-12-22'),
('P004', 'Monitor', 5, 'LOW_STOCK', '2026-12-22'),
('P005', 'Headset', 0, 'OUT_OF_STOCK', '2026-12-22');

INSERT INTO daily_transactions
(product_id, product_name, transaction_type, quantity, transaction_date)
VALUES
('P001', 'Laptop', 'IN', 10, '2026-12-23'),
('P001', 'Laptop', 'OUT', 5, '2026-12-23'),
('P002', 'Mouse', 'OUT', 10, '2026-12-23'),
('P002', 'Mouse', 'OUT', 8, '2026-12-23'),
('P003', 'Keyboard', 'IN', 20, '2026-12-23'),
('P003', 'Keyboard', 'OUT', 5, '2026-12-23'),
('P004', 'Monitor', 'OUT', 3, '2026-12-23'),
('P005', 'Headset', 'IN', 15, '2026-12-23'),
('P006', 'Webcam', 'IN', 12, '2026-12-23'),
('P006', 'Webcam', 'OUT', 2, '2026-12-23'),
('P007', 'Microphone', 'OUT', 5, '2026-12-23'),
('P008', 'Speaker', 'IN', 0, '2026-12-23');

========================================================================================================
A. Source aggregation
1. Agregasikan transaksi berdasarkan product_id.
2. Gunakan SUM(CASE WHEN ...).
3. IN menghasilkan nilai positif.
4. OUT menghasilkan nilai negatif.
5. Source harus menghasilkan maksimal satu baris per product_id.
6. Hanya proses transaksi dengan tanggal 2026-12-23.
B. WHEN MATCHED
Jika produk ditemukan di target dan source:

Kondisi pertama:

- Jika hasil akhir stok kurang dari 0, jangan ubah data target sama sekali.

Kondisi kedua:

- Jika hasil akhir stok sama dengan 0, update:
- stock = 0
- stock_status = 'OUT_OF_STOCK'
- last_updated = '2026-12-23'
Kondisi ketiga:

- Jika hasil akhir stok lebih dari 0 tetapi kurang dari 10:
- stock_status = 'LOW_STOCK'
Kondisi keempat:

- Jika hasil akhir stok minimal 10:
- stock_status = 'AVAILABLE'
Pastikan stok dan tanggal pembaruan juga diperbarui dengan benar.
C. WHEN NOT MATCHED
Jika produk tidak ditemukan di target:
1. Jika net transaction lebih dari 0, insert produk baru.
2. Jika net transaction sama dengan 0, jangan insert.
3. Jika net transaction kurang dari 0, jangan insert.
4. Produk baru harus mendapatkan status sesuai ketentuan stok di atas.
D. Batasan teknis
- Wajib menggunakan MERGE INTO.
- Wajib menggunakan USING.
- Wajib menggunakan WHEN MATCHED.
- Wajib menggunakan WHEN NOT MATCHED.
- Gunakan UPDATE SET dan INSERT.
- Tidak boleh menggunakan UPDATE atau INSERT terpisah di luar MERGE.
- Tidak boleh menggunakan CTE untuk menggantikan source aggregation.

Pertanyaan analisis
Sebelum menulis query, jawab dulu pertanyaan berikut:
1. Berapa net transaction masing-masing produk?
2. Produk mana yang mengalami penolakan update karena stok negatif?
3. Produk mana yang harus di-insert?
4. Produk mana yang tidak boleh di-insert?
5. Berapa stok akhir setiap produk setelah MERGE?

Expected result
Setelah MERGE, kondisi inventory seharusnya seperti ini:
Product	Final Stock	Status
P001	25	AVAILABLE
P002	15	AVAILABLE
P003	23	AVAILABLE
P004	2	LOW_STOCK
P005	15	AVAILABLE
P006	10	AVAILABLE
P007	Tidak ada	Tidak di-insert
P008	Tidak ada	Tidak di-insert
============================================================================================================

MERGE INTO inventory AS t
USING (
		SELECT 
			product_id, 
			MAX(product_name) AS product_name, --supaya menghasilkan 1 id -> 1 nama produk, jadi kalau ada 1 id yang memiliki nama berbeda, maka akan diambil nama yg paling besar (kolasi z > a)
			SUM(
				CASE
					WHEN transaction_type = 'IN' THEN quantity
					WHEN transaction_type = 'OUT' THEN -quantity
				END
			) AS total_quantity,
			MAX(transaction_date) AS latest_transaction_date
		FROM daily_transactions
		WHERE transaction_date = '2026-12-23'
		GROUP BY product_id
) AS s
ON t.product_id = s.product_id

WHEN MATCHED AND t.stock + s.total_quantity >= 0 THEN 
UPDATE SET 
	stock = t.stock + s.total_quantity,
	stock_status = CASE
		WHEN t.stock + s.total_quantity = 0 THEN 'OUT_OF_STOCK'
		WHEN t.stock + s.total_quantity < 10 THEN 'LOW_STOCK'
		ELSE 'AVAILABLE'
	END,
	last_updated = s.latest_transaction_date

WHEN NOT MATCHED BY TARGET AND s.total_quantity > 0 THEN 
INSERT(
	 product_id,
	 product_name, 
	 stock,
	 stock_status,
	 last_updated
)
VALUES(
	s.product_id,
	s.product_name,
	s.total_quantity, 
	CASE
		WHEN s.total_quantity < 10 THEN 'LOW_STOCK'
		ELSE 'AVAILABLE'
	END,
	s.latest_transaction_date
);
	




