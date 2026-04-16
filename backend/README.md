# SOP POS System Backend

A Node.js/Express backend API for a Point of Sale (POS) system.

## Features

- User authentication with JWT
- Product and inventory management
- Customer management
- Transaction processing
- Role-based access control (Admin, Manager, Cashier)
- Rate limiting for security

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Set up environment variables in `.env`:
   ```
   DB_HOST=localhost
   DB_USER=your_db_user
   DB_PASSWORD=your_db_password
   DB_NAME=sop_pos_system
   JWT_SECRET=your-secret-key
   PORT=3001
   ```

3. Set up the database:
   - Run `database.sql` to create tables
   - Run `seed-demo-data.sql` to populate sample data
   - Use `hash-passwords.js` to generate password hashes

4. Start the server:
   ```bash
   npm start
   ```

   Or for development:
   ```bash
   npm run dev
   ```

## API Endpoints

### Authentication
- `POST /api/auth/login` - User login

### Products
- `GET /api/products` - Get all products
- `POST /api/products` - Create product (Admin/Manager)
- `PUT /api/products/:id` - Update product (Admin/Manager)
- `DELETE /api/products/:id` - Delete product (Admin)
- `PUT /api/products/:id/stock` - Update stock

### Customers
- `GET /api/customers` - Get all customers
- `POST /api/customers` - Create customer
- `PUT /api/customers/:id` - Update customer
- `DELETE /api/customers/:id` - Delete customer (Admin)

### Transactions
- `GET /api/sales` - Get transactions
- `POST /api/sales` - Create transaction

### Admin
- `GET /api/users` - Get users (Admin)
- `GET /api/settings` - Get system settings
- `GET /api/dashboard` - Get dashboard statistics

## Database Schema

The system uses MySQL with the following main tables:
- `users` - System users
- `products` - Product catalog
- `customers` - Customer information
- `transactions` - Sales transactions
- `transaction_items` - Transaction details
- `system_settings` - System configuration</content>
<parameter name="filePath">c:\Nicky\Work\SOP web\backend\README.md