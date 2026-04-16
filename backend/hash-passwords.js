const bcrypt = require('bcrypt');

async function hashPasswords() {
  const saltRounds = 10;

  const passwords = {
    admin: 'admin123',
    manager: 'manager123',
    cashier: 'cashier123'
  };

  console.log('Hashed Passwords for Database:');
  console.log('===============================');

  for (const [username, password] of Object.entries(passwords)) {
    const hashed = await bcrypt.hash(password, saltRounds);
    console.log(`${username}: '${hashed}'`);
  }

  console.log('\nUpdate your database with these hashed passwords:');
  console.log('UPDATE users SET password = \'[hashed_password]\' WHERE username = \'[username]\';');
}

hashPasswords();