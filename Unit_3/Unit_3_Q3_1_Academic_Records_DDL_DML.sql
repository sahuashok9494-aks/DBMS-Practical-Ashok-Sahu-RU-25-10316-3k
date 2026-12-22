-- Unit Number: 3 | Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints
-- Platform: PostgreSQL

DROP DATABASE IF EXISTS academic_records;
CREATE DATABASE academic_records;
USE academic_records;

CREATE TABLE Department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);
CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id),
    cgpa DECIMAL(3,2) NOT NULL CHECK (cgpa BETWEEN 0 AND 10)
);
CREATE TABLE Faculty (
    faculty_id INTEGER PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);
CREATE TABLE Course (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id),
    faculty_id INTEGER REFERENCES Faculty(faculty_id)
);
CREATE TABLE Enrollment (
    student_id INTEGER REFERENCES Student(student_id) ON DELETE CASCADE,
    course_id VARCHAR(10) REFERENCES Course(course_id),
    semester VARCHAR(20) NOT NULL,
    grade VARCHAR(2) CHECK (grade IN ('A','B','C','D','F')),
    PRIMARY KEY (student_id, course_id, semester)
);

INSERT INTO Department VALUES
(1,'Computer Science'), (2,'Data Science'), (3,'Mathematics');
INSERT INTO Student VALUES
(101,'Aarav Sharma','aarav@example.edu',1,8.40),
(102,'Diya Patel','diya@example.edu',2,9.10),
(103,'Kabir Singh','kabir@example.edu',1,7.80),
(104,'Meera Joshi','meera@example.edu',3,8.00),
(105,'Rohan Verma','rohan@example.edu',2,7.50),
(106,'Isha Gupta','isha@example.edu',1,8.70),
(107,'Vivaan Rao','vivaan@example.edu',3,7.90),
(108,'Anaya Shah','anaya@example.edu',2,9.00);
INSERT INTO Faculty VALUES
(201,'Dr. Rao',1), (202,'Dr. Mehta',2),
(203,'Dr. Khan',3), (204,'Dr. Iyer',1);
INSERT INTO Course VALUES
('CS101','DBMS',1,201), ('CS102','Data Structures',1,204),
('DS201','Data Analytics',2,202), ('DS202','Python for Data Science',2,202),
('MA101','Discrete Mathematics',3,203), ('MA102','Statistics',3,203);
INSERT INTO Enrollment VALUES
(101,'CS101','Sem 3','A'), (101,'CS102','Sem 3','B'),
(102,'DS201','Sem 3','A'), (102,'DS202','Sem 3','A'),
(103,'CS101','Sem 3','B'), (104,'MA101','Sem 3','A'),
(105,'DS201','Sem 3','B'), (106,'CS102','Sem 3','A'),
(107,'MA102','Sem 3','B'), (108,'DS202','Sem 3','A'),
(103,'CS102','Sem 3','A'), (105,'DS202','Sem 3','B');

-- ALTER: add a contact column, then rename it.
ALTER TABLE Student ADD COLUMN phone VARCHAR(20);
ALTER TABLE Student RENAME COLUMN phone TO contact_number;

-- UPDATE selected records.
UPDATE Student SET cgpa = 8.50 WHERE student_id = 101;
UPDATE Enrollment SET grade = 'A'
WHERE student_id = 103 AND course_id = 'CS101' AND semester = 'Sem 3';

-- DELETE a selected student (related enrollments are removed by ON DELETE CASCADE).
-- Kept inside a transaction and rolled back so the sample dataset remains complete.
BEGIN;
DELETE FROM Student WHERE student_id = 108;
ROLLBACK;

-- Demonstrate a constraint failure by uncommenting:
-- INSERT INTO Student VALUES (999,'Invalid Student','bad@example.edu',1,12.00,NULL);

SELECT d.dept_name, COUNT(s.student_id) AS student_count,
       ROUND(AVG(s.cgpa),2) AS average_cgpa
FROM Department d LEFT JOIN Student s ON s.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name ORDER BY d.dept_id;

SELECT s.student_name, c.course_name, e.grade
FROM Enrollment e JOIN Student s USING (student_id)
JOIN Course c USING (course_id)
ORDER BY s.student_id, c.course_id;

-- DDL: CREATE/ALTER/DROP; DML: INSERT/UPDATE/DELETE.
-- Constraints protect valid data from duplicate, missing or out-of-range values.
