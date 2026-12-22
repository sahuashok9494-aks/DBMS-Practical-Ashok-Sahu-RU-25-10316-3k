-- Unit Number: 5 | Question Number: 5.1
-- Practical Title: Stored Function & Procedure Toolkit (MySQL)
-- Platform: MySQL 8.0+

DROP DATABASE IF EXISTS payroll_db;
CREATE DATABASE payroll_db;
USE payroll_db;

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE Employee (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100) NOT NULL,
    dept_id INT NOT NULL,
    basic_pay DECIMAL(10,2) NOT NULL CHECK (basic_pay > 0),
    allowance DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (allowance >= 0),
    deduction DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (deduction >= 0),
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);
CREATE TABLE Salary_Transaction (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    pay_month DATE NOT NULL,
    gross_pay DECIMAL(10,2) NOT NULL,
    net_pay DECIMAL(10,2) NOT NULL,
    processed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (employee_id, pay_month),
    FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

INSERT INTO Department VALUES (1,'Technology'),(2,'Analytics');
INSERT INTO Employee VALUES
(101,'Aarav Sharma',1,30000,5000,2000),
(102,'Diya Patel',2,32000,4000,1500),
(103,'Kabir Singh',1,28000,3000,1000);

DELIMITER $$

CREATE FUNCTION calculate_net_salary(
    p_basic DECIMAL(10,2),
    p_allowance DECIMAL(10,2),
    p_deduction DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_basic IS NULL OR p_allowance IS NULL OR p_deduction IS NULL
       OR p_basic <= 0 OR p_allowance < 0 OR p_deduction < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid salary inputs';
    END IF;

    IF p_deduction > p_basic + p_allowance THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Deductions cannot exceed gross salary';
    END IF;

    RETURN p_basic + p_allowance - p_deduction;
END$$

CREATE PROCEDURE process_department_payroll(
    IN p_dept_id INT,
    IN p_pay_month DATE
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_employee_id INT;
    DECLARE v_basic DECIMAL(10,2);
    DECLARE v_allowance DECIMAL(10,2);
    DECLARE v_deduction DECIMAL(10,2);
    DECLARE v_net DECIMAL(10,2);

    DECLARE employee_cursor CURSOR FOR
        SELECT employee_id, basic_pay, allowance, deduction
        FROM Employee
        WHERE dept_id = p_dept_id
        ORDER BY employee_id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    IF p_pay_month IS NULL OR DAY(p_pay_month) <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Provide the first day of the payroll month';
    END IF;

    OPEN employee_cursor;

    payroll_loop: LOOP
        FETCH employee_cursor
        INTO v_employee_id, v_basic, v_allowance, v_deduction;

        IF v_done = 1 THEN
            LEAVE payroll_loop;
        END IF;

        SET v_net = calculate_net_salary(v_basic, v_allowance, v_deduction);

        INSERT INTO Salary_Transaction
            (employee_id, pay_month, gross_pay, net_pay)
        VALUES
            (v_employee_id, p_pay_month, v_basic + v_allowance, v_net)
        ON DUPLICATE KEY UPDATE
            gross_pay = VALUES(gross_pay),
            net_pay = VALUES(net_pay),
            processed_at = CURRENT_TIMESTAMP;
    END LOOP;

    CLOSE employee_cursor;
END$$

DELIMITER ;

-- Function test.
SELECT calculate_net_salary(30000, 5000, 2000) AS sample_net_salary;

-- Procedure test.
CALL process_department_payroll(1, '2026-12-01');

SELECT st.transaction_id, e.employee_name, d.dept_name,
       st.pay_month, st.gross_pay, st.net_pay
FROM Salary_Transaction st
JOIN Employee e ON e.employee_id = st.employee_id
JOIN Department d ON d.dept_id = e.dept_id
ORDER BY e.employee_id;

-- Invalid-input test (run separately; expected to raise an error):
-- SELECT calculate_net_salary(1000, 100, 1500);
