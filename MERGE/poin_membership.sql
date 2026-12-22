CREATE TABLE membership (
    customer_id VARCHAR(5) PRIMARY KEY,
    nama_customer VARCHAR(50),
    total_poin INT,
    status_member VARCHAR(20)
);

INSERT INTO membership VALUES
('C001', 'Andi', 1200, 'Gold'),
('C002', 'Budi',  800, 'Silver'),
('C003', 'Citra', 300, 'Bronze'),
('C004', 'Dewi',    0, 'Inactive'),
('C005', 'Eko',   500, 'Silver'),
('C006', 'Fajar', 200, 'Bronze');

CREATE TABLE aktivitas_poin (
    aktivitas_id VARCHAR(5) PRIMARY KEY,
    customer_id VARCHAR(5),
    jenis_aktivitas VARCHAR(15),
    jumlah_poin INT
);

INSERT INTO aktivitas_poin VALUES
('A001', 'C001', 'TAMBAH', 300),
('A002', 'C001', 'GUNAKAN', 200),

('A003', 'C002', 'TAMBAH', 500),
('A004', 'C002', 'GUNAKAN', 100),

('A005', 'C003', 'TAMBAH', 1000),

('A006', 'C004', 'TAMBAH', 200),

('A007', 'C005', 'GUNAKAN', 500),
('A008', 'C005', 'GUNAKAN', 100),

('A009', 'C007', 'TAMBAH', 1500),
('A010', 'C007', 'GUNAKAN', 200),

('A011', 'C008', 'GUNAKAN', 100);



1. Agregasikan aktivitas poin berdasarkan customer_id menggunakan SUM(CASE WHEN ...).
2. Pastikan TAMBAH menghasilkan poin positif dan GUNAKAN menghasilkan poin negatif.
3. Pastikan hasil agregasi menghasilkan satu baris untuk setiap pelanggan.
4. Jika pelanggan ditemukan di target dan source, tetapi total poin akhirnya negatif, jangan lakukan UPDATE.
5. Jika total poin akhirnya tidak negatif, lakukan UPDATE pada total_poin dan status_member.
6. Tentukan status membership berdasarkan total poin akhir:
   - ≥ 2000: Platinum
   - ≥ 1000: Gold
   - ≥ 500: Silver
   - 0: Bronze
   - = 0: Inactive
7. Jika pelanggan hanya ditemukan di source, lakukan INSERT sebagai pelanggan baru.
8. Isi nama_customer pelanggan baru dengan 'Customer Baru'.
9. Gunakan hasil agregasi source sebagai total_poin pelanggan baru.
10. Tentukan status pelanggan baru berdasarkan ketentuan status membership.
11. Jangan INSERT pelanggan baru jika hasil poin agregasinya negatif.
12. Jika pelanggan hanya ditemukan di target dan memiliki total_poin = 0, lakukan DELETE.
13. Pertahankan pelanggan yang tidak ditemukan di source jika total_poin lebih dari 0.



MERGE INTO membership AS t
USING (
		SELECT 
			customer_id, 
			SUM(
				CASE 
					WHEN jenis_aktivitas = 'TAMBAH' THEN jumlah_poin 
					WHEN jenis_aktivitas = 'GUNAKAN' THEN -jumlah_poin
					ELSE 0
				END
			) AS total_poin		 	
		FROM aktivitas_poin
		GROUP BY customer_id
) AS s
ON t.customer_id = s.customer_id 

WHEN MATCHED AND t.total_poin + s.total_poin < 0 THEN
DO NOTHING 

WHEN MATCHED AND t.total_poin + s.total_poin >= 0 THEN
UPDATE SET 
	total_poin = t.total_poin + s.total_poin,
	status_member = CASE
		WHEN t.total_poin + s.total_poin >= 2000 THEN 'Platinum'
	    WHEN t.total_poin + s.total_poin >= 1000 THEN 'Gold'
	    WHEN t.total_poin + s.total_poin >= 500 THEN 'Silver'
	    WHEN t.total_poin + s.total_poin > 0 THEN 'Bronze'
	    ELSE 'Inactive'
	END
	
WHEN NOT MATCHED BY TARGET AND s.total_poin >= 0
THEN 
	INSERT (
		customer_id,
	    nama_customer,
	    total_poin,
	    status_member
    )
    VALUES (
    	s.customer_id, 
    	'Customer Baru',
    	s.total_poin,
    	CASE
			WHEN s.total_poin >= 2000 THEN 'Platinum'
			WHEN s.total_poin >= 1000 THEN 'Gold'
			WHEN s.total_poin >= 500 THEN 'Silver'
			WHEN s.total_poin > 0 THEN 'Bronze'
			ELSE 'Inactive'
		END
	)
	
WHEN NOT MATCHED BY SOURCE AND t.total_poin = 0 
THEN DELETE;
