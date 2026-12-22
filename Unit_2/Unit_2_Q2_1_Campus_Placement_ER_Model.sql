-- Unit Number: 2 | Question Number: 2.1
-- Practical Title: ER Model for a Campus Placement System
-- Platform: PostgreSQL

DROP DATABASE IF EXISTS placement_db;
CREATE DATABASE placement_db;
USE placement_db;

CREATE TABLE Department (
    dept_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    dept_id INTEGER NOT NULL REFERENCES Department(dept_id)
);

CREATE TABLE Company (
    company_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(120) NOT NULL UNIQUE,
    website VARCHAR(200)
);

CREATE TABLE Job (
    job_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES Company(company_id),
    job_title VARCHAR(100) NOT NULL,
    minimum_cgpa DECIMAL(3,2) CHECK (minimum_cgpa BETWEEN 0 AND 10),
    location VARCHAR(80)
);

-- Application resolves the many-to-many relationship between Student and Job.
CREATE TABLE Application (
    application_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES Student(student_id),
    job_id INTEGER NOT NULL REFERENCES Job(job_id),
    applied_on DATE NOT NULL DEFAULT CURRENT_DATE,
    application_status VARCHAR(20) NOT NULL DEFAULT 'Applied',
    UNIQUE (student_id, job_id)
);

CREATE TABLE Interview (
    interview_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES Application(application_id),
    interview_round SMALLINT NOT NULL CHECK (interview_round > 0),
    scheduled_at TIMESTAMP NOT NULL,
    result VARCHAR(20),
    UNIQUE (application_id, interview_round)
);

INSERT INTO Department (dept_name) VALUES ('Computer Science'), ('Data Science');
INSERT INTO Student VALUES
(1, 'Aarav Sharma', 'aarav@example.edu', 1),
(2, 'Diya Patel', 'diya@example.edu', 2);
INSERT INTO Company (company_name, website) VALUES
('TechNova', 'https://example.com'), ('DataWorks', 'https://example.org');
INSERT INTO Job (company_id, job_title, minimum_cgpa, location) VALUES
(1, 'Software Intern', 7.00, 'Remote'),
(2, 'Data Analyst Intern', 7.50, 'Indore');
INSERT INTO Application (student_id, job_id) VALUES (1,1), (1,2), (2,2);
INSERT INTO Interview (application_id, interview_round, scheduled_at, result)
VALUES (1,1,'2026-12-23 10:00','Pending'), (3,1,'2026-12-23 14:00','Pending');

-- Applications with student, department, company and job.
SELECT a.application_id, s.student_name, d.dept_name,
       c.company_name, j.job_title, a.application_status
FROM Application a
JOIN Student s ON s.student_id = a.student_id
JOIN Department d ON d.dept_id = s.dept_id
JOIN Job j ON j.job_id = a.job_id
JOIN Company c ON c.company_id = j.company_id
ORDER BY a.application_id;

-- ER notes:
-- Department 1:M Student; Company 1:M Job; Student M:N Job via Application.
-- Application 1:M Interview. Student email is unique; Job location is a simple attribute.
-- A derived attribute such as application_count can be calculated with COUNT().
