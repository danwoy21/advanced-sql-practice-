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


