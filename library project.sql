
-- Library System Management SQL Project

-- CREATE DATABASE library;

-- Create table "Branch"
DROP TABLE IF EXISTS branch;
CREATE TABLE branch
(
	branch_id VARCHAR(10) PRIMARY KEY,
	manager_id VARCHAR(10),
	branch_address VARCHAR(30),
	contact_no VARCHAR(15)
);


-- Create table "Employee"
DROP TABLE IF EXISTS employees;
CREATE TABLE employees
(
	emp_id VARCHAR(10) PRIMARY KEY,
	emp_name VARCHAR(30),
	position VARCHAR(30),
	salary DECIMAL(10,2),
	branch_id VARCHAR(10),
	FOREIGN KEY (branch_id) REFERENCES  branch(branch_id)
);
-- Create table "Members"
DROP TABLE IF EXISTS members;
CREATE TABLE members
(
	member_id VARCHAR(10) PRIMARY KEY,
	member_name VARCHAR(30),
	member_address VARCHAR(30),
	reg_date DATE
);
-- Create table "Books"
DROP TABLE IF EXISTS books;
CREATE TABLE books
(
	isbn VARCHAR(50) PRIMARY KEY,
	book_title VARCHAR(80),
	category VARCHAR(30),
	rental_price DECIMAL(10,2),
	status VARCHAR(10),
	author VARCHAR(30),
	publisher VARCHAR(30)
);
-- Create table "IssueStatus"
DROP TABLE IF EXISTS issued_status;
CREATE TABLE issued_status
(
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
-- Create table "ReturnStatus"
DROP TABLE IF EXISTS return_status;
CREATE TABLE return_status
(
	return_id VARCHAR(10) PRIMARY KEY,
	issued_id VARCHAR(30),
	return_book_name VARCHAR(80),
	return_date DATE,
	return_book_isbn VARCHAR(50),
	FOREIGN KEY (return_book_isbn) REFERENCES books(isbn)
);

SELECT * FROM books;
SELECT * FROM branch;
SELECT * FROM employee;
SELECT * FROM members;
SELECT * FROM return_status;
SELECT * FROM issued_status;
-- Project TASK


-- ### 2. CRUD Operations


-- Task 1. Create a New Book Record
-- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

-- Task 2: Update an Existing Member's Address


-- Task 3: Delete a Record from the Issued Status Table
-- Objective: Delete the record with issued_id = 'IS104' from the issued_status table.

-- Task 4: Retrieve All Books Issued by a Specific Employee
-- Objective: Select all books issued by the employee with emp_id = 'E101'.


-- Task 5: List Members Who Have Issued More Than One Book
-- Objective: Use GROUP BY to find members who have issued more than one book.


-- ### 3. CTAS (Create Table As Select)

-- Task 6: Create Summary Tables**: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt


-- ### 4. Data Analysis & Findings

-- Task 7. **Retrieve All Books in a Specific Category:


-- Task 8: Find Total Rental Income by Category:


-- Task 9. **List Members Who Registered in the Last 180 Days**:

-- Task 10: List Employees with Their Branch Manager's Name and their branch details**:


-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold

-- Task 12: Retrieve the List of Books Not Yet Returned

    
/*
### Advanced SQL Operations

Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's name, book title, issue date, and days overdue.


Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to "available" when they are returned (based on entries in the return_status table).



Task 15: Branch Performance Report
Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.


Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 6 months.



Task 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.


Task 18: Identify Members Issuing High-Risk Books
Write a query to identify members who have issued books more than twice with the status "damaged" in the books table. Display the member name, book title, and the number of times they've issued damaged books.    


Task 19: Stored Procedure
Objective: Create a stored procedure to manage the status of books in a library system.
    Description: Write a stored procedure that updates the status of a book based on its issuance or return. Specifically:
    If a book is issued, the status should change to 'no'.
    If a book is returned, the status should change to 'yes'.

Task 20: Create Table As Select (CTAS)
Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.

Description: Write a CTAS query to create a new table that lists each member and the books they have issued but not returned within 30 days. The table should include:
    The number of overdue books.
    The total fines, with each day's fine calculated at $0.50.
    The number of books issued by each member.
    The resulting table should show:
    Member ID
    Number of overdue books
    Total fines
*/


---- Answer of all the task are given below from 1 To 10:

-- Task 1. Create a New Book Record
-- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
INSERT INTO books(isbn,book_title,category,rental_price,status,author,publisher)
VALUES
('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');
-- Task 2: Update an Existing Member's Address
UPDATE members
SET member_address = '145 Belgium'
WHERE member_id = 'C118'
;
SELECT * FROM members;
-- Task 3: Delete a Record from the Issued Status Table
-- Objective: Delete the record with issued_id = 'IS104' from the issued_status table.
DELETE  FROM issued_status
WHERE issued_id = 'IS104';
-- Task 4: Retrieve All Books Issued by a Specific Employee
-- Objective: Select all books issued by the employee with emp_id = 'E101'.
SELECT * FROM issued_status
WHERE issued_emp_id = 'E101';
-- Task 5: List Members Who Have Issued More Than One Book
-- Objective: Use GROUP BY to find members who have issued more than one book.
SELECT issued_emp_id,COUNT(*) AS total_book FROM issued_status
GROUP BY issued_emp_id
HAVING COUNT(*)>1
ORDER BY 1;
-- ### 3. CTAS (Create Table As Select)

-- Task 6: Create Summary Tables**: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt
CREATE TABLE summary AS
SELECT issued_id,issued_book_name, COUNT(*) AS total_book_issued
FROM issued_status GROUP BY issued_id,issued_book_name;
SELECT * FROM summary;

--- ALTERNATIVE METHOD USING JOIN FUNCTIONS
CREATE TABLE summary_query AS
SELECT b.isbn ,b.book_title ,COUNT(i.issued_id) AS total_cnt
FROM books b
JOIN issued_status i
ON b.isbn = i.issued_book_isbn
GROUP BY b.isbn ,b.book_title
ORDER BY b.isbn;
DROP TABLE summary_query;
SELECT * FROM summary_query;
-- ### 4. Data Analysis & Findings

-- Task 7. **Retrieve All Books in a Specific Category:
SELECT * FROM books WHERE category = 'Classic';
-- Task 8: Find Total  Income by Category:
SELECT category ,SUM(rental_price)AS Total_Rental_Income
FROM books GROUP BY category;
-- now we calculate the total_income of issued book book only
SELECT b.category , COUNT(*) AS total_cnt,SUM(b.rental_price) AS total_price
FROM books b
JOIN
issued_status i
ON b.isbn = i.issued_book_isbn
GROUP BY b.category;
-- Task 9. **List Members Who Registered in the Last 180 Days**:
SELECT * FROM members
WHERE (CURRENT_DATE - reg_date) >=180;
--- or another method 
SELECT * FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';
-- Task 10: List Employees with Their Branch Manager's Name and their branch details**:
SELECT b.* ,e.emp_id,e.emp_name AS emp_name,m.emp_name AS manager_name,
e.position,
e.salary
FROM branch b
JOIN employee e
ON b.branch_id = e.branch_id
JOIN employee m
ON b.manager_id = m.emp_id;

-- Task 11. Create a Table of Books with Rental Price Above a Certain Threshold
CREATE TABLE book_price AS 
SELECT * FROM books WHERE rental_price>5;
SELECT * FROM book_price;
-- Task 12: Retrieve the List of Books Not Yet Returned
SELECT * FROM issued_status i
LEFT JOIN return_status r
ON i.issued_id = r.issued_id
WHERE r.return_id IS NULL;
---- Same as above method ----
SELECT * FROM issued_status as ist
LEFT JOIN
return_status as rs
ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL;

--### Advanced SQL Operations

---Task 13: Identify Members with Overdue Books
----Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's name, book title, issue date, and days overdue.
-- memebers== book == issued_status == return_status
SELECT * FROM members;
SELECT * FROM issued_status;

------
SELECT m.member_id,m.member_name, b.book_title,i.issued_date, 
CURRENT_DATE - issued_date AS overday
FROM 
issued_status i
JOIN books b
ON i.issued_book_isbn = b.isbn
JOIN members m
ON i.issued_member_id = m.member_id
LEFT JOIN return_status r
ON i.issued_id = r.issued_id
WHERE return_date IS NULL
AND CURRENT_DATE - issued_date>30
ORDER BY overday;
---Task 14: Update Book Status on Return
---Write a query to update the status of books in the books table to "available" when they are returned (based on entries in the return_status table).
---- MANUALLY UPDATE METHOD
SELECT * FROM issued_status
WHERE issued_book_isbn ='978-0-451-52994-2';
SELECT * FROM books
WHERE isbn ='978-0-451-52994-2';

UPDATE books
SET status = 'No'
WHERE isbn ='978-0-451-52994-2'
SELECT * FROM books
WHERE isbn ='978-0-451-52994-2';

SELECT * FROM return_status
WHERE return_book_isbn ='978-0-451-52994-2';

INSERT INTO return_status(return_id,issued_id,return_date,return_book_isbn,book_quality)
VALUES
('RS145','IS130',CURRENT_DATE,'978-0-451-52994-2','GOOD');

UPDATE books
SET status = 'YES'
WHERE isbn ='978-0-451-52994-2'
SELECT * FROM books
WHERE isbn ='978-0-451-52994-2';

---- LETS CREATE THE METHOD WHICH CAN BE USED AS AUTO UPDATE 
CREATE OR REPLACE PROCEDURE add_return_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10), p_book_quality VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(100);
    
