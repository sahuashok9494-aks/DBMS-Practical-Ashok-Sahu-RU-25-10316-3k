# DBMS Practical Assignment — MySQL

**Database Platform:** MySQL 8.0+

This repository contains **10 DBMS practicals: exactly 2 practicals from each of the 5 units**, following the supplied *DBMS Practical Assignment List and GitHub Guidelines*.

## Practicals Included

| Unit | Practical 1 | Practical 2 |
|---|---|---|
| Unit 1 — Introduction to Databases & Database Environment | Q1.1 University Database Blueprint | Q1.2 Relational Database Design for a Clinic |
| Unit 2 — ER Model & Relational Model | Q2.1 ER Model for a Campus Placement System | Q2.2 Relational Model, Keys & Integrity Constraints |
| Unit 3 — SQL Programming | Q3.1 Academic Records: DDL, DML & Constraints | Q3.2 Retail Analytics Using Joins, Subqueries & Aggregates |
| Unit 4 — Normalization & Transactions | Q4.1 Functional Dependency & Candidate-Key Analyzer | Q4.2 Normalization Case Study: 1NF to BCNF |
| Unit 5 — Database Programming, Security & Modern Applications | Q5.1 MySQL stored routines Stored Procedure & Function Toolkit | Q5.2 Automated Audit Trail Using Triggers |

## Repository Structure

```text
├── README.md
├── Unit_1/
│   ├── Unit_1_Q1_1_University_Database_Blueprint.sql
│   └── Unit_1_Q1_2_Clinic_Database_Design.sql
├── Unit_2/
│   ├── Unit_2_Q2_1_Campus_Placement_ER_Model.sql
│   └── Unit_2_Q2_2_Online_Examination_Relational_Model.sql
├── Unit_3/
│   ├── Unit_3_Q3_1_Academic_Records_DDL_DML.sql
│   └── Unit_3_Q3_2_Retail_Analytics_Joins_Subqueries.sql
├── Unit_4/
│   ├── Unit_4_Q4_1_Functional_Dependencies_Candidate_Keys.sql
│   └── Unit_4_Q4_2_Normalization_1NF_to_3NF.sql
└── Unit_5/
    ├── Unit_5_Q5_1_PLpgSQL_Payroll_Function_Procedure.sql
    └── Unit_5_Q5_2_Product_Audit_Trigger_Security.sql
```

## Requirements

- MySQL 8.0+ (MySQL 14+ should also work for the SQL features used).
- MySQL Workbench 8.0+ or MySQL command-line client.
- A database where you have permission to create schemas and tables.

## How to Run

1. Install MySQL Server 8.0+ and open MySQL Workbench.
2. Connect to your local MySQL Server. Each script creates and selects its own database.
3. In MySQL Workbench, use **File → Open SQL Script**, select a `.sql` file, then click the lightning-bolt Execute button.

4. Execute each file independently. Scripts create their own database and may drop that same schema at the beginning to make reruns repeatable.
5. Review the SELECT query outputs. For the invalid-constraint examples, remove the comment marker and execute the statements separately to observe the expected errors.

## Before Submission

- Update the Student Name and Roll Number fields in this README.
- Upload this folder structure to your repository.
- Run all 10 SQL scripts in MySQL and capture screenshots or text outputs for important queries, constraints, stored procedures and trigger audit records.
- Add your execution screenshots/output files in suitable `outputs/` folders if required by your instructor.
- Confirm that the repository contains exactly 2 attempted practicals per unit.

## Notes

- Sample names, emails, dates and business records are fictional demonstration data.
- Q4.1 and Q4.2 include the functional-dependency assumptions and normalization reasoning in SQL comments, as these are design/theory practicals as well as implementation exercises.
- Q5.2 role creation and GRANT/REVOKE examples are commented because role administration generally requires database-owner privileges. Uncomment and run them only in a practice database where you have permission.
- Q5.2 demonstrates UPDATE and DELETE audit events. INSERT auditing was not required by the supplied problem statement.
- Always review the output and adapt sample data or formatting to your instructor's expectations.


## MySQL Workbench Notes

- These scripts have been adapted for **MySQL 8.0+** and are intended to be opened in MySQL Workbench.
- Run one file at a time. The scripts begin by dropping and recreating their own practice database, so any existing database with the same name will be deleted.
- For Unit 5 stored functions/procedures and triggers, the scripts use `DELIMITER` blocks. Execute the complete script, not only a selected fragment.
- MySQL Workbench may show a safe-update warning if you later add UPDATE/DELETE statements without a key condition. The supplied statements use key conditions.
- Q5.2 role commands are comments and should be run only by an account with permission to manage roles.
