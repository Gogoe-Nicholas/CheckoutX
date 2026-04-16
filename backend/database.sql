-- SOP POS System Database Schema
-- MySQL Database for Point of Sale System

CREATE DATABASE IF NOT EXISTS sop_pos_system;
USE sop_pos_system;

-- Users/Accounts Table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(100) NOT NULL,
  role ENUM('Admin', 'Manager', 'Cashier') NOT NULL,
  email VARCHAR(100),
  phone VARCHAR(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  is_active BOOLEAN DEFAULT TRUE
);

-- Products Table
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  category VARCHAR(50) NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  barcode VARCHAR(50) UNIQUE,
  image_url VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Customers Table
CREATE TABLE IF NOT EXISTS customers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(100),
  address VARCHAR(255),
  loyalty_points INT DEFAULT 0,
  total_purchases DECIMAL(12, 2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Transactions Table
CREATE TABLE IF NOT EXISTS transactions (
  id INT AUTO_INCREMENT PRIMARY KEY,
  transaction_date DATE NOT NULL,
  customer_id INT,
  cashier_id INT NOT NULL,
  total DECIMAL(10, 2) NOT NULL,
  payment_method ENUM('cash', 'card', 'mobile', 'split') NOT NULL,
  discount_amount DECIMAL(10, 2) DEFAULT 0,
  tax_amount DECIMAL(10, 2) DEFAULT 0,
  status ENUM('completed', 'pending', 'cancelled') DEFAULT 'completed',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  FOREIGN KEY (cashier_id) REFERENCES users(id) ON DELETE RESTRICT
);

-- Transaction Items Table
CREATE TABLE IF NOT EXISTS transaction_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  transaction_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10, 2) NOT NULL,
  subtotal DECIMAL(10, 2) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (transaction_id) REFERENCES transactions(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
);

