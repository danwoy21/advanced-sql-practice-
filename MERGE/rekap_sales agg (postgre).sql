CREATE TABLE rekap_sales (
    sales_id VARCHAR(10) PRIMARY KEY,
    total_omzet BIGINT DEFAULT 0,
    level_bonus VARCHAR(20)
);

CREATE TABLE log_penjualan (
    order_id VARCHAR(10) PRIMARY KEY,
    sales_id VARCHAR(10),
    nilai_order BIGINT
);

INSERT INTO rekap_sales
    (sales_id, total_omzet, level_bonus)
VALUES
    ('S01', 8500000, 'Reguler'),
    ('S02', 12000000, 'Platinum'),
    ('S03', 0, 'Reguler');

INSERT INTO log_penjualan
    (order_id, sales_id, nilai_order)
VALUES
    ('ORD1', 'S01', 1000000),
    ('ORD2', 'S01', 1000000),
    ('ORD3', 'S04', 4500000);


Tugas:
Tulis satu query MERGE dengan aturan:

Kelompokkan dan jumlahkan nilai_order per sales_id dari log_penjualan di dalam klausa USING terlebih dahulu agar tidak terjadi error duplikasi baris saat pencocokan.

Jika sales_id sudah ada di rekap_sales, tambahkan omzet barunya ke total_omzet. Jika akumulasi total_omzet mencapai minimal 10000000, ubah level_bonus menjadi 'Platinum' (jika belum, pertahankan level_bonus lamanya).

Jika sales_id belum ada di rekap_sales, masukkan data baru dengan level_bonus 'Platinum' jika omzetnya minimal 10000000, atau 'Reguler' jika di bawah angka tersebut.

Jika ada sales di rekap_sales yang tidak mencatat penjualan hari ini (WHEN NOT MATCHED BY SOURCE) dan total_omzet-nya masih 0, hapus barisnya.
    

MERGE INTO rekap_sales AS t
USING (
      SELECT 
          sales_id,
          SUM(nilai_order) AS total_order 
      FROM log_penjualan 
      GROUP BY sales_id
) AS s
ON t.sales_id = s.sales_id 

WHEN MATCHED THEN 
UPDATE SET 
    total_omzet = t.total_omzet + s.total_order 
    level_bonus = CASE
        WHEN t.total_omzet + s.total_order >= 10000000
        THEN 'Platinum'
        ELSE t.level_bonus 
    END

WHEN NOT MATCHED BY TARGET THEN
    INSERT (
          sales_id,
          total_omzet, 
          level_bonus
    )
    VALUES (
          s.sales_id,
          s.total_order, 
          CASE 
              WHEN s.total_order >= 10000000
              THEN 'Platinum'
              ELSE 'Reguler'
          END 
    )
    
WHEN NOT MATCHED BY SOURCE AND s.total_omzet = 0 THEN DELETE; -- VERSI > 17 

-- VERSI < 17, query manual:
DELETE FROM rekap_sales AS t
WHERE t.total_omzet = 0
AND NOT EXISTS (
    SELECT *
    FROM log_penjualan AS s
    WHERE t.sales_id = s.sales_id 
);