BEGIN
    -- all your logic and code
    -- inserting into returns based on users input
    INSERT INTO return_status(return_id, issued_id, return_date, book_quality)
    VALUES
    (p_return_id, p_issued_id, CURRENT_DATE, p_book_quality);

    SELECT 
        issued_book_isbn,
        issued_book_name
        INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
    
END;
$$


-- Testing FUNCTION add_return_records

issued_id = IS135
ISBN = WHERE isbn = '978-0-307-58837-1'

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';

SELECT * FROM return_status
WHERE issued_id = 'IS135';

-- calling function 
CALL add_return_records('RS138', 'IS135', 'Good');


--- Testing the function

SELECT * FROM issued_status
WHERE issued_book_isbn ='978-0-307-58837-1';
SELECT * FROM books
WHERE isbn ='978-0-307-58837-1';
SELECT * FROM return_status

WHERE issued_id = 'IS135'
--- calling function

CALL add_return_records('RS152','IS135','GOOD');
-- calling function 
CALL add_return_records('RS148', 'IS140', 'Good');

/*
Task 15: Branch Performance Report
Create a query that generates a performance report for each branch,
showing the number of books issued, the number of books returned, and 
the total revenue generated from book rentals.

*/
CREATE TABLE branch_performance AS
SELECT * FROM branch;
SELECT* FROM books;
SELECT * FROM employee;
SELECT * FROM issued_status;
SELECT * FROM return_status;

