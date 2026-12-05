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

WHEN NOT MATCHED THEN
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
    );

DELETE FROM rekap_sales AS t
WHERE t.total_omzet = 0
AND NOT EXISTS (
    SELECT *
    FROM log_penjualan AS s
    WHERE t.sales_id = s.sales_id 
);
