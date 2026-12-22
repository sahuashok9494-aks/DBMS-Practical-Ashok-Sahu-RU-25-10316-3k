-- Unit Number: 2 | Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints
-- Platform: PostgreSQL

DROP DATABASE IF EXISTS examination_db;
CREATE DATABASE examination_db;
USE examination_db;

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Subject (
    subject_id INTEGER PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Exam (
    exam_id INTEGER PRIMARY KEY,
    subject_id INTEGER NOT NULL REFERENCES Subject(subject_id),
    exam_date DATE NOT NULL,
    total_marks INTEGER NOT NULL CHECK (total_marks > 0)
);

CREATE TABLE Question (
    question_id INTEGER PRIMARY KEY,
    exam_id INTEGER NOT NULL REFERENCES Exam(exam_id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    marks INTEGER NOT NULL CHECK (marks > 0)
);

CREATE TABLE Student_Response (
    student_id INTEGER NOT NULL REFERENCES Student(student_id),
    question_id INTEGER NOT NULL REFERENCES Question(question_id),
    response_text TEXT,
    marks_awarded DECIMAL(5,2) NOT NULL DEFAULT 0
        CHECK (marks_awarded >= 0),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO Student VALUES
(1, 'Aarav Sharma', 'aarav@example.edu'),
(2, 'Diya Patel', 'diya@example.edu');
INSERT INTO Subject VALUES (10, 'DBMS'), (20, 'Programming');
INSERT INTO Exam VALUES (100, 10, '2026-12-24', 100);
INSERT INTO Question VALUES
(1001, 100, 'Define a primary key.', 5),
(1002, 100, 'What is normalization?', 10);
INSERT INTO Student_Response VALUES
(1, 1001, 'A key that uniquely identifies each row.', 5),
(2, 1001, 'A unique identifier for a row.', 4);

-- Candidate key examples: Student.student_id and Student.email.
-- student_id is selected as the primary key; email remains an alternate candidate key.
-- Superkeys include student_id and (student_id, student_name).
-- Domain integrity: marks_awarded cannot be negative.
-- Entity integrity: primary key columns cannot be NULL.
-- Referential integrity: every response references an existing student and question.

-- Invalid cases (run separately after the valid script; each should fail):
-- INSERT INTO Student VALUES (1, 'Duplicate ID', 'duplicate@example.edu');
-- Fails because student_id is already used (entity/primary-key integrity).
-- INSERT INTO Student_Response VALUES (999, 1001, 'Unknown student', 2);
-- Fails because student_id 999 does not exist (referential integrity).
-- INSERT INTO Student_Response VALUES (1, 1002, 'Negative marks', -1);
-- Fails because CHECK constraint rejects negative marks.

SELECT s.student_name, q.question_text, r.response_text, r.marks_awarded
FROM Student_Response r
JOIN Student s ON s.student_id = r.student_id
JOIN Question q ON q.question_id = r.question_id
ORDER BY s.student_id, q.question_id;
