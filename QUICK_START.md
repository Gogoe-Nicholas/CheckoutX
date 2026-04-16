# QUICK START - DATABASE INTEGRATION CHECKLIST
## SOP POS System - 10-Minute Setup

### QUICK REFERENCE (Copy & Paste Commands)

---

## 1️⃣ CREATE DATABASE

```bash
mysql -u root -p < "c:\Nicky\Work\SOP web\backend\database.sql"
```

Verify:
```sql
mysql -u root -p
SHOW DATABASES;
USE sop_pos_system;
SHOW TABLES;
EXIT;
```

---

## 2️⃣ SETUP BACKEND (.env FILE)

Create file: `backend/.env`

Minimal content:
```
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=sop_pos_system
PORT=3001
JWT_SECRET=secret-key-change-in-production
```

⚠️ **Important:** Update `DB_PASSWORD` if your MySQL has a password

---

## 3️⃣ INSTALL DEPENDENCIES

```bash
cd backend
npm install
```

---

## 4️⃣ GENERATE HASHED PASSWORDS FOR DEMO ACCOUNT

```bash
node hash-passwords.js
```

**Copy the hashed values** - you'll need them in step 5.

---

## 5️⃣ INSERT DEMO ACCOUNTS TO DATABASE

```bash
mysql -u root -p sop_pos_system
```

Then execute (replace XXX with actual hashed passwords):

```sql
INSERT INTO users (username, password, name, role, email, phone, is_active) 
VALUES 
('admin', '$2b$10$PASTE_ADMIN_HASH_HERE', 'Admin User', 'Admin', 'admin@sop.com', '+233 20 000 0001', TRUE),
('manager', '$2b$10$PASTE_MANAGER_HASH_HERE', 'Manager User', 'Manager', 'manager@sop.com', '+233 20 000 0002', TRUE),
('cashier', '$2b$10$PASTE_CASHIER_HASH_HERE', 'Cashier User', 'Cashier', 'cashier@sop.com', '+233 20 000 0003', TRUE);

-- Verify
SELECT * FROM users;
EXIT;
```

---

## 6️⃣ SEED DEMO DATA (OPTIONAL)

```bash
mysql -u root -p sop_pos_system < "backend/seed-demo-data.sql"
```

⚠️ **First, edit `seed-demo-data.sql` and replace hashed password placeholders (same as step 5)**

Verify:
```sql
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM customers;
```

---

## 7️⃣ START BACKEND SERVER

```bash
cd backend
npm start
```

Expected output:
```
Connected to MySQL database
Server is running on port 3001
```

---

## 8️⃣ TEST LOGIN

In a new terminal:
```bash
curl -X POST http://localhost:3001/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"admin\",\"password\":\"admin123\"}"
```

Expected: Should return a JWT token ✅

---

## 9️⃣ TEST PRODUCTS

Get token from login response, then:
```bash
curl -X GET http://localhost:3001/api/products \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

Expected: Should return products list ✅

---

## 🔟 UPDATE FRONTEND

Edit `frontend/api-config.js`:

Change:
```javascript
const API_BASE_URL = 'http://localhost:5000/api';
```

To:
```javascript
const API_BASE_URL = 'http://localhost:3001/api';
```

---

## 🚀 START FRONTEND

```bash
cd frontend
python -m http.server 8000
# Then open: http://localhost:8000
```

Login with:
- **Username:** admin
- **Password:** admin123

---

## ✅ VERIFICATION CHECKLIST

- [ ] Database created and all tables visible
- [ ] `.env` file created with correct credentials
- [ ] Demo accounts inserted with hashed passwords
- [ ] Backend starts without errors
- [ ] Login returns JWT token
- [ ] Products endpoint returns data
- [ ] Frontend loads and login works
- [ ] Demo account credentials unchanged ✅

---

## 🆘 COMMON ISSUES

| Issue | Solution |
|-------|----------|
| "Database connection failed" | Check `.env` credentials, ensure MySQL is running |
| "Invalid credentials" on login | Verify hashed passwords were copied correctly |
| "Port already in use" | Change PORT in `.env` to 3002 or 3003 |
| "CORS error" | Restart backend, verify API_BASE_URL in frontend |
| "Products not loading" | Ensure you have valid JWT token, check API URL |

---

## 🔐 DEMO ACCOUNT CREDENTIALS (UNCHANGED)

```
Username: admin      Password: admin123     Role: Admin
Username: manager    Password: manager123   Role: Manager
Username: cashier    Password: cashier123   Role: Cashier
```

✅ **No credentials changed - original demo accounts preserved!**

---

## 📝 FILES CREATED/MODIFIED

- ✅ `backend/.env` - Created (config)
- ✅ `backend/seed-demo-data.sql` - Created (optional data)
- ✅ `backend/.env.example` - Created (reference)
- 📝 `frontend/api-config.js` - Modified (API URL)
- 🔧 `DATABASE_INTEGRATION_GUIDE.md` - Detailed guide

---

**Time to complete: ~10-15 minutes**  
**Last updated: April 14, 2026**
