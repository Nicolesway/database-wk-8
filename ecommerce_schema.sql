-- ecommerce_schema.sql
-- Drop existing DB if present (safe when testing)
DROP DATABASE IF EXISTS ecommerce_db;
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- Ensure InnoDB for FK support
SET default_storage_engine = 'InnoDB';

-- ---------------------------------------------------------
-- 1) Customers (One-to-Many with Addresses; One-to-One with CustomerProfile)
-- ---------------------------------------------------------
CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- One-to-One example: customer_profiles (each customer has at most one profile)
CREATE TABLE customer_profiles (
  customer_id INT PRIMARY KEY,            -- PK = FK to customers -> enforces 1-to-1
  date_of_birth DATE,
  preferred_language VARCHAR(10),
  loyalty_points INT NOT NULL DEFAULT 0,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Addresses (One-to-Many: one customer can have many addresses)
CREATE TABLE addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  address_line1 VARCHAR(255) NOT NULL,
  address_line2 VARCHAR(255),
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(100) NOT NULL,
  is_default BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 2) Suppliers
-- ---------------------------------------------------------
CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  contact_email VARCHAR(255),
  contact_phone VARCHAR(30),
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 3) Categories
-- ---------------------------------------------------------
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 4) Products
-- ---------------------------------------------------------
CREATE TABLE products (
  product_id INT AUTO_INCREMENT PRIMARY KEY,
  sku VARCHAR(50) NOT NULL UNIQUE,         -- stock keeping unit
  name VARCHAR(255) NOT NULL,
  description TEXT,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  stock_quantity INT NOT NULL DEFAULT 0,
  supplier_id INT,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Many-to-Many: products <-> categories via join table
CREATE TABLE product_categories (
  product_id INT NOT NULL,
  category_id INT NOT NULL,
  PRIMARY KEY (product_id, category_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 5) Orders (One-to-Many: orders -> order_items)
-- ---------------------------------------------------------
CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  order_number VARCHAR(30) NOT NULL UNIQUE,
  customer_id INT NOT NULL,
  billing_address_id INT,
  shipping_address_id INT,
  order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  required_date DATE,
  shipped_date DATE,
  status VARCHAR(30) NOT NULL DEFAULT 'Pending', -- e.g., Pending, Processing, Shipped, Cancelled
  comments TEXT,
  total_amount DECIMAL(12,2) DEFAULT NULL, -- nullable, can be calculated
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE,
  FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 6) Order Items (Many-to-Many resolved: orders <-> products)
-- ---------------------------------------------------------
CREATE TABLE order_items (
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  order_line INT NOT NULL,                -- maintains line order
  quantity INT NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, product_id),
  UNIQUE KEY (order_id, order_line),
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 7) Payments (One-to-Many: an order can have multiple payments)
-- ---------------------------------------------------------
CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
  payment_method VARCHAR(50) NOT NULL, -- e.g., Card, PayPal, BankTransfer
  transaction_reference VARCHAR(255),
  status VARCHAR(30) NOT NULL DEFAULT 'Completed', -- Completed, Pending, Failed
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 8) Reviews (One customer may review many products; each customer can review product once)
-- ---------------------------------------------------------
CREATE TABLE reviews (
  customer_id INT NOT NULL,
  product_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  review_text TEXT,
  reviewed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (customer_id, product_id),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

 -- ===========================
-- Customers
-- ============================
INSERT INTO customers (first_name, last_name, email, phone)
VALUES
('Nicole', 'Aleyo', 'nicole.aleyo@example.com', '+254712345678'),
('Samuel', 'Mungai', 'samuel.mungai@example.com', '+254701112233'),
('Maria', 'Wanjiku', 'maria.wanjiku@example.com', '+254710223344'),
('Ryan', 'Wambua', 'Ryan.wambua@example.com', '+254713334455'),
('Faith', 'Kariuki', 'faith.kariuki@example.com', '+254722445566');

-- ============================
-- Customer Profiles
-- ============================
INSERT INTO customer_profiles (customer_id, date_of_birth, preferred_language, loyalty_points)
VALUES
(1, '2000-04-15', 'EN', 250),
(2, '1995-12-02', 'EN', 100),
(3, '1998-03-08', 'SW', 80),
(4, '1997-07-20', 'EN', 150),
(5, '1999-11-30', 'EN', 90);

-- ============================
-- Addresses
-- ============================
INSERT INTO addresses (customer_id, address_line1, address_line2, city, state, postal_code, country, is_default)
VALUES
(1, '123 Kenyatta Ave', 'Apt 2B', 'Nairobi', 'Nairobi', '00100', 'Kenya', TRUE),
(2, '45 Moi Drive', NULL, 'Mombasa', 'Coast', '80100', 'Kenya', TRUE),
(3, '89 Nyerere Rd', NULL, 'Kisumu', 'Nyanza', '40100', 'Kenya', TRUE),
(4, '55 Koinange Street', NULL, 'Nairobi', 'Nairobi', '00200', 'Kenya', TRUE),
(5, '32 Kenol Street', 'Block A', 'Thika', 'Central', '01000', 'Kenya', TRUE);

-- ============================
-- Suppliers
-- ============================
INSERT INTO suppliers (name, contact_email, contact_phone)
VALUES
('TechSource Ltd', 'contact@techsource.com', '+254799112233'),
('GreenLeaf Traders', 'sales@greenleaf.com', '+254788998877'),
('StyleWear Imports', 'info@stylewear.com', '+254722334455');

-- ============================
-- Categories
-- ============================
INSERT INTO categories (name, description)
VALUES
('Electronics', 'Devices, gadgets and accessories'),
('Clothing', 'Men and women fashion wear'),
('Home Appliances', 'Appliances for home use'),
('Beauty', 'Cosmetics and skincare products');

-- ============================
-- Products
-- ============================
INSERT INTO products (sku, name, description, price, stock_quantity, supplier_id)
VALUES
('ELEC1001', 'Wireless Mouse', 'Ergonomic wireless mouse with 2.4GHz connection', 1500.00, 50, 1),
('ELEC1002', 'Bluetooth Speaker', 'Portable mini speaker with strong bass', 3500.00, 30, 1),
('CLOT2001', 'Denim Jacket', 'Stylish blue denim jacket for men', 4200.00, 20, 3),
('HOME3001', 'Electric Kettle', '1.7L stainless steel electric kettle', 2200.00, 40, 2),
('BEAU4001', 'Face Moisturizer', 'Hydrating cream for dry skin', 1200.00, 25, 2);

-- ============================
-- Product Categories (Many-to-Many)
-- ============================
INSERT INTO product_categories (product_id, category_id)
VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 3),
(5, 4);