CREATE TABLE branch_performance AS
SELECT b.branch_id, b.manager_id ,COUNT(i.issued_id) AS total_issue_cnt,
COUNT(rs.return_id) AS total_return_cnt,
SUM(bk.rental_price) AS total_revenue
FROM issued_status i
JOIN books bk
ON bk.isbn = i.issued_book_isbn
JOIN employee e
ON e.emp_id = i.issued_emp_id
JOIN branch b
ON b.branch_id = e.branch_id
LEFT JOIN return_status rs
ON i.issued_id = rs.issued_id
GROUP BY 1,2
ORDER BY 1;

SELECT * FROM branch_performance;

/*Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to 
create a new table active_members containing members 
who have issued at least one book in the last 6 months.*
*/
CREATE TABLE active_member AS
SELECT * FROM members 
WHERE member_id IN (SELECT DISTINCT(issued_member_id) FROM issued_status
WHERE issued_date>= CURRENT_DATE - INTERVAL '6 month');
SELECT * FROM active_member;

/*Task 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues.
Display the employee name, number of books processed, and their branch.
*/
SELECT e.emp_name, b.*,
count(ist.issued_id) AS total_issued_book
FROM employee e
JOIN issued_status ist
ON e.emp_id = ist.issued_emp_id
JOIN branch b
ON b.branch_id = e.branch_id
GROUP BY 1,2;

/*
Task 19: Stored Procedure
Objective: Create a stored procedure to manage the status of books in a library
system.Description: 
Write a stored procedure that updates the status of a book based 
on its issuance or return. Specifically:
    If a book is issued, the status should change to 'no'.
    If a book is returned, the status should change to 'yes'.
*/
SELECT * FROM books;
SELECT * FROM issued_status
DELETE FROM issued_status
WHERE issued_id ='IS156';

CALL add_book_store('IS155', '978-0-14-118776-1', 'C108', 'E104');
CALL add_book_store('IS156', '978-0-375-41398-8', 'C108', 'E104');


SELECT * FROM books
WHERE isbn = '978-0-14-118776-1'

/*Task 18: Identify Members Issuing High-Risk Books
Write a query to identify members who have issued books more than twice with 
the status "damaged" in the books table.
Display the member name, book title, and the number of times 
they've issued damaged books.    

*/
SELECT m.member_name, b.book_title ,rs.book_quality ,COUNT(ist.issued_id)
FROM issued_status ist
JOIN books b
ON b.isbn = ist.issued_book_isbn
JOIN members m
ON m.member_id = ist.issued_member_id
LEFT JOIN return_status rs
ON rs.issued_id = ist.issued_id
WHERE rs.book_quality = 'Damaged'
GROUP BY m.member_name, b.book_title,rs.book_quality
HAVING COUNT(ist.issued_id) > 2
;

/*Task 20: Create Table As Select (CTAS)
Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.

Description: Write a CTAS query to create a new table that lists each member and the books they have issued but not returned within 30 days. The table should include:
    The number of overdue books.
    The total fines, with each day's fine calculated at $0.50.
    The number of books issued by each member.
    The resulting table should show:
    Member ID
    Number of overdue books
    Total fines
*/
CREATE TABLE overday AS
SELECT 
    m.member_id,
    m.member_name,
    COUNT(i.issued_id) AS total_overdue_books,
    SUM(CURRENT_DATE - i.issued_date) AS total_overdue_days,
    SUM((CURRENT_DATE - i.issued_date-30) * 0.50) AS total_fines
FROM issued_status i
JOIN members m
    ON i.issued_member_id = m.member_id
LEFT JOIN return_status r
    ON i.issued_id = r.issued_id
WHERE r.return_date IS NULL
  AND CURRENT_DATE - i.issued_date > 30
GROUP BY m.member_id, m.member_name
ORDER BY total_fines DESC;
SELECT * FROM overday;

