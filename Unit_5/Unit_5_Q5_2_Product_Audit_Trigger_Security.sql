-- Unit Number: 5 | Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers
-- Platform: MySQL 8.0+

DROP DATABASE IF EXISTS product_audit_db;
CREATE DATABASE product_audit_db;
USE product_audit_db;

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE Product_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    operation_type VARCHAR(10) NOT NULL,
    old_stock INT,
    new_stock INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(288) NOT NULL
);

INSERT INTO Product VALUES
(1,'Keyboard',50,1200),(2,'Mouse',100,600);

DELIMITER $$

CREATE TRIGGER product_update_audit
AFTER UPDATE ON Product
FOR EACH ROW
BEGIN
    INSERT INTO Product_Audit
        (product_id, operation_type, old_stock, new_stock,
         old_price, new_price, changed_by)
    VALUES
        (OLD.product_id, 'UPDATE', OLD.stock_quantity, NEW.stock_quantity,
         OLD.price, NEW.price, CURRENT_USER());
END$$

CREATE TRIGGER product_delete_audit
AFTER DELETE ON Product
FOR EACH ROW
BEGIN
    INSERT INTO Product_Audit
        (product_id, operation_type, old_stock, old_price, changed_by)
    VALUES
        (OLD.product_id, 'DELETE', OLD.stock_quantity, OLD.price, CURRENT_USER());
END$$

DELIMITER ;

-- Trigger tests: update one product and delete another.
UPDATE Product SET stock_quantity = 45, price = 1250 WHERE product_id = 1;
DELETE FROM Product WHERE product_id = 2;

SELECT audit_id, product_id, operation_type, old_stock, new_stock,
       old_price, new_price, changed_at, changed_by
FROM Product_Audit ORDER BY audit_id;

-- Optional role/permission demonstration (run as a MySQL administrator).
-- CREATE ROLE 'inventory_manager';
-- CREATE ROLE 'read_only_auditor';
-- GRANT SELECT, INSERT, UPDATE ON product_audit_db.Product TO 'inventory_manager';
-- GRANT SELECT ON product_audit_db.Product TO 'read_only_auditor';
-- GRANT SELECT ON product_audit_db.Product_Audit TO 'read_only_auditor';
-- REVOKE DELETE ON product_audit_db.Product FROM 'inventory_manager';
-- Assign a role to a test account with:
-- GRANT 'inventory_manager' TO 'your_test_user'@'localhost';
-- SET DEFAULT ROLE 'inventory_manager' TO 'your_test_user'@'localhost';
--
-- Least privilege: inventory managers maintain product data; auditors read records;
-- administrator retains full control. Test permissions using separate accounts.
