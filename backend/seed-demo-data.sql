-- SOP POS System - Demo Data Seed Script
-- Execute this AFTER creating the database with database.sql
-- This file seeds demo accounts and sample data

USE sop_pos_system;

-- ============================================
-- 1. INSERT DEMO USER ACCOUNTS
-- ============================================
-- Password hashing: Use output from hash-passwords.js
-- IMPORTANT: Replace the $2b$10$... placeholders with actual hashed values from hash-passwords.js

INSERT INTO users (username, password, name, role, email, phone, is_active) VALUES
('admin', '$2b$10$abcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrst', 'Admin User', 'Admin', 'admin@sop.com', '+233 20 000 0001', TRUE),
('manager', '$2b$10$ijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyza', 'Manager User', 'Manager', 'manager@sop.com', '+233 20 000 0002', TRUE),
('cashier', '$2b$10$qrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefghij', 'Cashier User', 'Cashier', 'cashier@sop.com', '+233 20 000 0003', TRUE);

-- ============================================
-- 2. INSERT SYSTEM SETTINGS
-- ============================================
INSERT INTO system_settings 
(business_name, receipt_footer, default_tax_rate, low_stock_threshold, 
 enable_stock_alerts, enable_split_payments, currency) 
VALUES 
('SOP Cafe & Restaurant', 'Thank you for your business!', 5.00, 10, TRUE, TRUE, 'USD');

-- ============================================
-- 3. INSERT SAMPLE PRODUCTS (Beverages)
-- ============================================
INSERT INTO products (name, category, price, stock, barcode) VALUES
('Espresso', 'Beverages', 3.50, 50, '123456789001'),
('Iced Latte', 'Beverages', 4.90, 35, '123456789002'),
('Fruit Smoothie', 'Beverages', 5.40, 30, '123456789003'),
('Tea Latte', 'Beverages', 3.90, 40, '123456789004'),
('Cold Brew', 'Beverages', 4.00, 25, '123456789005'),
('Matcha Frappuccino', 'Beverages', 5.80, 20, '123456789006'),
('Nitro Cold Brew', 'Beverages', 5.00, 15, '123456789007'),
('Caramel Macchiato', 'Beverages', 5.30, 28, '123456789008'),
('Chai Tea Latte', 'Beverages', 4.70, 22, '123456789009'),
('Green Tea', 'Beverages', 3.00, 45, '123456789010');

-- ============================================
-- 4. INSERT SAMPLE PRODUCTS (Bakery)
-- ============================================
INSERT INTO products (name, category, price, stock, barcode) VALUES
('Chocolate Muffin', 'Bakery', 2.80, 25, '123456789011'),
('Cookies Pack', 'Bakery', 3.10, 30, '123456789012'),
('Gluten-Free Cookie', 'Bakery', 3.50, 15, '123456789013'),
('Blueberry Scone', 'Bakery', 3.80, 20, '123456789014'),
('Lemon Tart', 'Bakery', 4.20, 18, '123456789015'),
('Coconut Muffin', 'Bakery', 3.90, 22, '123456789016'),
('Croissant', 'Bakery', 3.20, 35, '123456789017'),
('Apple Pie', 'Bakery', 4.50, 12, '123456789018'),
('Baguette', 'Bakery', 2.50, 40, '123456789019'),
('Donut', 'Bakery', 2.90, 32, '123456789020');

-- ============================================
-- 5. INSERT SAMPLE PRODUCTS (Food)
-- ============================================
INSERT INTO products (name, category, price, stock, barcode) VALUES
('Avocado Toast', 'Food', 6.50, 20, '123456789021'),
('Room Service', 'Food', 7.20, 10, '123456789022'),
('Sandwich', 'Food', 6.10, 15, '123456789023'),
('Chef Salad', 'Food', 5.80, 18, '123456789024'),
('Blueberry Pancakes', 'Food', 5.20, 12, '123456789025'),
('Bagel Sandwich', 'Food', 6.90, 14, '123456789026'),
('Tuna Salad', 'Food', 6.30, 10, '123456789027'),
('Spinach Quiche', 'Food', 6.70, 8, '123456789028'),
('Grain Bowl', 'Food', 7.50, 16, '123456789029'),
('Chicken Caesar Salad', 'Food', 7.00, 12, '123456789030'),
('Turkey Club Sandwich', 'Food', 8.50, 9, '123456789031'),
('Pasta Primavera', 'Food', 9.00, 6, '123456789032'),
('Steak Salad', 'Food', 10.50, 5, '123456789033'),
('Vegan Wrap', 'Food', 6.40, 11, '123456789034'),
('Fish Tacos', 'Food', 8.20, 9, '123456789035'),
('Chicken Stir Fry', 'Food', 9.50, 8, '123456789036'),
('Beef Burger', 'Food', 11.00, 7, '123456789037'),
('Lobster Roll', 'Food', 12.50, 4, '123456789038'),
('Vegetable Curry', 'Food', 8.80, 10, '123456789039');

-- ============================================
-- 6. INSERT SAMPLE CUSTOMERS
-- ============================================
INSERT INTO customers (name, phone, email, address, loyalty_points, total_purchases) VALUES
('Hana Mensah', '+233 20 123 4567', 'hana.mensah@example.com', '12 Koforidua St, Accra', 120, 245.50),
('Kofi Boateng', '+233 24 987 6543', 'kofi.boateng@example.com', '34 Osu Rd, Accra', 80, 156.75),
('Ama Osei', '+233 26 456 7890', 'ama.osei@example.com', '56 Tema St, Accra', 95, 187.30),
('Kwame Adjei', '+233 27 789 0123', 'kwame.adjei@example.com', '78 Kasoa Rd, Kasoa', 60, 128.40),
('Abena Owusu', '+233 55 234 5678', 'abena.owusu@example.com', '90 Teshie St, Accra', 150, 312.80);

-- ============================================
-- 7. VERIFY DATA INSERTION
-- ============================================
-- Uncomment these to verify data was inserted correctly:
-- SELECT COUNT(*) as total_users FROM users;
-- SELECT COUNT(*) as total_products FROM products;
-- SELECT COUNT(*) as total_customers FROM customers;
-- SELECT * FROM users;
-- SELECT * FROM system_settings;

-- ============================================
-- NOTES:
-- ============================================
-- 1. IMPORTANT: Replace the placeholder hashed passwords with actual values from hash-passwords.js
-- 2. The demo credentials remain UNCHANGED:
--    - admin / admin123
--    - manager / manager123
--    - cashier / cashier123
-- 3. After running this script, test login from backend to verify
-- 4. All timestamps are set to CURRENT_TIMESTAMP automatically
