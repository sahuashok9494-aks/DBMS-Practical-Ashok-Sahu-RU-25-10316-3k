-- Unit Number: 1 | Question Number: 1.1
-- Practical Title: University Database Blueprint
-- Platform: PostgreSQL
-- Objective: Demonstrate a logical university schema and sample data.

DROP DATABASE IF EXISTS university_blueprint;
CREATE DATABASE university_blueprint;
USE university_blueprint;

CREATE TABLE Department (
    dept_id       INTEGER AUTO_INCREMENT PRIMARY KEY,
    dept_name     VARCHAR(80) NOT NULL UNIQUE,
    office_location VARCHAR(80)
);

CREATE TABLE Student (
    student_id    INTEGER PRIMARY KEY,
    student_name  VARCHAR(100) NOT NULL,
    email         VARCHAR(120) UNIQUE NOT NULL,
    date_of_birth DATE,
    dept_id       INTEGER NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Course (
    course_id     VARCHAR(10) PRIMARY KEY,
    course_name   VARCHAR(100) NOT NULL,
    credits       SMALLINT NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id       INTEGER NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Enrollment (
    student_id INTEGER REFERENCES Student(student_id) ON DELETE CASCADE,
    course_id  VARCHAR(10) REFERENCES Course(course_id) ON DELETE CASCADE,
    semester   VARCHAR(20) NOT NULL,
    grade      VARCHAR(2) CHECK (grade IN ('A','B','C','D','F','I')),
    PRIMARY KEY (student_id, course_id, semester)
);

INSERT INTO Department (dept_name, office_location) VALUES
('Computer Science', 'Block A'), ('Data Science', 'Block B'),
('Mathematics', 'Block C');

INSERT INTO Student VALUES
(101, 'Aarav Sharma', 'aarav@example.edu', '2005-02-14', 1),
(102, 'Diya Patel', 'diya@example.edu', '2004-11-03', 2),
(103, 'Kabir Singh', 'kabir@example.edu', '2005-07-21', 1);

INSERT INTO Course VALUES
('CS101', 'Database Systems', 4, 1),
('DS201', 'Introduction to Data Science', 3, 2),
('MA101', 'Discrete Mathematics', 4, 3);

INSERT INTO Enrollment VALUES
(101, 'CS101', 'Semester 3', 'A'),
(102, 'DS201', 'Semester 3', 'B'),
(103, 'CS101', 'Semester 3', 'A'),
(101, 'MA101', 'Semester 3', 'B');

-- Example external-level view for students.
CREATE VIEW Student_Public_View AS
SELECT student_id, student_name, dept_id FROM Student;

-- Logical query: students with their department names.
SELECT s.student_id, s.student_name, d.dept_name
FROM Student s
JOIN Department d ON d.dept_id = s.dept_id
ORDER BY s.student_id;

-- Enrollment report.
SELECT s.student_name, c.course_name, e.semester, e.grade
FROM Enrollment e
JOIN Student s ON s.student_id = e.student_id
JOIN Course c ON c.course_id = e.course_id
ORDER BY s.student_id, c.course_id;

-- Three-schema architecture:
-- External: Student_Public_View and role-specific views.
-- Conceptual: Department, Student, Course and Enrollment tables.
-- Internal: PostgreSQL pages, indexes and physical storage.
-- Logical data independence: adding Student.phone does not require changing the view.
-- Physical data independence: adding an index changes storage/access paths, not the schema.
