CREATE table ss7_kha2.customer (
    customer_id serial primary key ,
    full_name varchar(100),
    email varchar(100),
    phone VARCHAR(15)
);

create table ss7_kha2.orders (
    order_id serial primary key ,
    customer_id int references customers(customer_id),
    total_amount decimal(10, 2),
    order_date date
);

--1
CREATE VIEW ss7_kha2.v_order_summary AS
SELECT
    c.full_name,
    o.total_amount,
    o.order_date
FROM
    ss7_kha2.customer c
        JOIN
    ss7_kha2.orders o ON c.customer_id = o.customer_id;

--2
SELECT * FROM ss7_kha2.v_order_summary;

--3
DROP VIEW IF EXISTS ss7_kha2.v_order_summary;

CREATE VIEW ss7_kha2.v_order_summary AS
SELECT
    c.full_name,
    o.order_id,
    o.total_amount,
    o.order_date
FROM ss7_kha2.orders o
JOIN ss7_kha2.customer c ON o.customer_id = c.customer_id
WHERE o.total_amount > 0
WITH CHECK OPTION;

UPDATE ss7_kha2.v_order_summary
SET total_amount = 750000.00
WHERE full_name = 'Nguyễn Văn A'
  AND order_date = '2025-11-01';

--4
CREATE VIEW ss7_kha2.v_monthly_sales AS
SELECT
    DATE_TRUNC('month', order_date) AS sale_month,
    SUM(total_amount) AS total_revenue,
    COUNT(*) AS order_count
FROM
    ss7_kha2.orders
GROUP BY
    DATE_TRUNC('month', order_date)
ORDER BY
    sale_month DESC;

--5
-- Xóa View bình thường
DROP VIEW ss7_kha2.v_monthly_sales;

-- Tạo Materialized View
CREATE MATERIALIZED VIEW ss7_kha2.mview_monthly_sales AS
SELECT
    DATE_TRUNC('month', order_date) AS sale_month,
    SUM(total_amount) AS total_revenue
FROM ss7_kha2.orders
GROUP BY DATE_TRUNC('month', order_date);

-- Cập nhật dữ liệu (phải chạy thủ công)
REFRESH MATERIALIZED VIEW ss7_kha2.mview_monthly_sales;

-- Xóa
DROP MATERIALIZED VIEW ss7_kha2.mview_monthly_sales;