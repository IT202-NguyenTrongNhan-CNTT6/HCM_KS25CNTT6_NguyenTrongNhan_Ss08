CREATE DATABASE BookStoreDB;
USE BookStoreDB;

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    descriptions VARCHAR(255)
);

CREATE TABLE Book (
    book_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    title VARCHAR(150) NOT NULL,
    book_stat INT DEFAULT 1,
    publish_date DATE DEFAULT (CURRENT_DATE) ,
    price DECIMAL(10,2) NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE BookOrder (
    order_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    book_id INT,
    order_date DATE DEFAULT (CURRENT_DATE),
    delivery_date DATE,
    FOREIGN KEY (book_id) REFERENCES Book(book_id) 
);

ALTER TABLE Book ADD COLUMN author_name VARCHAR(100) NOT NULL;
ALTER TABLE BookOrder MODIFY customer_name VARCHAR(200);
ALTER TABLE BookOrder ADD CONSTRAINT check_delivery_date CHECK (delivery_date >= order_date);

INSERT INTO Category (category_id, category_name, descriptions) VALUES
(1, 'IT & Tech', 'Sách lập trình'),
(2, 'Business', 'Sách kinh doanh'),
(3, 'Novel', 'Tiểu thuyết');

INSERT INTO Book (book_id, title, book_stat, publish_date, price, category_id, author_name) VALUES
(1, 'Clean Code', 1, '2020-05-10', 500000, 1, 'Robert C. Martin'),
(2, 'Đắc Nhân Tâm', 0, '2018-08-20', 150000, 2, 'Dale Carnegie'),
(3, 'JavaScript Nâng cao', 1, '2023-01-15', 350000, 1, 'Kyle Simpson'),
(4, 'Nhà Giả Kim', 0, '2015-11-25', 120000, 3, 'Paulo Coelho');

INSERT INTO BookOrder (order_id, customer_name, book_id, order_date, delivery_date) VALUES
(101, 'Nguyen Hai Nam', 1, '2025-01-10', '2025-01-15'),
(102, 'Tran Bao Ngoc', 3, '2025-02-05', '2025-02-10'),
(103, 'Le Hoang Yen', 4, '2025-03-12', NULL);

UPDATE Book SET price = price + 50000 WHERE category_id = 1;
UPDATE BookOrder SET delivery_date = '2025-12-31' WHERE delivery_date IS NULL;
DELETE FROM BookOrder WHERE order_date < '2025-02-01';

SELECT title, author_name,
       CASE WHEN book_stat = 1 THEN 'Còn hàng' ELSE 'Hết hàng' END AS status_name
FROM Book;

SELECT UPPER(title) AS title_upper,
       YEAR(CURDATE()) - YEAR(publish_date) AS publishing_years
FROM Book;

SELECT b.title, b.price, c.category_name
FROM Book b
INNER JOIN Category c ON b.category_id = c.category_id;

SELECT * FROM Book ORDER BY price DESC LIMIT 2;

SELECT c.category_name, COUNT(b.book_id) AS total_books
FROM Book b
JOIN Category c ON b.category_id = c.category_id
GROUP BY c.category_name
HAVING total_books >= 2;

SELECT * FROM Book
WHERE price > (SELECT AVG(price) FROM Book);

SELECT * FROM Book
WHERE book_id IN (SELECT DISTINCT book_id FROM BookOrder WHERE book_id IS NOT NULL);

SELECT b1.*
FROM Book b1
WHERE price = (
    SELECT MAX(price)
    FROM Book b2
    WHERE b2.category_id = b1.category_id
);