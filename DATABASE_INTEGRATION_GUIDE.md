# DATABASE SETUP & INTEGRATION GUIDE
## SOP POS System - Complete Setup Without Changing Demo Account

---

## TABLE OF CONTENTS
1. [Prerequisites](#prerequisites)
2. [Step 1: Database Creation](#step-1-database-creation)
3. [Step 2: Backend Configuration](#step-2-backend-configuration)
4. [Step 3: Hash and Seed Demo Account](#step-3-hash-and-seed-demo-account)
5. [Step 4: Seed Additional Data](#step-4-seed-additional-data)
6. [Step 5: Frontend Integration](#step-5-frontend-integration)
7. [Step 6: Testing & Verification](#step-6-testing--verification)
8. [Troubleshooting](#troubleshooting)

---

## PREREQUISITES

### Required Software:
- **MySQL Server** (version 5.7 or higher)
- **Node.js** (version 14 or higher)
- **npm** (comes with Node.js)

### Installation Verification:
```bash
mysql --version
node --version
npm --version
```

---

## STEP 1: DATABASE CREATION

### 1.1 Connect to MySQL
```bash
mysql -u root -p
```
*Enter your MySQL root password when prompted*

### 1.2 Create Database from SQL File
```sql
-- At MySQL prompt, execute:
SOURCE c:\Nicky\Work\SOP web\backend\database.sql;

-- Or use command line:
mysql -u root -p < "c:\Nicky\Work\SOP web\backend\database.sql"
```

### 1.3 Verify Database Creation
```sql
SHOW DATABASES;
USE sop_pos_system;
SHOW TABLES;
```

**Expected output:** Should display all tables (users, products, customers, transactions, etc.)

### 1.4 Check Table Structure
```sql
DESC users;
DESC products;
DESC customers;
```

---

## STEP 2: BACKEND CONFIGURATION

### 2.1 Create `.env` File
Create a new file in `backend/` directory named `.env`:

```
# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password_here
DB_NAME=sop_pos_system

# Server Configuration
PORT=3001

# JWT Secret (change this to a secure value)
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
```

**⚠️ IMPORTANT:** Replace `your_mysql_password_here` with your actual MySQL root password.

### 2.2 Install Backend Dependencies
```bash
cd backend
npm install
```

Expected packages installed:
- express
- mysql2
- cors
- bcrypt
- jsonwebtoken
- dotenv
- express-rate-limit
- nodemon (dev only)

### 2.3 Verify Backend Files
Ensure these files exist in `backend/`:
- ✅ `server.js` - Main server file
- ✅ `package.json` - Dependencies
- ✅ `database.sql` - Database schema
- ✅ `hash-passwords.js` - Password hashing utility
- ✅ `.env` - Configuration (you just created)

---

## STEP 3: HASH AND SEED DEMO ACCOUNT

### 3.1 Generate Hashed Passwords
The three demo accounts need hashed passwords for security. Use the provided script:

```bash
cd backend
node hash-passwords.js
```

**Example Output:**
```
Hashed Passwords for Database:
===============================
admin: '$2b$10$...'
manager: '$2b$10$...'
cashier: '$2b$10$...'

Update your database with these hashed passwords:
UPDATE users SET password = '[hashed_password]' WHERE username = '[username]';
```

### 3.2 Insert Demo User Accounts (NO PASSWORD CHANGE)
**Connect to MySQL and execute:**

```sql
USE sop_pos_system;

-- Admin Account (password: admin123)
INSERT INTO users (username, password, name, role, email, phone, is_active) 
VALUES ('admin', '$2b$10$abcdef...', 'Admin User', 'Admin', 'admin@sop.com', '+233 20 000 0001', TRUE);

-- Manager Account (password: manager123)
INSERT INTO users (username, password, name, role, email, phone, is_active) 
VALUES ('manager', '$2b$10$ghijkl...', 'Manager User', 'Manager', 'manager@sop.com', '+233 20 000 0002', TRUE);

-- Cashier Account (password: cashier123)
INSERT INTO users (username, password, name, role, email, phone, is_active) 
VALUES ('cashier', '$2b$10$mnopqr...', 'Cashier User', 'Cashier', 'cashier@sop.com', '+233 20 000 0003', TRUE);
```

**⚠️ CRITICAL:** Copy the actual hashed password values from Step 3.1 output, not the placeholders above.

### 3.3 Verify Demo Accounts
```sql
SELECT id, username, name, role, is_active FROM users;
```

Expected output:
```
| id | username | name          | role   | is_active |
|----|----------|---------------|--------|-----------|
| 1  | admin    | Admin User    | Admin  |    1      |
| 2  | manager  | Manager User  | Manager|    1      |
| 3  | cashier  | Cashier User  | Cashier|    1      |
```

---

## STEP 4: SEED ADDITIONAL DATA

### 4.1 Insert System Settings
```sql
INSERT INTO system_settings 
(business_name, receipt_footer, default_tax_rate, low_stock_threshold, 
 enable_stock_alerts, enable_split_payments, currency) 
VALUES 
('SOP Cafe & Restaurant', 'Thank you for your business!', 5.00, 10, TRUE, TRUE, 'USD');
```

### 4.2 Insert Sample Products
Copy and execute the following (or create a separate SQL file):

```sql
INSERT INTO products (name, category, price, stock, barcode) VALUES
('Espresso', 'Beverages', 3.50, 50, '123456789001'),
('Iced Latte', 'Beverages', 4.90, 35, '123456789002'),
('Chocolate Muffin', 'Bakery', 2.80, 25, '123456789003'),
('Avocado Toast', 'Food', 6.50, 20, '123456789004'),
('Fruit Smoothie', 'Beverages', 5.40, 30, '123456789005');
```

### 4.3 Insert Sample Customers
```sql
INSERT INTO customers (name, phone, email, address, loyalty_points) VALUES
('Hana Mensah', '+233 20 123 4567', 'hana.mensah@example.com', '12 Koforidua St, Accra', 120),
('Kofi Boateng', '+233 24 987 6543', 'kofi.boateng@example.com', '34 Osu Rd, Accra', 80);
```

### 4.4 Verify Data Insertion
```sql
SELECT COUNT(*) as total_products FROM products;
SELECT COUNT(*) as total_customers FROM customers;
SELECT COUNT(*) as total_users FROM users;
```

---

## STEP 5: FRONTEND INTEGRATION

### 5.1 Update API Configuration
**File:** `frontend/api-config.js`

Update the API base URL to match your backend:

```javascript
const API_BASE_URL = 'http://localhost:3001/api';
```

**Note:** The current file has port 5000, change it to 3001 (or your server port from `.env`).

### 5.2 Update Frontend Login Credentials (OPTIONAL)
**File:** `frontend/script.js`

The demo users array in `script.js` is for frontend reference only. Keep it as-is:

```javascript
const demoUsers = [
  { name: 'Admin', username: 'admin', password: 'admin123', role: 'Admin' },
  { name: 'Manager', username: 'manager', password: 'manager123', role: 'Manager' },
  { name: 'Cashier', username: 'cashier', password: 'cashier123', role: 'Cashier' }
];
```

**✅ NO CHANGES NEEDED** - Credentials remain the same.

### 5.3 Verify Frontend Files
Ensure these files exist in `frontend/`:
- ✅ `index.html` - Main UI
- ✅ `script.js` - Frontend logic
- ✅ `api-config.js` - API endpoints
- ✅ `styles.css` - Styling

---

## STEP 6: TESTING & VERIFICATION

### 6.1 Start the Backend Server
```bash
# From backend directory
cd backend
npm start
```

**Expected output:**
```
Connected to MySQL database
Server is running on port 3001
```

### 6.2 Test Database Connection
Open a new terminal and test the login endpoint:

```bash
curl -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
```

**Expected response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "username": "admin",
    "name": "Admin User",
    "role": "Admin"
  }
}
```

### 6.3 Test with Other Demo Accounts
```bash
# Manager login
curl -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"manager\",\"password\":\"manager123\"}"

# Cashier login
curl -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"cashier\",\"password\":\"cashier123\"}"
```

### 6.4 Test Get Products Endpoint
First get a token from login, then:

```bash
curl -X GET http://localhost:3001/api/products \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

**Expected response:**
```json
[
  {
    "id": 1,
    "name": "Espresso",
    "category": "Beverages",
    "price": 3.50,
    "stock": 50,
    "barcode": "123456789001"
  },
  ...
]
```

### 6.5 Open Frontend in Browser
```bash
# Start a simple HTTP server in frontend directory
cd frontend
python -m http.server 8000
# Or use any other local server
```

Then open: `http://localhost:8000`

Try logging in with:
- **Username:** admin
- **Password:** admin123

---

## TROUBLESHOOTING

### Issue 1: "Database connection failed"
**Solution:**
1. Verify MySQL is running: `mysql -u root -p`
2. Check `.env` file has correct credentials
3. Verify database exists: `SHOW DATABASES;`
4. Restart backend: `npm start`

### Issue 2: "Invalid credentials" on login
**Solution:**
1. Verify demo accounts exist: `SELECT * FROM users;`
2. Verify password hashes were inserted correctly
3. Check password hashing: Run `node hash-passwords.js` again
4. Ensure you copied the full hashed password (with `$2b$10$...`)

### Issue 3: "CORS error" when accessing from frontend
**Solution:**
1. Verify backend has `cors()` middleware (check `server.js`)
2. Check frontend API URL matches backend port
3. Restart backend server
4. Clear browser cache and cookies

### Issue 4: "Products not loading"
**Solution:**
1. Verify products exist: `SELECT COUNT(*) FROM products;`
2. Ensure you have valid JWT token from login
3. Check browser console for detailed errors
4. Verify `api-config.js` has correct endpoint URLs

### Issue 5: "Port already in use"
**Solution:**
1. Change port in `.env` file (e.g., `PORT=3002`)
2. Or kill process using the port:
   ```bash
   # Windows (PowerShell)
   Get-Process -Id (Get-NetTCPConnection -LocalPort 3001).OwningProcess | Stop-Process
   ```

### Issue 6: "MySQL authentication failed"
**Solution:**
1. Verify credentials in `.env` match your MySQL setup
2. Test MySQL connection directly:
   ```bash
   mysql -h localhost -u root -p
   ```
3. If password is empty, leave it blank in `.env`:
   ```
   DB_PASSWORD=
   ```

---

## BACKUP & MAINTENANCE

### Regular Backups
```bash
# Backup database
mysqldump -u root -p sop_pos_system > backup.sql

# Restore from backup
mysql -u root -p sop_pos_system < backup.sql
```

### Reset to Demo State
If you want to reset the database to initial state:
```bash
mysql -u root -p sop_pos_system < "c:\Nicky\Work\SOP web\backend\database.sql"
```

Then re-seed demo accounts and data (Steps 3-4).

---

## SUMMARY CHECKLIST

- [ ] MySQL Server installed and running
- [ ] Database created from `database.sql`
- [ ] `.env` file created with correct credentials
- [ ] Backend dependencies installed (`npm install`)
- [ ] Demo passwords hashed and stored
- [ ] Demo account credentials verified in database
- [ ] Sample data inserted (products, customers, system settings)
- [ ] `api-config.js` updated with correct backend URL
- [ ] Backend server started successfully
- [ ] Login endpoint tested and working
- [ ] Products endpoint tested and working
- [ ] Frontend can access backend API
- [ ] Demo accounts work with original credentials

---

## NEXT STEPS

1. **Development:** Start building additional features
2. **Testing:** Run comprehensive integration tests
3. **Deployment:** When ready, deploy to production server
4. **Monitoring:** Set up error logging and monitoring
5. **Security:** Change JWT_SECRET in production

---

**Created:** April 14, 2026  
**Version:** 1.0  
**Last Updated:** April 14, 2026
