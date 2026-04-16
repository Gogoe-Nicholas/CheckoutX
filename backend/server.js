const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3001;

// Middleware
app.use(cors());
app.use(express.json());

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again later.'
});
app.use('/api/', limiter);

// Stricter rate limiting for auth endpoints
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 5, // limit each IP to 5 login attempts per windowMs
  message: 'Too many login attempts, please try again later.'
});
app.use('/api/auth/login', authLimiter);

// Database connection
const dbConfig = {
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'pos_system'
};

let db;

// Initialize database connection
async function initializeDatabase() {
  try {
    db = await mysql.createConnection(dbConfig);
    console.log('Connected to MySQL database');
  } catch (error) {
    console.error('Database connection failed:', error);
    process.exit(1);
  }
}

// Authentication middleware
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) return res.status(401).json({ error: 'Access token required' });

  jwt.verify(token, process.env.JWT_SECRET || 'your-secret-key', (err, user) => {
    if (err) return res.status(403).json({ error: 'Invalid token' });
    req.user = user;
    next();
  });
};

// Routes

// Login
app.post('/api/auth/login', async (req, res) => {
  try {
    const { username, password } = req.body;

    const [users] = await db.execute(
      'SELECT id, username, password, role, name FROM users WHERE username = ?',
      [username]
    );

    if (users.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = users[0];
    const validPassword = await bcrypt.compare(password, user.password);

    if (!validPassword) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = jwt.sign(
      { id: user.id, username: user.username, role: user.role },
      process.env.JWT_SECRET || 'your-secret-key',
      { expiresIn: '8h' }
    );

    res.json({
      token,
      user: {
        id: user.id,
        username: user.username,
        name: user.name,
        role: user.role
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get products
app.get('/api/products', authenticateToken, async (req, res) => {
  try {
    const [products] = await db.execute(
      'SELECT * FROM products ORDER BY name'
    );
    res.json(products);
  } catch (error) {
    console.error('Get products error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get customers
app.get('/api/customers', authenticateToken, async (req, res) => {
  try {
    const [customers] = await db.execute(
      'SELECT * FROM customers ORDER BY name'
    );
    res.json(customers);
  } catch (error) {
    console.error('Get customers error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Create sale
app.post('/api/sales', authenticateToken, async (req, res) => {
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();

    const { customerId, items, paymentMethod } = req.body;
    const userId = req.user.id;

    // Calculate total
    let totalAmount = 0;
    for (const item of items) {
      const [products] = await connection.execute(
        'SELECT price, stock FROM products WHERE id = ?',
        [item.productId]
      );

      if (products.length === 0) {
        throw new Error(`Product ${item.productId} not found`);
      }

      if (products[0].stock < item.quantity) {
        throw new Error(`Insufficient stock for product ${item.productId}`);
      }

      totalAmount += products[0].price * item.quantity;
    }

    // Create transaction
    const [transactionResult] = await connection.execute(
      'INSERT INTO transactions (customer_id, cashier_id, total, payment_method) VALUES (?, ?, ?, ?)',
      [customerId || null, userId, totalAmount, paymentMethod]
    );

    const transactionId = transactionResult.insertId;

    // Add transaction items and update inventory
    for (const item of items) {
      const [products] = await connection.execute(
        'SELECT price FROM products WHERE id = ?',
        [item.productId]
      );

      // Insert transaction item
      await connection.execute(
        'INSERT INTO transaction_items (transaction_id, product_id, quantity, unit_price, subtotal) VALUES (?, ?, ?, ?, ?)',
        [transactionId, item.productId, item.quantity, products[0].price, products[0].price * item.quantity]
      );

      // Update product stock
      await connection.execute(
        'UPDATE products SET stock = stock - ? WHERE id = ?',
        [item.quantity, item.productId]
      );

      // Record inventory transaction (assuming table exists or will be added)
      // await connection.execute(
      //   'INSERT INTO inventory_transactions (product_id, transaction_type, quantity, user_id) VALUES (?, ?, ?, ?)',
      //   [item.productId, 'sale', -item.quantity, userId]
      // );
    }

    await connection.commit();
    res.json({ id: transactionId, totalAmount });
  } catch (error) {
    await connection.rollback();
    console.error('Create sale error:', error);
    res.status(500).json({ error: error.message || 'Internal server error' });
  } finally {
    connection.release();
  }
});

// Get sales/transactions
app.get('/api/sales', authenticateToken, async (req, res) => {
  try {
    const [transactions] = await db.execute(`
      SELECT t.*, c.name as customer_name, u.name as user_name
      FROM transactions t
      LEFT JOIN customers c ON t.customer_id = c.id
      LEFT JOIN users u ON t.cashier_id = u.id
      ORDER BY t.created_at DESC
      LIMIT 100
    `);
    res.json(transactions);
  } catch (error) {
    console.error('Get sales error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get users (admin only)
app.get('/api/users', authenticateToken, async (req, res) => {
  if (req.user.role !== 'Admin') {
    return res.status(403).json({ error: 'Admin access required' });
  }

  try {
    const [users] = await db.execute(
      'SELECT id, username, name, role, email, phone, is_active, created_at FROM users ORDER BY name'
    );
    res.json(users);
  } catch (error) {
    console.error('Get users error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Create product (admin/manager)
app.post('/api/products', authenticateToken, async (req, res) => {
  if (!['Admin', 'Manager'].includes(req.user.role)) {
    return res.status(403).json({ error: 'Insufficient permissions' });
  }

  try {
    const { name, category, price, stock, barcode, image_url } = req.body;

    const [result] = await db.execute(
      'INSERT INTO products (name, category, price, stock, barcode, image_url) VALUES (?, ?, ?, ?, ?, ?)',
      [name, category, price, stock || 0, barcode, image_url]
    );

    res.json({ id: result.insertId, message: 'Product created successfully' });
  } catch (error) {
    console.error('Create product error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update product (admin/manager)
app.put('/api/products/:id', authenticateToken, async (req, res) => {
  if (!['Admin', 'Manager'].includes(req.user.role)) {
    return res.status(403).json({ error: 'Insufficient permissions' });
  }

  try {
    const { id } = req.params;
    const { name, category, price, stock, barcode, image_url } = req.body;

    await db.execute(
      'UPDATE products SET name = ?, category = ?, price = ?, stock = ?, barcode = ?, image_url = ? WHERE id = ?',
      [name, category, price, stock, barcode, image_url, id]
    );

    res.json({ message: 'Product updated successfully' });
  } catch (error) {
    console.error('Update product error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Create customer
app.post('/api/customers', authenticateToken, async (req, res) => {
  try {
    const { name, phone, email, address } = req.body;

    const [result] = await db.execute(
      'INSERT INTO customers (name, phone, email, address) VALUES (?, ?, ?, ?)',
      [name, phone, email, address]
    );

    res.json({ id: result.insertId, message: 'Customer created successfully' });
  } catch (error) {
    console.error('Create customer error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update customer
app.put('/api/customers/:id', authenticateToken, async (req, res) => {
  try {
    const { id } = req.params;
    const { name, phone, email, address } = req.body;

    await db.execute(
      'UPDATE customers SET name = ?, phone = ?, email = ?, address = ? WHERE id = ?',
      [name, phone, email, address, id]
    );

    res.json({ message: 'Customer updated successfully' });
  } catch (error) {
    console.error('Update customer error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get dashboard statistics
app.get('/api/dashboard', authenticateToken, async (req, res) => {
  try {
    // Get total sales today
    const [todaySales] = await db.execute(`
      SELECT SUM(total) as total_sales, COUNT(*) as transaction_count
      FROM transactions
      WHERE DATE(created_at) = CURDATE()
    `);

    // Get total products
    const [productCount] = await db.execute('SELECT COUNT(*) as count FROM products');

    // Get low stock products
    const [lowStock] = await db.execute(`
      SELECT COUNT(*) as count FROM products WHERE stock <= 10
    `);

    // Get total customers
    const [customerCount] = await db.execute('SELECT COUNT(*) as count FROM customers');

    res.json({
      todaySales: todaySales[0].total_sales || 0,
      transactionCount: todaySales[0].transaction_count || 0,
      productCount: productCount[0].count,
      lowStockCount: lowStock[0].count,
      customerCount: customerCount[0].count
    });
  } catch (error) {
    console.error('Get dashboard error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Initialize and start server
initializeDatabase().then(() => {
  app.listen(PORT, () => {
    console.log(`POS API server running on port ${PORT}`);
  });
});