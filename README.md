
# README.md

# 📚 Library Management System – SQL Project
---

## 🧭 Table of Contents

* [📖 Overview](#-overview)
* [🧱 Database Schema](#-database-schema)
* [🧩 Table Creation Scripts](#-table-creation-scripts)
* [🧮 Tasks and Queries](#-tasks-and-queries)
* [📊 CTAS (Create Table As Select)](#-ctas-create-table-as-select)
* [📈 Data Analysis & Reports](#-data-analysis--reports)
* [⚙️ Advanced SQL Operations](#️-advanced-sql-operations)
* [💾 Stored Procedure](#-stored-procedure)
* [🧾 Summary](#-summary)
* [👨‍💻 Author](#-author)

---

## 📖 Overview

This project is a **complete SQL-based Library Management System** built using **PostgreSQL**.
It handles all core operations like:

* Managing **Books, Members, Employees, and Branches**
* Tracking **Book Issues and Returns**
* Generating **Reports and Summaries**
* Creating **Stored Procedures and CTAS Tables**
* Implementing **Fine Calculation and Overdue Detection**

---

## 🧱 Database Schema

### 📦 Tables

| Table Name      | Description                                |
| --------------- | ------------------------------------------ |
| `branch`        | Stores library branch details              |
| `employees`     | Stores employee details                    |
| `members`       | Stores library members                     |
| `books`         | Contains book information and availability |
| `issued_status` | Tracks book issuance                       |
| `return_status` | Tracks book returns                        |

---

## 🧩 Table Creation Scripts

```sql
CREATE TABLE branch (
    branch_id VARCHAR(10) PRIMARY KEY,
    manager_id VARCHAR(10),
    branch_address VARCHAR(30),
    contact_no VARCHAR(15)
);

CREATE TABLE employees (
    emp_id VARCHAR(10) PRIMARY KEY,
    emp_name VARCHAR(30),
    position VARCHAR(30),
    salary DECIMAL(10,2),
    branch_id VARCHAR(10),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE members (
    member_id VARCHAR(10) PRIMARY KEY,
    member_name VARCHAR(30),
    member_address VARCHAR(30),
    reg_date DATE
);

CREATE TABLE books (
    isbn VARCHAR(50) PRIMARY KEY,
    book_title VARCHAR(80),
    category VARCHAR(30),
    rental_price DECIMAL(10,2),
    status VARCHAR(10),
    author VARCHAR(30),
    publisher VARCHAR(30)
);

CREATE TABLE issued_status (
    issued_id VARCHAR(10) PRIMARY KEY,
    issued_member_id VARCHAR(30),
    issued_book_name VARCHAR(80),
    issued_date DATE,
    issued_book_isbn VARCHAR(50),
    issued_emp_id VARCHAR(10),
    FOREIGN KEY (issued_member_id) REFERENCES members(member_id),
    FOREIGN KEY (issued_emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (issued_book_isbn) REFERENCES books(isbn)
);

CREATE TABLE return_status (
    return_id VARCHAR(10) PRIMARY KEY,
    issued_id VARCHAR(30),
    return_book_name VARCHAR(80),
    return_date DATE,
    return_book_isbn VARCHAR(50),
    FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);
```

---

## 🧮 Tasks and Queries

### Task 1️⃣ – Create a New Book Record

```sql
INSERT INTO books (isbn, book_title, category, rental_price, status, author, publisher)
VALUES ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
```

### Task 2️⃣ – Update Member Address

```sql
UPDATE members
SET member_address = '145 Belgium'
WHERE member_id = 'C118';
```

### Task 3️⃣ – Delete a Record from Issued Status

```sql
DELETE FROM issued_status WHERE issued_id = 'IS104';
```

### Task 4️⃣ – Retrieve All Books Issued by an Employee

```sql
SELECT * FROM issued_status WHERE issued_emp_id = 'E101';
```

### Task 5️⃣ – List Members Who Have Issued More Than One Book

```sql
SELECT issued_emp_id, COUNT(*) AS total_book
FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(*) > 1
ORDER BY 1;
```

---

## 📊 CTAS (Create Table As Select)

### Task 6️⃣ – Create Summary Table

```sql
CREATE TABLE summary AS
SELECT issued_id, issued_book_name, COUNT(*) AS total_book_issued
FROM issued_status
GROUP BY issued_id, issued_book_name;
```

---

## 📈 Data Analysis & Reports

### Task 7️⃣ – Retrieve All Books in a Specific Category

```sql
SELECT * FROM books WHERE category = 'Classic';
```

### Task 8️⃣ – Total Rental Income by Category

```sql
SELECT category, SUM(rental_price) AS Total_Rental_Income
FROM books
GROUP BY category;
```

### Task 9️⃣ – Members Registered in Last 180 Days

```sql
SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';
```

### Task 🔟 – Employees with Manager & Branch Details

```sql
SELECT b.*, e.emp_name, m.emp_name AS manager_name, e.position, e.salary
FROM branch b
JOIN employee e ON b.branch_id = e.branch_id
JOIN employee m ON b.manager_id = m.emp_id;
```

---

## ⚙️ Advanced SQL Operations

### Task 13 – Identify Members with Overdue Books

```sql
SELECT m.member_id, m.member_name, b.book_title, i.issued_date,
CURRENT_DATE - issued_date AS overday
FROM issued_status i
JOIN books b ON i.issued_book_isbn = b.isbn
JOIN members m ON i.issued_member_id = m.member_id
LEFT JOIN return_status r ON i.issued_id = r.issued_id
WHERE r.return_date IS NULL AND CURRENT_DATE - issued_date > 30
ORDER BY overday;
```

### Task 14 – Auto Update Book Status on Return

```sql
UPDATE books
SET status = 'YES'
WHERE isbn IN (SELECT return_book_isbn FROM return_status);
```

### Task 15 – Branch Performance Report

```sql
CREATE TABLE branch_performance AS
SELECT b.branch_id, b.manager_id, COUNT(i.issued_id) AS total_issue_cnt,
COUNT(rs.return_id) AS total_return_cnt, SUM(bk.rental_price) AS total_revenue
FROM issued_status i
JOIN books bk ON bk.isbn = i.issued_book_isbn
JOIN employee e ON e.emp_id = i.issued_emp_id
JOIN branch b ON b.branch_id = e.branch_id
LEFT JOIN return_status rs ON i.issued_id = rs.issued_id
GROUP BY b.branch_id, b.manager_id
ORDER BY b.branch_id;
```

### Task 16 – CTAS: Active Members

```sql
CREATE TABLE active_member AS
SELECT * FROM members 
WHERE member_id IN (
  SELECT DISTINCT issued_member_id 
  FROM issued_status
  WHERE issued_date >= CURRENT_DATE - INTERVAL '6 month'
);
```

### Task 17 – Employees with Most Book Issues

```sql
SELECT e.emp_name, b.*, COUNT(ist.issued_id) AS total_issued_book
FROM employee e
JOIN issued_status ist ON e.emp_id = ist.issued_emp_id
JOIN branch b ON b.branch_id = e.branch_id
GROUP BY e.emp_name, b.branch_id;
```

### Task 18 – Members Issuing High-Risk (Damaged) Books

```sql
SELECT m.member_name, b.book_title, rs.book_quality, COUNT(ist.issued_id)
FROM issued_status ist
JOIN books b ON b.isbn = ist.issued_book_isbn
JOIN members m ON m.member_id = ist.issued_member_id
LEFT JOIN return_status rs ON rs.issued_id = ist.issued_id
WHERE rs.book_quality = 'Damaged'
GROUP BY m.member_name, b.book_title, rs.book_quality
HAVING COUNT(ist.issued_id) > 2;
```

### Task 20 – CTAS: Overdue Books & Fines Calculation

```sql
CREATE TABLE overday AS
SELECT 
    m.member_id,
    m.member_name,
    COUNT(i.issued_id) AS total_overdue_books,
    SUM(CURRENT_DATE - i.issued_date) AS total_overdue_days,
    SUM((CURRENT_DATE - i.issued_date - 30) * 0.50) AS total_fines
FROM issued_status i
JOIN members m ON i.issued_member_id = m.member_id
LEFT JOIN return_status r ON i.issued_id = r.issued_id
WHERE r.return_date IS NULL AND CURRENT_DATE - i.issued_date > 30
GROUP BY m.member_id, m.member_name
ORDER BY total_fines DESC;
```

---

## 💾 Stored Procedure

### Task 19 – Procedure to Update Book Status on Return

```sql
CREATE OR REPLACE PROCEDURE add_return_records(
    p_return_id VARCHAR(10),
    p_issued_id VARCHAR(10),
    p_book_quality VARCHAR(10)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(100);
BEGIN
    INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
    VALUES (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    SELECT issued_book_isbn, issued_book_name
    INTO v_isbn, v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
END;
$$;
```

---

## 🧾 Summary

✅ Complete **Library Management Database**
✅ Includes **CRUD + Analytical Queries**
✅ Implements **Stored Procedures & CTAS**
✅ Calculates **Fines & Overdue Days**
✅ Generates **Branch & Employee Reports**
✅ Ready for **Educational or Portfolio Use**

---

## 👨‍💻 Author

**Developed by:** Deepali Rai
**Database:** PostgreSQL
**Language:** SQL
**Project Type:** Educational / Portfolio


