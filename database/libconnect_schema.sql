CREATE DATABASE IF NOT EXISTS libconnect_db;
USE libconnect_db;

DROP TABLE IF EXISTS loan_records;
DROP TABLE IF EXISTS book_catalog;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS accounts;

-- accounts: every login (admin or student). role decides what they can see.
CREATE TABLE accounts (
    account_id    INT AUTO_INCREMENT PRIMARY KEY,
    student_id    VARCHAR(20) UNIQUE,                 -- e.g. STU001 (NULL for admin)
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,              -- hashed with Werkzeug
    role          ENUM('admin','student') NOT NULL DEFAULT 'student',
    course        VARCHAR(100),
    phone         VARCHAR(20),
    status        ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    joined_on     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- subjects: the book categories (Programming, Networking, ...)
CREATE TABLE subjects (
    subject_id   INT AUTO_INCREMENT PRIMARY KEY,
    subject_name VARCHAR(100) NOT NULL UNIQUE
);

-- book_catalog: the physical books. eBooks are only an external link.
CREATE TABLE book_catalog (
    catalog_id       INT AUTO_INCREMENT PRIMARY KEY,
    title            VARCHAR(150) NOT NULL,
    author           VARCHAR(150) NOT NULL,
    isbn             VARCHAR(20) UNIQUE,
    publisher        VARCHAR(100),
    publish_year     INT,
    subject_id       INT,
    total_copies     INT NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    available_copies INT NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    cover_image      VARCHAR(255),
    ebook_available  BOOLEAN NOT NULL DEFAULT FALSE,
    ebook_link       VARCHAR(255),
    added_on         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE SET NULL
);

-- loan_records: one row every time a student borrows a book.
-- return_date stays NULL until the book is returned.
CREATE TABLE loan_records (
    loan_id     INT AUTO_INCREMENT PRIMARY KEY,
    account_id  INT NOT NULL,
    catalog_id  INT NOT NULL,
    borrow_date DATE NOT NULL,
    due_date    DATE NOT NULL,
    return_date DATE,
    loan_status ENUM('Borrowed','Returned','Overdue') NOT NULL DEFAULT 'Borrowed',
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE,
    FOREIGN KEY (catalog_id) REFERENCES book_catalog(catalog_id) ON DELETE CASCADE
);

-- ---------------- sample data ----------------
INSERT INTO subjects (subject_id, subject_name) VALUES
(1,'Programming'),(2,'Networking'),(3,'Database'),(4,'Web Dev'),(5,'Artificial Intelligence');

INSERT INTO accounts (account_id, student_id, full_name, email, password_hash, role, course, phone, status) VALUES
(1,NULL,'Library Admin','admin@libconnect.com','pbkdf2:sha256:1000000$7cpesuNwtcQlg92j$a9adab07e404c9301ef69236e5930e58f2833fa2fe25ab7f2a138c250872dc39','admin',NULL,'021 000 0000','Active'),
(2,'STU001','Ali Khan','ali.khan@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Information Technology','021 123 4567','Active'),
(3,'STU002','Sara Ahmed','sara.ahmed@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Computer Science','021 123 4568','Active'),
(4,'STU003','Usman Raza','usman.raza@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Software Development','021 123 4569','Active'),
(5,'STU004','Priya Patel','priya.patel@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Information Technology','021 123 4570','Active'),
(6,'STU005','John Doe','john.doe@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Networking','021 123 4571','Inactive'),
(7,'STU006','Hana Takahashi','hana.takahashi@email.com','pbkdf2:sha256:1000000$0BDcqixY2yBP5xu1$4d9aa3061d0f4a03ee1036c7ef0cced9b6d10949ddfc9103c156c78739316a18','student','Computer Science','021 123 4572','Active');

INSERT INTO book_catalog (catalog_id, title, author, isbn, publisher, publish_year, subject_id, total_copies, available_copies, ebook_available, ebook_link) VALUES
(1,'Python Crash Course','Eric Matthes','9780000000001','No Starch Press',2019,1,5,5,FALSE,NULL),
(2,'Learning Python','Mark Lutz','9780000000002','O''Reilly Media',2013,1,3,3,FALSE,NULL),
(3,'Clean Code','Robert C. Martin','9780000000003','Prentice Hall',2008,1,4,4,FALSE,NULL),
(4,'The Pragmatic Programmer','Andrew Hunt and David Thomas','9780000000004','Addison-Wesley',2019,1,3,3,FALSE,NULL),
(5,'Automate the Boring Stuff with Python','Al Sweigart','9780000000005','No Starch Press',2019,1,4,4,TRUE,'https://automatetheboringstuff.com/'),
(6,'Think Python','Allen B. Downey','9780000000006','O''Reilly Media',2015,1,3,3,TRUE,'https://allendowney.github.io/ThinkPython/'),
(7,'Computer Networking: A Top-Down Approach','James Kurose and Keith Ross','9780000000007','Pearson',2021,2,4,4,FALSE,NULL),
(8,'Computer Networks','Andrew S. Tanenbaum','9780000000008','Pearson',2010,2,3,3,FALSE,NULL),
(9,'Data Communications and Networking','Behrouz A. Forouzan','9780000000009','McGraw-Hill',2012,2,3,3,FALSE,NULL),
(10,'CCNA 200-301 Official Cert Guide','Wendell Odom','9780000000010','Cisco Press',2019,2,2,2,FALSE,NULL),
(11,'Database System Concepts','Abraham Silberschatz et al.','9780000000011','McGraw-Hill',2019,3,4,4,FALSE,NULL),
(12,'Fundamentals of Database Systems','Ramez Elmasri and Shamkant Navathe','9780000000012','Pearson',2016,3,3,3,FALSE,NULL),
(13,'Learning SQL','Alan Beaulieu','9780000000013','O''Reilly Media',2020,3,4,4,FALSE,NULL),
(14,'SQL Cookbook','Anthony Molinaro','9780000000014','O''Reilly Media',2020,3,2,2,FALSE,NULL),
(15,'Designing Data-Intensive Applications','Martin Kleppmann','9780000000015','O''Reilly Media',2017,3,3,3,FALSE,NULL),
(16,'HTML and CSS: Design and Build Websites','Jon Duckett','9780000000016','Wiley',2011,4,4,4,FALSE,NULL),
(17,'Eloquent JavaScript','Marijn Haverbeke','9780000000017','No Starch Press',2018,4,3,3,TRUE,'https://eloquentjavascript.net/'),
(18,'JavaScript: The Good Parts','Douglas Crockford','9780000000018','O''Reilly Media',2008,4,2,2,FALSE,NULL),
(19,'Flask Web Development','Miguel Grinberg','9780000000019','O''Reilly Media',2018,4,3,3,FALSE,NULL),
(20,'Python for Data Analysis','Wes McKinney','9780000000020','O''Reilly Media',2022,5,3,3,FALSE,NULL),
(21,'Artificial Intelligence: A Modern Approach','Stuart Russell and Peter Norvig','9780000000021','Pearson',2020,5,3,3,FALSE,NULL),
(22,'Hands-On Machine Learning','Aurelien Geron','9780000000022','O''Reilly Media',2022,5,3,3,FALSE,NULL),
(23,'Deep Learning','Ian Goodfellow et al.','9780000000023','MIT Press',2016,5,2,2,FALSE,NULL),
(24,'Introduction to Algorithms','Thomas H. Cormen et al.','9780000000024','MIT Press',2022,1,3,3,FALSE,NULL);

-- sample borrowing history (dates are relative to today so overdue/due-soon always show)
INSERT INTO loan_records (account_id, catalog_id, borrow_date, due_date, return_date, loan_status) VALUES
(2, 1,  CURDATE() - INTERVAL 30 DAY, CURDATE() - INTERVAL 16 DAY, CURDATE() - INTERVAL 20 DAY, 'Returned'),
(2, 3,  CURDATE() - INTERVAL 5 DAY,  CURDATE() + INTERVAL 9 DAY,  NULL, 'Borrowed'),
(2, 11, CURDATE() - INTERVAL 20 DAY, CURDATE() - INTERVAL 6 DAY,  NULL, 'Overdue'),
(3, 7,  CURDATE() - INTERVAL 3 DAY,  CURDATE() + INTERVAL 11 DAY, NULL, 'Borrowed'),
(3, 2,  CURDATE() - INTERVAL 40 DAY, CURDATE() - INTERVAL 26 DAY, CURDATE() - INTERVAL 30 DAY, 'Returned'),
(4, 12, CURDATE() - INTERVAL 12 DAY, CURDATE() + INTERVAL 2 DAY,  NULL, 'Borrowed'),
(5, 16, CURDATE() - INTERVAL 18 DAY, CURDATE() - INTERVAL 4 DAY,  NULL, 'Overdue'),
(5, 21, CURDATE() - INTERVAL 25 DAY, CURDATE() - INTERVAL 11 DAY, CURDATE() - INTERVAL 15 DAY, 'Returned'),
(7, 20, CURDATE() - INTERVAL 1 DAY,  CURDATE() + INTERVAL 13 DAY, NULL, 'Borrowed'),
(4, 4,  CURDATE() - INTERVAL 50 DAY, CURDATE() - INTERVAL 36 DAY, CURDATE() - INTERVAL 40 DAY, 'Returned');

-- keep available_copies consistent with the loans that are still open
UPDATE book_catalog b
SET b.available_copies = b.total_copies - (
    SELECT COUNT(*) FROM loan_records l
    WHERE l.catalog_id = b.catalog_id AND l.loan_status IN ('Borrowed','Overdue'))
WHERE b.catalog_id > 0;   -- WHERE on a key column keeps Workbench 'safe update mode' happy