-- System Settings Table
CREATE TABLE IF NOT EXISTS system_settings (
  id INT AUTO_INCREMENT PRIMARY KEY,
  business_name VARCHAR(100) DEFAULT 'SOP POS',
  receipt_footer VARCHAR(255),
  default_tax_rate DECIMAL(5, 2) DEFAULT 0,
  tax_settings VARCHAR(255),
  low_stock_threshold INT DEFAULT 10,
  enable_stock_alerts BOOLEAN DEFAULT TRUE,
  default_payment_method VARCHAR(50) DEFAULT 'card',
  enable_split_payments BOOLEAN DEFAULT TRUE,
  default_discount_code VARCHAR(50),
  currency VARCHAR(10) DEFAULT 'USD',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- System Logs Table
CREATE TABLE IF NOT EXISTS system_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  action VARCHAR(100) NOT NULL,
  description TEXT,
  log_type ENUM('login', 'backup', 'transaction', 'inventory', 'system') DEFAULT 'system',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- Inventory Backup Table
CREATE TABLE IF NOT EXISTS inventory_backups (
  id INT AUTO_INCREMENT PRIMARY KEY,
  backup_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  total_items INT,
  total_value DECIMAL(12, 2),
  backup_file_path VARCHAR(255),
  status ENUM('success', 'failed', 'pending') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Indexes for better performance
CREATE INDEX idx_user_role ON users(role);
CREATE INDEX idx_product_category ON products(category);
CREATE INDEX idx_product_barcode ON products(barcode);
CREATE INDEX idx_transaction_date ON transactions(transaction_date);
CREATE INDEX idx_transaction_cashier ON transactions(cashier_id);
CREATE INDEX idx_transaction_customer ON transactions(customer_id);
CREATE INDEX idx_customer_phone ON customers(phone);
CREATE INDEX idx_customer_email ON customers(email);

-- Insert Demo Users
INSERT INTO users (username, password, name, role, email) VALUES
('admin', 'admin123', 'Admin', 'Admin', 'admin@sop.local'),
('manager', 'manager123', 'Manager', 'Manager', 'manager@sop.local'),
('cashier', 'cashier123', 'Cashier', 'Cashier', 'cashier@sop.local');

-- Insert Demo Settings
INSERT INTO system_settings (business_name) VALUES ('SOP POS System');

-- Insert Sample Products
INSERT INTO products (name, category, price, stock, barcode, image_url) VALUES
('Espresso', 'Beverages', 3.50, 28, '123456789012', 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=640&q=80'),
('Iced Latte', 'Beverages', 4.90, 16, '123456789013', 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=640&q=80'),
('Chocolate Muffin', 'Bakery', 2.80, 12, '123456789014', 'https://images.unsplash.com/photo-1513104890138-7c749659a591?auto=format&fit=crop&w=640&q=80'),
('Avocado Toast', 'Food', 6.50, 9, '123456789015', 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?auto=format&fit=crop&w=640&q=80'),
('Fruit Smoothie', 'Beverages', 5.40, 20, '123456789016', 'https://images.unsplash.com/photo-1497534446932-c925b458314e?auto=format&fit=crop&w=640&q=80'),
('Room Service', 'Food', 7.20, 5, '123456789017', 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=640&q=80'),
('Cookies Pack', 'Bakery', 3.10, 14, '123456789018', 'https://images.unsplash.com/photo-1523986371872-9d3ba2e2f0b0?auto=format&fit=crop&w=640&q=80'),
('Tea Latte', 'Beverages', 3.90, 18, '123456789019', 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=640&q=80'),
('Sandwich', 'Food', 6.10, 10, '123456789020', 'https://images.unsplash.com/photo-1499028344343-cd173ffc68a9?auto=format&fit=crop&w=640&q=80'),
('Cold Brew', 'Beverages', 4.00, 12, '123456789021', 'https://images.unsplash.com/photo-1541701494587-cb58502866ab?auto=format&fit=crop&w=640&q=80');

-- Insert Sample Customers
INSERT INTO customers (name, phone, email, address, loyalty_points) VALUES
('Hana Mensah', '+233 20 123 4567', 'hana.mensah@example.com', '12 Koforidua St, Accra', 120),
('Kofi Boateng', '+233 24 987 6543', 'kofi.boateng@example.com', '34 Osu Rd, Accra', 80),
('Ama Owusu', '+233 27 555 1234', 'ama.owusu@example.com', '56 Ring Rd, Accra', 45),
('Kwame Addo', '+233 26 777 8901', 'kwame.addo@example.com', '78 Independence Ave, Accra', 95);

-- Insert Sample Transactions
INSERT INTO transactions (transaction_date, customer_id, cashier_id, total, payment_method, status) VALUES
('2026-04-05', 1, 1, 15.20, 'card', 'completed'),
('2026-04-05', 2, 3, 12.80, 'cash', 'completed'),
('2026-04-06', NULL, 3, 8.30, 'card', 'completed'),
('2026-04-06', 1, 1, 11.50, 'mobile', 'completed'),
('2026-04-07', NULL, 3, 13.70, 'cash', 'completed'),
('2026-04-07', 2, 1, 14.20, 'card', 'completed'),
('2026-04-08', NULL, 3, 8.10, 'card', 'completed'),
('2026-04-08', 1, 1, 13.90, 'cash', 'completed'),
('2026-04-09', 2, 3, 12.70, 'card', 'completed'),
('2026-04-09', NULL, 3, 17.20, 'mobile', 'completed'),
('2026-04-10', 1, 1, 14.50, 'card', 'completed'),
('2026-04-10', NULL, 3, 11.70, 'cash', 'completed'),
('2026-04-11', 2, 3, 9.20, 'card', 'completed'),
('2026-04-11', 1, 1, 16.40, 'mobile', 'completed'),
('2026-04-11', NULL, 3, 14.80, 'card', 'completed');

-- Insert Sample Transaction Items (for the first transaction as example)
INSERT INTO transaction_items (transaction_id, product_id, quantity, unit_price, subtotal) VALUES
(1, 1, 2, 3.50, 7.00),
(1, 4, 1, 6.50, 6.50),
(1, 27, 1, 3.20, 3.20),
(2, 2, 1, 4.90, 4.90),
(2, 3, 2, 2.80, 5.60);
