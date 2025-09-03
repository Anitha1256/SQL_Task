-- =====================================================
-- E-COMMERCE DATABASE SYSTEM
-- =====================================================

-- Create the ecommerce database
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- =====================================================
-- TABLE CREATION
-- =====================================================

-- Create customers table
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address TEXT
);

-- Create products table
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- Create orders table
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- =====================================================
-- SAMPLE DATA INSERTION
-- =====================================================

-- Insert sample customers
INSERT INTO customers (name, email, address) VALUES
('John Smith', 'john.smith@email.com', '123 Main St, New York, NY 10001'),
('Sarah Johnson', 'sarah.johnson@email.com', '456 Oak Ave, Los Angeles, CA 90210'),
('Mike Wilson', 'mike.wilson@email.com', '789 Pine Rd, Chicago, IL 60601'),
('Emily Davis', 'emily.davis@email.com', '321 Elm St, Houston, TX 77001'),
('David Brown', 'david.brown@email.com', '654 Maple Dr, Phoenix, AZ 85001');

-- Insert sample products
INSERT INTO products (name, price, description) VALUES
('Product A', 29.99, 'High-quality electronic device with advanced features'),
('Product B', 49.99, 'Durable household item for everyday use'),
('Product C', 35.00, 'Premium accessory with elegant design'),
('Product D', 89.99, 'Professional-grade tool for specialists'),
('Product E', 19.99, 'Affordable solution for basic needs');

-- Insert sample orders (including recent orders for the last 30 days query)
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2025-08-15', 79.98),  -- Recent order
(2, '2025-08-20', 49.99),  -- Recent order
(3, '2025-08-25', 125.98), -- Recent order
(1, '2025-07-01', 29.99),  -- Older order
(4, '2025-08-30', 199.97), -- Recent order
(5, '2025-08-28', 89.99),  -- Recent order
(2, '2025-06-15', 35.00),  -- Older order
(3, '2025-08-31', 159.96); -- Recent order

-- =====================================================
-- REQUIRED QUERIES
-- =====================================================

-- Query 1: Retrieve all customers who have placed an order in the last 30 days
-- This query finds customers with orders from the past 30 days using DATE_SUB
SELECT DISTINCT c.id, c.name, c.email, c.address
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
ORDER BY c.name;

-- Query 2: Get the total amount of all orders placed by each customer
-- This aggregates order totals by customer using GROUP BY and SUM
SELECT c.id, c.name, c.email, 
       COALESCE(SUM(o.total_amount), 0) as total_orders_amount,
       COUNT(o.id) as number_of_orders
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.email
ORDER BY total_orders_amount DESC;

-- Query 3: Update the price of Product C to 45.00
-- This updates the price for the specific product named 'Product C'
UPDATE products 
SET price = 45.00 
WHERE name = 'Product C';

-- Query 4: Add a new column 'discount' to the products table
-- This adds a decimal column to store discount percentages
ALTER TABLE products 
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;

-- Query 5: Retrieve the top 3 products with the highest price
-- This orders products by price in descending order and limits to top 3
SELECT id, name, price, description, discount
FROM products
ORDER BY price DESC
LIMIT 3;

-- Query 6: Get the names of customers who have ordered Product A
-- This joins multiple tables to find customers who ordered a specific product
-- Note: This requires the normalized structure with order_items table (see Query 9)
-- For now, this is a placeholder query that would work after normalization

-- Query 7: Join orders and customers tables to retrieve customer name and order date
-- This demonstrates INNER JOIN to combine customer and order information
SELECT c.name as customer_name, c.email, o.id as order_id, 
       o.order_date, o.total_amount
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
ORDER BY o.order_date DESC;

-- Query 8: Retrieve orders with total amount greater than 150.00
-- This filters orders based on the total_amount column
SELECT o.id as order_id, c.name as customer_name, 
       o.order_date, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
WHERE o.total_amount > 150.00
ORDER BY o.total_amount DESC;

-- Query 9: Normalize the database by creating order_items table
-- This creates a proper many-to-many relationship between orders and products

-- Create order_items table for normalization
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- Insert sample order items data to match existing orders
INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal) VALUES
-- Order 1 (John Smith): Product A + Product B
(1, 1, 1, 29.99, 29.99),
(1, 2, 1, 49.99, 49.99),
-- Order 2 (Sarah Johnson): Product B
(2, 2, 1, 49.99, 49.99),
-- Order 3 (Mike Wilson): Product A + Product C + Product E
(3, 1, 1, 29.99, 29.99),
(3, 3, 1, 45.00, 45.00), -- Updated price
(3, 5, 2, 19.99, 39.98),
-- Order 4 (John Smith): Product A
(4, 1, 1, 29.99, 29.99),
-- Order 5 (Emily Davis): Product D + Product E
(5, 4, 1, 89.99, 89.99),
(5, 5, 5, 19.99, 99.99),
(5, 1, 1, 29.99, 29.99), -- This makes total 219.97, will need order update
-- Order 6 (David Brown): Product D
(6, 4, 1, 89.99, 89.99),
-- Order 7 (Sarah Johnson): Product C
(7, 3, 1, 35.00, 35.00), -- Old price before update
-- Order 8 (Mike Wilson): Product A + Product B + Product D
(8, 1, 1, 29.99, 29.99),
(8, 2, 1, 49.99, 49.99),
(8, 4, 1, 89.99, 89.99); -- This makes total 169.97, will need order update

-- Update orders table totals to match order_items (correcting discrepancies)
UPDATE orders o
SET total_amount = (
    SELECT SUM(oi.subtotal)
    FROM order_items oi
    WHERE oi.order_id = o.id
)
WHERE EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.order_id = o.id
);

-- Now Query 6 can be properly executed: Get names of customers who have ordered Product A
SELECT DISTINCT c.name, c.email
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A'
ORDER BY c.name;

-- Query 10: Retrieve the average total of all orders
-- This calculates the average order value across all orders
SELECT 
    ROUND(AVG(total_amount), 2) as average_order_total,
    COUNT(*) as total_orders,
    ROUND(MIN(total_amount), 2) as minimum_order,
    ROUND(MAX(total_amount), 2) as maximum_order
FROM orders;

-- =====================================================
-- ADDITIONAL USEFUL QUERIES
-- =====================================================

-- Show complete order details with customer and product information
SELECT 
    o.id as order_id,
    c.name as customer_name,
    c.email,
    o.order_date,
    p.name as product_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal,
    o.total_amount as order_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
ORDER BY o.order_date DESC, o.id, p.name;

-- Show products with their total sales
SELECT 
    p.id,
    p.name,
    p.price as current_price,
    COALESCE(SUM(oi.quantity), 0) as total_quantity_sold,
    COALESCE(SUM(oi.subtotal), 0) as total_revenue
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name, p.price
ORDER BY total_revenue DESC;

-- Show customer order history with order count and average order value
SELECT 
    c.name,
    c.email,
    COUNT(o.id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as total_spent,
    COALESCE(ROUND(AVG(o.total_amount), 2), 0) as avg_order_value,
    MAX(o.order_date) as last_order_date
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC;