-- Unit Number: 4 | Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF
-- Platform: PostgreSQL

-- Original conceptual relation:
-- ORDER_LINE(Order_ID, Order_Date, Customer_ID, Customer_Name, Customer_City,
--            Product_ID, Product_Name, Unit_Price, Quantity)
--
-- Assumed functional dependencies:
-- Order_ID -> Order_Date, Customer_ID
-- Customer_ID -> Customer_Name, Customer_City
-- Product_ID -> Product_Name, Unit_Price
-- (Order_ID, Product_ID) -> Quantity
-- Candidate key: (Order_ID, Product_ID).
--
-- 1NF: store one product per row; no repeating product groups.
-- 2NF: remove partial dependencies on Order_ID and Product_ID.
-- 3NF: remove transitive dependency Order_ID -> Customer_ID -> Customer details.
-- Resulting tables: Customers, Orders, Products, Order_Item.
-- Under the stated dependencies, each determinant is a key in its relation,
-- so the decomposed relations also satisfy BCNF.
--
-- Anomalies in the unnormalized design:
-- Update: changing a customer city requires multiple order-line updates.
-- Insertion: a product cannot be recorded without an order line.
-- Deletion: deleting the last line for an order may lose order/customer facts.

DROP DATABASE IF EXISTS normalized_sales;
CREATE DATABASE normalized_sales;
USE normalized_sales;

CREATE TABLE Customers (
    customer_id INTEGER PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(80) NOT NULL
);
CREATE TABLE Orders (
    order_id INTEGER PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES Customers(customer_id)
);
CREATE TABLE Products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE Order_Item (
    order_id INTEGER REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INTEGER REFERENCES Products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO Customers VALUES
(1,'Aarav Sharma','Indore'),(2,'Diya Patel','Bhopal');
INSERT INTO Orders VALUES
(5001,'2026-12-01',1),(5002,'2026-12-02',2);
INSERT INTO Products VALUES
(101,'Keyboard',1200),(102,'Mouse',600),(103,'Monitor',9000);
INSERT INTO Order_Item VALUES
(5001,101,1),(5001,102,2),(5002,103,1);

-- Reconstruct the original order-line view using joins.
SELECT o.order_id, o.order_date, c.customer_id, c.customer_name,
       c.customer_city, p.product_id, p.product_name, p.unit_price,
       oi.quantity
FROM Orders o
JOIN Customers c USING (customer_id)
JOIN Order_Item oi USING (order_id)
JOIN Products p USING (product_id)
ORDER BY o.order_id, p.product_id;

-- Lossless join: shared primary/foreign keys reconnect the decomposed tables.
-- Dependency preservation: each listed dependency is enforced within one table.
