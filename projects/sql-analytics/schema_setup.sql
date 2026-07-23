-- Global E-Commerce Customer Intelligence Hub: Schema Setup & Mock Data
-- Database Compatibility: PostgreSQL

-- Drop tables if they exist (clean setup)
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- 1. Create Customers Table
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    signup_date DATE NOT NULL
);

-- 2. Create Products Table
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);

-- 3. Create Orders Table
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id) ON DELETE CASCADE,
    order_date TIMESTAMP NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL
);

-- 4. Create Order Items Table
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT REFERENCES products(product_id) ON DELETE CASCADE,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL
);

-- Insert Sample Products
INSERT INTO products (name, category, price) VALUES
('Quantum Wireless Mouse', 'Electronics', 49.99),
('Mechanical Keyboard Pro', 'Electronics', 129.99),
('UltraWide Monitor 34"', 'Electronics', 399.99),
('Ergonomic Office Chair', 'Furniture', 249.99),
('Electric Standing Desk', 'Furniture', 450.00),
('USB-C Hub Multi-port', 'Accessories', 39.99),
('Noise Cancelling Headphones', 'Electronics', 199.99),
('Leather Journal Planner', 'Office Supplies', 24.99),
('Stainless Steel Water Bottle', 'Accessories', 29.99);

-- Insert Sample Customers (Signups from January to May 2026)
INSERT INTO customers (first_name, last_name, email, signup_date) VALUES
('Aarav', 'Sharma', 'aarav.sharma@email.com', '2026-01-10'),
('Aditi', 'Patel', 'aditi.patel@email.com', '2026-01-15'),
('Vihaan', 'Gupta', 'vihaan.gupta@email.com', '2026-01-20'),
('Ananya', 'Rao', 'ananya.rao@email.com', '2026-02-05'),
('Kabir', 'Singh', 'kabir.singh@email.com', '2026-02-18'),
('Diya', 'Joshi', 'diya.joshi@email.com', '2026-03-01'),
('Rohan', 'Mehta', 'rohan.mehta@email.com', '2026-03-12'),
('Ira', 'Verma', 'ira.verma@email.com', '2026-04-03'),
('Sai', 'Reddy', 'sai.reddy@email.com', '2026-04-22'),
('Kiara', 'Nair', 'kiara.nair@email.com', '2026-05-10');

-- Insert Sample Orders & Items distributed over time to simulate cohorts
-- January Cohort Customers: Aarav (1), Aditi (2), Vihaan (3)
-- February Cohort Customers: Ananya (4), Kabir (5)
-- March Cohort Customers: Diya (6), Rohan (7)
-- April Cohort Customers: Ira (8), Sai (9)
-- May Cohort Customers: Kiara (10)

-- Jan 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-01-12 10:30:00', 179.98),  -- Aarav's 1st order
(2, '2026-01-16 14:15:00', 39.99),   -- Aditi's 1st order
(3, '2026-01-22 16:45:00', 579.98);  -- Vihaan's 1st order

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 49.99), (1, 2, 1, 129.99),
(2, 6, 1, 39.99),
(3, 2, 1, 129.99), (3, 5, 1, 450.00);

-- Feb 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-02-10 11:00:00', 29.99),   -- Aarav returns (Month 2)
(4, '2026-02-06 09:30:00', 249.99),  -- Ananya's 1st order
(5, '2026-02-20 15:20:00', 74.98);   -- Kabir's 1st order

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(4, 8, 1, 29.99),
(5, 4, 1, 249.99),
(6, 6, 1, 39.99), (6, 9, 1, 29.99);

-- Mar 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-03-15 13:00:00', 39.99),   -- Aarav returns (Month 3)
(2, '2026-03-20 10:15:00', 199.99),  -- Aditi returns (Month 3)
(6, '2026-03-02 11:30:00', 474.99),  -- Diya's 1st order
(7, '2026-03-14 14:00:00', 49.99);   -- Rohan's 1st order

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(7, 6, 1, 39.99),
(8, 7, 1, 199.99),
(9, 2, 1, 129.99), (9, 3, 1, 399.99),
(10, 1, 1, 49.99);

-- Apr 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(3, '2026-04-18 16:00:00', 199.99),  -- Vihaan returns (Month 4)
(4, '2026-04-08 12:45:00', 49.99),   -- Ananya returns (Month 3)
(8, '2026-04-05 10:00:00', 799.98),  -- Ira's 1st order
(9, '2026-04-25 15:30:00', 129.99);  -- Sai's 1st order

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(11, 7, 1, 199.99),
(12, 1, 1, 49.99),
(13, 3, 2, 399.99),
(14, 2, 1, 129.99);

-- May 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-05-22 14:00:00', 450.00),  -- Aarav returns (Month 5)
(6, '2026-05-12 11:00:00', 29.99),   -- Diya returns (Month 3)
(7, '2026-05-28 16:30:00', 199.99),  -- Rohan returns (Month 3)
(10, '2026-05-12 09:00:00', 169.98); -- Kiara's 1st order

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(15, 5, 1, 450.00),
(16, 9, 1, 29.99),
(17, 7, 1, 199.99),
(18, 1, 1, 49.99), (18, 2, 1, 129.99);

-- Jun 2026 Orders
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(2, '2026-06-14 10:00:00', 49.99),   -- Aditi returns (Month 6)
(4, '2026-06-20 13:00:00', 129.99),  -- Ananya returns (Month 5)
(8, '2026-06-02 15:00:00', 39.99);   -- Ira returns (Month 3)

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(19, 1, 1, 49.99),
(20, 2, 1, 129.99),
(21, 6, 1, 39.99);

-- Jul 2026 Orders (Up to current period)
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-07-02 11:30:00', 129.99),  -- Aarav returns (Month 7)
(8, '2026-07-15 16:00:00', 249.99);  -- Ira returns (Month 4)

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(22, 2, 1, 129.99),
(23, 4, 1, 249.99);
