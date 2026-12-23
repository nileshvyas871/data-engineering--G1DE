
-- Database Setup
-- Student: Nilesh Vyas
-- Database: ecommerce_assignment
-- PostgreSQL

-- Remove old tables

--DROP TABLE IF EXISTS payments CASCADE;
--DROP TABLE IF EXISTS order_items CASCADE;
--DROP TABLE IF EXISTS orders CASCADE;
--DROP TABLE IF EXISTS products CASCADE;
--DROP TABLE IF EXISTS categories CASCADE;
--DROP TABLE IF EXISTS customers CASCADE;


-- 1. Customers Table

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    city VARCHAR(60) NOT NULL,
    signup_date DATE NOT NULL
);


-- 2. Categories Table

CREATE TABLE categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(80) UNIQUE NOT NULL
);


-- 3. Products Table

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category_id INT NOT NULL,
    list_price NUMERIC(10, 2) CHECK (list_price >= 0),
    is_active BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);


-- 4. Orders Table

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(20) NOT NULL
        CHECK (order_status IN (
            'placed',
            'shipped',
            'delivered',
            'cancelled',
            'returned'
        )),

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- 5. Order Items Table

CREATE TABLE order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),

    PRIMARY KEY (order_id, product_id),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- 6. Payments Table

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_method VARCHAR(20) NOT NULL
        CHECK (payment_method IN (
            'card',
            'upi',
            'net_banking',
            'cash_on_delivery',
            'wallet'
        )),
    amount NUMERIC(10, 2) NOT NULL CHECK (amount >= 0),
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN (
            'successful',
            'failed',
            'refunded',
            'pending'
        )),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- Insert Customers

INSERT INTO customers
    (customer_id, customer_name, email, city, signup_date)
VALUES
    (1, 'Aarav Sharma', 'aarav@example.com', 'Udaipur', '2025-01-10'),
    (2, 'Meera Patel', 'meera@example.com', 'Jaipur', '2025-02-15'),
    (3, 'Rohan Verma', 'rohan@example.com', 'Delhi', '2025-03-20'),
    (4, 'Anaya Singh', 'anaya@example.com', 'Mumbai', '2025-04-05'),
    (5, 'Kabir Joshi', 'kabir@example.com', 'Ahmedabad', '2025-05-12'),
    (6, 'Diya Mehta', 'diya@example.com', 'Udaipur', '2025-06-18');


-- Insert Categories

INSERT INTO categories (category_id, category_name)
VALUES
    (1, 'Electronics'),
    (2, 'Home and Kitchen'),
    (3, 'Books'),
    (4, 'Sports');


-- Insert Products

INSERT INTO products
    (product_id, product_name, category_id, list_price, is_active)
VALUES
    (1, 'Wireless Headphones', 1, 2500.00, TRUE),
    (2, 'Smart Watch', 1, 4500.00, TRUE),
    (3, 'Bluetooth Speaker', 1, 1800.00, TRUE),
    (4, 'Mixer Grinder', 2, 3200.00, TRUE),
    (5, 'Electric Kettle', 2, 1200.00, TRUE),
    (6, 'SQL Beginner Guide', 3, 500.00, TRUE),
    (7, 'Football', 4, 900.00, TRUE),
    (8, 'Yoga Mat', 4, 700.00, TRUE);


-- Insert Orders

INSERT INTO orders
    (order_id, customer_id, order_date, order_status)
VALUES
    (101, 1, '2025-07-01', 'delivered'),
    (102, 1, '2025-07-12', 'delivered'),
    (103, 2, '2025-07-15', 'delivered'),
    (104, 2, '2025-07-20', 'cancelled'),
    (105, 3, '2025-08-02', 'delivered'),
    (106, 3, '2025-08-10', 'shipped'),
    (107, 4, '2025-08-12', 'delivered'),
    (108, 5, '2025-08-18', 'delivered');


-- Insert Order Items

INSERT INTO order_items
    (order_id, product_id, quantity, unit_price)
VALUES
    (101, 1, 2, 2400.00),
    (101, 4, 1, 3100.00),
    (102, 2, 1, 4400.00),
    (102, 5, 2, 1100.00),
    (103, 1, 1, 2500.00),
    (103, 3, 2, 1750.00),
    (104, 6, 1, 500.00),
    (105, 4, 2, 3000.00),
    (105, 7, 1, 850.00),
    (106, 6, 2, 480.00),
    (107, 2, 1, 4300.00),
    (107, 5, 1, 1150.00),
    (108, 1, 1, 2450.00),
    (108, 7, 2, 900.00);


-- Insert Payments

INSERT INTO payments
    (payment_id, order_id, payment_date, payment_method, amount, payment_status)
VALUES
    (1001, 101, '2025-07-01', 'upi', 7900.00, 'successful'),
    (1002, 102, '2025-07-12', 'card', 6600.00, 'successful'),
    (1003, 103, '2025-07-15', 'wallet', 6000.00, 'successful'),
    (1004, 104, '2025-07-20', 'upi', 500.00, 'refunded'),
    (1005, 105, '2025-08-02', 'card', 6850.00, 'successful'),
    (1006, 106, '2025-08-10', 'net_banking', 960.00, 'pending'),
    (1007, 107, '2025-08-12', 'upi', 5450.00, 'successful'),
    (1008, 108, '2025-08-18', 'cash_on_delivery', 4250.00, 'successful');


-- View Table Data

SELECT * FROM customers ORDER BY customer_id;

SELECT * FROM categories ORDER BY category_id;

SELECT * FROM products ORDER BY product_id;

SELECT * FROM orders ORDER BY order_id;

SELECT * FROM order_items ORDER BY order_id, product_id;

SELECT * FROM payments ORDER BY payment_id;
