-- Unit Number: 4 | Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer
-- Platform: PostgreSQL

-- Relation:
-- UNIVERSITY_RECORD(Student_ID, Student_Name, Dept_ID, Dept_Name,
--                  Course_ID, Course_Name, Faculty_ID, Faculty_Name, Grade)
--
-- Assumed business rules / functional dependencies:
-- Student_ID -> Student_Name, Dept_ID
-- Dept_ID -> Dept_Name
-- Course_ID -> Course_Name, Faculty_ID
-- Faculty_ID -> Faculty_Name
-- (Student_ID, Course_ID) -> Grade
--
-- Attribute closure calculation:
-- Start with {Student_ID, Course_ID}.
-- Student_ID adds Student_Name and Dept_ID; Dept_ID adds Dept_Name.
-- Course_ID adds Course_Name and Faculty_ID; Faculty_ID adds Faculty_Name.
-- The pair adds Grade. Therefore the closure contains every attribute.
-- Neither Student_ID nor Course_ID alone determines all attributes.
-- Candidate key = (Student_ID, Course_ID).
-- Superkeys = candidate key plus any additional attributes.
-- Partial dependencies: Student_ID -> Student_Name, Dept_ID;
-- Course_ID -> Course_Name, Faculty_ID.
-- Transitive dependencies: Student_ID -> Dept_ID -> Dept_Name;
-- Course_ID -> Faculty_ID -> Faculty_Name.

DROP DATABASE IF EXISTS fd_analyzer;
CREATE DATABASE fd_analyzer;
USE fd_analyzer;

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    dept_id INTEGER NOT NULL,
    dept_name VARCHAR(80) NOT NULL
);

CREATE TABLE Faculty (
    faculty_id INTEGER PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL
);

CREATE TABLE Course (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    faculty_id INTEGER NOT NULL REFERENCES Faculty(faculty_id)
);

CREATE TABLE Student_Course (
    student_id INTEGER REFERENCES Student(student_id),
    course_id VARCHAR(10) REFERENCES Course(course_id),
    grade VARCHAR(2) NOT NULL,
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO Student VALUES
(1,'Aarav Sharma',10,'Computer Science'),
(2,'Diya Patel',20,'Data Science');
INSERT INTO Faculty VALUES (301,'Dr. Rao'),(302,'Dr. Mehta');
INSERT INTO Course VALUES ('CS101','DBMS',301),('DS201','Data Science',302);
INSERT INTO Student_Course VALUES (1,'CS101','A'),(1,'DS201','B'),(2,'DS201','A');

-- Show the decomposed relation data and the composite key.
SELECT sc.student_id, s.student_name, s.dept_id, s.dept_name,
       sc.course_id, c.course_name, c.faculty_id, f.faculty_name, sc.grade
FROM Student_Course sc
JOIN Student s USING (student_id)
JOIN Course c USING (course_id)
JOIN Faculty f USING (faculty_id)
ORDER BY sc.student_id, sc.course_id;

-- The decomposition separates student, course and faculty facts,
-- reducing repetition while retaining the student-course grade relationship.
