-- =====================================================================
-- Library Management System - database.sql
-- Run with:  mysql -u root -p < database.sql
-- WARNING: this script DROPS and re-creates the tables (fresh start).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS library_management
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE library_management;

-- Drop in reverse order of dependency (child tables first)
DROP TABLE IF EXISTS returned_books;
DROP TABLE IF EXISTS issued_books;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS admin;

-- ---------------------------------------------------------------------
-- 1. admin : login accounts (password stored as salted SHA-256 hash)
-- ---------------------------------------------------------------------
CREATE TABLE admin (
    admin_id       INT AUTO_INCREMENT PRIMARY KEY,
    username       VARCHAR(50)  NOT NULL UNIQUE,
    full_name      VARCHAR(100) NOT NULL,
    salt           VARCHAR(32)  NOT NULL,
    password_hash  CHAR(64)     NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. books
-- ---------------------------------------------------------------------
CREATE TABLE books (
    book_id            INT AUTO_INCREMENT PRIMARY KEY,
    title              VARCHAR(200) NOT NULL,
    author             VARCHAR(120) NOT NULL,
    isbn               VARCHAR(13)  NOT NULL UNIQUE,
    category           VARCHAR(60)  NOT NULL,
    publisher          VARCHAR(100) NOT NULL,
    publication_year   SMALLINT     NOT NULL,
    total_quantity     INT          NOT NULL,
    available_quantity INT          NOT NULL,
    added_on           TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. students
-- ---------------------------------------------------------------------
CREATE TABLE students (
    student_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name         VARCHAR(100) NOT NULL,
    email             VARCHAR(120) NOT NULL UNIQUE,
    mobile            VARCHAR(10)  NOT NULL,
    course            VARCHAR(80)  NOT NULL,
    registration_date DATE         NOT NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. issued_books : one row per issue (Foreign Keys -> students, books)
-- ---------------------------------------------------------------------
CREATE TABLE issued_books (
    issue_id    INT AUTO_INCREMENT PRIMARY KEY,
    student_id  INT  NOT NULL,
    book_id     INT  NOT NULL,
    issue_date  DATE NOT NULL,
    due_date    DATE NOT NULL,
    status      ENUM('Issued','Returned') NOT NULL DEFAULT 'Issued',
    CONSTRAINT fk_issue_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_issue_book    FOREIGN KEY (book_id)    REFERENCES books(book_id)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. returned_books : one row per return (UNIQUE issue_id = no duplicate returns)
-- ---------------------------------------------------------------------
CREATE TABLE returned_books (
    return_id    INT AUTO_INCREMENT PRIMARY KEY,
    issue_id     INT  NOT NULL UNIQUE,
    return_date  DATE NOT NULL,
    overdue_days INT  NOT NULL DEFAULT 0,
    fine_amount  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_return_issue FOREIGN KEY (issue_id) REFERENCES issued_books(issue_id)
) ENGINE=InnoDB;

-- =====================================================================
-- SAMPLE DATA
-- =====================================================================

-- Default login:  username = admin   password = admin123
-- Hash = SHA2(salt + password, 256)  (the Python code does the same thing)
INSERT INTO admin (username, full_name, salt, password_hash)
VALUES ('admin', 'Library Administrator', 'lms_salt_2024',
        SHA2(CONCAT('lms_salt_2024', 'admin123'), 256));

-- ISBNs below are sample values for practice
INSERT INTO books (title, author, isbn, category, publisher, publication_year, total_quantity, available_quantity) VALUES
('Python Crash Course',          'Eric Matthes',          '9781593279288', 'Programming',     'No Starch Press',   2019, 5, 4),
('Database System Concepts',     'Abraham Silberschatz',  '9780078022159', 'Database',        'McGraw-Hill',       2019, 4, 3),
('Introduction to Algorithms',   'Thomas H. Cormen',      '9780262046305', 'Computer Science','MIT Press',         2022, 3, 2),
('Clean Code',                   'Robert C. Martin',      '9780132350884', 'Programming',     'Prentice Hall',     2008, 4, 4),
('Wings of Fire',                'A.P.J. Abdul Kalam',    '9788173711466', 'Biography',       'Universities Press',1999, 6, 5),
('The Discovery of India',       'Jawaharlal Nehru',      '9780143031031', 'History',         'Penguin India',     2004, 3, 3),
('Learning SQL',                 'Alan Beaulieu',         '9781492057611', 'Database',        'O''Reilly',         2020, 4, 4),
('Computer Networks',            'Andrew S. Tanenbaum',   '9780132126953', 'Networking',      'Pearson',           2010, 3, 3),
('Operating System Concepts',    'Abraham Silberschatz',  '9781119800361', 'Computer Science','Wiley',             2021, 4, 4),
('Let Us C',                     'Yashavant Kanetkar',    '9789388511438', 'Programming',     'BPB Publications',  2019, 5, 5);

INSERT INTO students (full_name, email, mobile, course, registration_date) VALUES
('Aarav Sharma',  'aarav.sharma@example.com',  '9876543210', 'B.Tech Computer Science', DATE_SUB(CURDATE(), INTERVAL 120 DAY)),
('Priya Nair',    'priya.nair@example.com',    '9123456780', 'BCA',                     DATE_SUB(CURDATE(), INTERVAL 100 DAY)),
('Rohan Mehta',   'rohan.mehta@example.com',   '9988776655', 'B.Sc IT',                 DATE_SUB(CURDATE(), INTERVAL 90 DAY)),
('Sneha Patel',   'sneha.patel@example.com',   '9090909090', 'MCA',                     DATE_SUB(CURDATE(), INTERVAL 60 DAY)),
('Karthik Iyer',  'karthik.iyer@example.com',  '8765432109', 'B.Tech Electronics',      DATE_SUB(CURDATE(), INTERVAL 45 DAY)),
('Meera Reddy',   'meera.reddy@example.com',   '7012345678', 'BBA',                     DATE_SUB(CURDATE(), INTERVAL 30 DAY)),
('Vikram Singh',  'vikram.singh@example.com',  '9345678901', 'M.Sc Mathematics',        DATE_SUB(CURDATE(), INTERVAL 20 DAY)),
('Ananya Das',    'ananya.das@example.com',    '8899001122', 'B.Com',                   DATE_SUB(CURDATE(), INTERVAL 10 DAY));

-- Issues: #1 and #6 are OVERDUE, #2 and #4 are still on time, #3 and #5 were returned
INSERT INTO issued_books (student_id, book_id, issue_date, due_date, status) VALUES
(1, 1, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY),  'Issued'),
(2, 2, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  DATE_ADD(CURDATE(), INTERVAL 9 DAY),  'Issued'),
(3, 4, DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_SUB(CURDATE(), INTERVAL 16 DAY), 'Returned'),
(4, 3, DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL 2 DAY),  'Issued'),
(5, 7, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL 4 DAY),  'Returned'),
(1, 5, DATE_SUB(CURDATE(), INTERVAL 25 DAY), DATE_SUB(CURDATE(), INTERVAL 11 DAY), 'Issued');

INSERT INTO returned_books (issue_id, return_date, overdue_days, fine_amount) VALUES
(3, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 6, 30.00),
(5, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  0, 0.00);

-- =====================================================================
-- DEMO QUERIES (for students - run them one by one in MySQL Workbench)
-- =====================================================================

-- SELECT + WHERE + LIKE + ORDER BY
SELECT title, author FROM books WHERE title LIKE '%SQL%' OR author LIKE 'A%' ORDER BY title;

-- COUNT() + GROUP BY : titles per category
SELECT category, COUNT(*) AS titles FROM books GROUP BY category ORDER BY titles DESC;

-- SUM() : total fines collected
SELECT SUM(fine_amount) AS total_fines FROM returned_books;

-- JOIN : who currently holds which book, and is it overdue?
SELECT i.issue_id, s.full_name, b.title, i.due_date,
       GREATEST(DATEDIFF(CURDATE(), i.due_date), 0) AS overdue_days
FROM issued_books i
JOIN students s ON s.student_id = i.student_id
JOIN books b    ON b.book_id    = i.book_id
WHERE i.status = 'Issued'
ORDER BY overdue_days DESC;

-- UPDATE and DELETE examples (kept as comments so sample data stays intact)
-- UPDATE students SET course = 'MCA' WHERE student_id = 8;
-- DELETE FROM students WHERE student_id = 8;   -- works only if the student has no issue history