-- ============================
-- Orders
-- ============================
INSERT INTO orders (order_id, order_number, customer_id, billing_address_id, shipping_address_id, required_date, status, total_amount)
VALUES
(6, 'ORD001', 1, 1, 1, '2025-10-22', 'Pending', 5000.00),
(7, 'ORD002', 2, 2, 2, '2025-10-23', 'Shipped', 3500.00),
(8, 'ORD003', 3, 3, 3, '2025-10-25', 'Delivered', 4200.00),
(9, 'ORD004', 4, 4, 4, '2025-10-24', 'Pending', 3700.00),
(10, 'ORD005', 5, 5, 5, '2025-10-26', 'Pending', 1200.00);

-- ============================
-- Order Items
-- ============================
INSERT INTO order_items (order_id, product_id, order_line, quantity, unit_price)
VALUES
(6, 1, 1, 2, 1500.00),
(7, 2, 1, 1, 2000.00),
(8, 3, 1, 1, 3500.00),
(9, 4, 1, 2, 2100.00),
(10, 5, 1, 1, 1200.00);


-- ============================
--  Payments
-- ============================
INSERT INTO payments (order_id, payment_date, amount, payment_method, transaction_reference, status)
VALUES
(6, '2025-08-07', 5000.00, 'M-Pesa', 'MP12345XYZ', 'Completed'),
(7, '2025-07-06', 3500.00, 'Visa', 'VS56789ABC', 'Completed'),
(8, '2025-08-12', 4200.00, 'PayPal', 'PP98765LMN', 'Completed'),
(9, '2025-04-06', 3700.00, 'M-Pesa', 'MP22334DEF', 'Pending'),
(10, NOW(), 1200.00, 'M-Pesa', 'MP99887GHJ', 'Completed');

-- ============================
-- Reviews
-- ============================
INSERT INTO reviews (customer_id, product_id, rating, review_text)
VALUES
(1, 1, 5, 'Great mouse, very comfortable!'),
(2, 3, 4, 'Nice jacket, fits perfectly.'),
(3, 4, 5, 'Excellent kettle, fast boiling.'),
(4, 2, 4, 'Good sound quality.'),
(5, 5, 5, 'Love this moisturizer! My skin feels soft.');

-- ---------------------------------------------------------
-- 9) Useful indexes
-- ---------------------------------------------------------
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);
CREATE INDEX idx_orderitems_product ON order_items(product_id);

-- ---------------------------------------------------------
-- 10) Sample view: customer order summary 
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_customer_orders AS
SELECT
  o.order_id,
  o.order_number,
  o.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  o.order_date,
  o.status,
  COALESCE(o.total_amount, SUM(oi.quantity * oi.unit_price)) AS computed_total
FROM orders o
JOIN customers c USING (customer_id)
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.order_number, o.customer_id, c.first_name, c.last_name, o.order_date, o.status;
SELECT * FROM orders;
SELECT * FROM products;
select * from order_items;
select * from reviews;
select * from payments;
SELECT 
  o.order_id,
  o.order_number,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  o.order_date,
  o.status,
  o.total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

SELECT
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  SUM(p.amount) AS total_spent
FROM payments p
JOIN orders o ON p.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.status = 'Completed'
GROUP BY c.customer_id
ORDER BY total_spent DESC;
SELECT
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  p.name AS product_name,
  r.rating,
  r.review_text,
  r.reviewed_at
FROM reviews r
JOIN customers c ON r.customer_id = c.customer_id
JOIN products p ON r.product_id = p.product_id
ORDER BY r.reviewed_at DESC;








