CREATE DATABASE SalesDB;
USE SalesDB;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    gender INT DEFAULT 1,
    birth_date DATE,
    phone VARCHAR(20)
);

CREATE TABLE Category (
    category_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE `Order` (
    order_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    customer_id INT,
    order_date DATE DEFAULT (CURRENT_DATE),
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES `Order`(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer (customer_id, full_name, email, gender, birth_date, phone) VALUES
(1, 'Nguyen Van An', 'an.nguyen@email.com', 1, '1995-03-15', '0912345678'),
(2, 'Tran Thi Binh', 'binh.tran@email.com', 0, '1988-07-22', '0923456789'),
(3, 'Le Van Cuong', 'cuong.le@email.com', 1, '2000-11-05', '0934567890'),
(4, 'Pham Thi Dung', 'dung.pham@email.com', 0, '1992-09-18', '0945678901'),
(5, 'Hoang Van Em', 'em.hoang@email.com', 1, '2002-01-30', '0956789012');

INSERT INTO Category (category_id, category_name, description) VALUES
(1, 'Điện tử', 'Sản phẩm công nghệ, điện máy'),
(2, 'Thời trang', 'Quần áo, phụ kiện thời trang'),
(3, 'Gia dụng', 'Đồ dùng gia đình, nhà bếp'),
(4, 'Thể thao', 'Dụng cụ thể thao, thiết bị tập luyện'),
(5, 'Sách', 'Sách các loại');

INSERT INTO Product (product_id, product_name, price, stock, category_id) VALUES
(1, 'Laptop Dell XPS', 25000000, 10, 1),
(2, 'iPhone 15 Pro', 28000000, 15, 1),
(3, 'Áo sơ mi nam', 350000, 50, 2),
(4, 'Nồi cơm điện', 1200000, 30, 3),
(5, 'Bóng đá cao cấp', 450000, 20, 4),
(6, 'Sách SQL cơ bản', 200000, 40, 5),
(7, 'Tai nghe Bluetooth', 1500000, 25, 1),
(8, 'Quần jean nữ', 550000, 35, 2);

INSERT INTO `Order` (order_id, customer_id, order_date, total_amount) VALUES
(1, 1, '2025-01-10', 53000000),
(2, 2, '2025-01-15', 1200000),
(3, 3, '2025-02-05', 800000),
(4, 1, '2025-02-20', 1500000),
(5, 4, '2025-03-01', 350000);

INSERT INTO Order_Detail (order_detail_id, order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 2, 25000000),
(2, 1, 2, 1, 28000000),
(3, 2, 4, 1, 1200000),
(4, 3, 7, 1, 1500000),
(5, 3, 8, 1, 550000),
(6, 4, 5, 2, 450000),
(7, 5, 3, 1, 350000);

UPDATE Product SET price = 26000000 WHERE product_name = 'Laptop Dell XPS';

UPDATE Customer SET email = 'an.nguyen.new@email.com' WHERE full_name = 'Nguyen Van An';

DELETE FROM Order_Detail WHERE order_detail_id = 7;

SELECT full_name AS ho_ten, email AS dia_chi_email,
       CASE WHEN gender = 1 THEN 'Nam' ELSE 'Nữ' END AS gioi_tinh
FROM Customer;

SELECT full_name, email, birth_date,
       YEAR(CURDATE()) - YEAR(birth_date) AS tuoi
FROM Customer
ORDER BY tuoi ASC
LIMIT 3;

SELECT o.order_id, o.order_date, c.full_name, c.email
FROM `Order` o
INNER JOIN Customer c ON o.customer_id = c.customer_id;

SELECT cat.category_name, COUNT(p.product_id) AS so_luong_san_pham
FROM Category cat
LEFT JOIN Product p ON cat.category_id = p.category_id
GROUP BY cat.category_name
HAVING so_luong_san_pham >= 2;

SELECT product_id, product_name, price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

SELECT c.customer_id, c.full_name, c.email, c.phone
FROM Customer c
WHERE c.customer_id NOT IN (SELECT DISTINCT customer_id FROM `Order` WHERE customer_id IS NOT NULL);

SELECT cat.category_name, SUM(od.quantity * od.unit_price) AS tong_doanh_thu
FROM Category cat
JOIN Product p ON cat.category_id = p.category_id
JOIN Order_Detail od ON p.product_id = od.product_id
JOIN `Order` o ON od.order_id = o.order_id
GROUP BY cat.category_name
HAVING tong_doanh_thu > (SELECT AVG(tong) FROM (SELECT SUM(od2.quantity * od2.unit_price) AS tong FROM Order_Detail od2 GROUP BY od2.order_id) AS avg_doanh_thu) * 1.2;

SELECT p1.product_id, p1.product_name, p1.price, cat.category_name
FROM Product p1
JOIN Category cat ON p1.category_id = cat.category_id
WHERE p1.price = (SELECT MAX(p2.price) FROM Product p2 WHERE p2.category_id = p1.category_id);

SELECT DISTINCT c.full_name, c.email, c.phone
FROM Customer c
WHERE c.customer_id IN (
    SELECT o.customer_id
    FROM `Order` o
    WHERE o.order_id IN (
        SELECT od.order_id
        FROM Order_Detail od
        WHERE od.product_id IN (
            SELECT p.product_id
            FROM Product p
            WHERE p.category_id IN (
                SELECT cat.category_id
                FROM Category cat
                WHERE cat.category_name = 'Điện tử'
            )
        )
    )
);