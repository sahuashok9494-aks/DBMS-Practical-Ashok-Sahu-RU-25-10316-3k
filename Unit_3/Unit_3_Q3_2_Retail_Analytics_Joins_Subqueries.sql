-- Unit Number: 3 | Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates
-- Platform: PostgreSQL

DROP DATABASE IF EXISTS retail_analytics;
CREATE DATABASE retail_analytics;
USE retail_analytics;

CREATE TABLE Customer (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL
);
CREATE TABLE Product (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE Order_Item (
    order_id INTEGER REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES Product(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    sale_price DECIMAL(10,2) NOT NULL CHECK (sale_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO Customer VALUES
(1,'Aarav','Indore'),(2,'Diya','Bhopal'),(3,'Kabir','Indore'),
(4,'Meera','Pune');
INSERT INTO Product VALUES
(101,'Keyboard','Accessories',1200),(102,'Mouse','Accessories',600),
(103,'Monitor','Electronics',9000),(104,'Webcam','Electronics',2500),
(105,'Notebook','Stationery',100);
INSERT INTO Orders VALUES
(1001,1,'2026-11-02'),(1002,1,'2026-11-18'),
(1003,2,'2026-12-03'),(1004,3,'2026-12-10');
INSERT INTO Order_Item VALUES
(1001,101,1,1200),(1001,102,2,600),
(1002,103,1,9000),(1003,104,2,2500),
(1004,101,2,1150),(1004,103,1,8800);

-- 1. Customer-wise order totals (INNER JOIN + GROUP BY).
SELECT c.customer_name, COALESCE(SUM(oi.quantity * oi.sale_price),0) AS total_spent
FROM Customer c
LEFT JOIN Orders o ON o.customer_id = c.customer_id
LEFT JOIN Order_Item oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name ORDER BY total_spent DESC;

-- 2. Products never ordered (LEFT JOIN).
SELECT p.product_id, p.product_name
FROM Product p LEFT JOIN Order_Item oi ON oi.product_id = p.product_id
WHERE oi.product_id IS NULL;

-- 3. Highest-value order (aggregate subquery).
SELECT order_id, order_total
FROM (
    SELECT order_id, SUM(quantity * sale_price) AS order_total
    FROM Order_Item GROUP BY order_id
) totals
WHERE order_total = (SELECT MAX(order_total) FROM
    (SELECT SUM(quantity * sale_price) AS order_total
     FROM Order_Item GROUP BY order_id) x);

-- 4. Monthly revenue.
SELECT DATE_FORMAT(o.order_date, '%Y-%m-01') AS revenue_month,
       SUM(oi.quantity * oi.sale_price) AS revenue
FROM Orders o JOIN Order_Item oi USING (order_id)
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m-01')
ORDER BY revenue_month;

-- 5. Category-wise sales with HAVING.
SELECT p.category, SUM(oi.quantity * oi.sale_price) AS category_sales
FROM Product p JOIN Order_Item oi USING (product_id)
GROUP BY p.category HAVING SUM(oi.quantity * oi.sale_price) > 1000;

-- 6. Customers spending above the average customer spend (subquery).
WITH customer_totals AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(oi.quantity * oi.sale_price),0) AS spent
    FROM Customer c LEFT JOIN Orders o USING (customer_id)
    LEFT JOIN Order_Item oi USING (order_id)
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name, spent FROM customer_totals
WHERE spent > (SELECT AVG(spent) FROM customer_totals)
ORDER BY spent DESC;

-- Demonstrates SELECT, WHERE, INNER/LEFT JOIN, GROUP BY, HAVING,
-- aggregate functions and nested subqueries.
