// Run: node seed_user.js
// Creates sample user hasan@gmail.com / 123456 in the database.
require('dotenv').config();
const bcrypt = require('bcryptjs');
const db = require('./db');

async function seed() {
  const email = 'hasan@gmail.com';
  const password = '123456';
  const name = 'Hasan';

  const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
  if (existing.length) {
    console.log(`✅ User ${email} already exists (id=${existing[0].id}) — nothing to do.`);
    process.exit(0);
  }

  const hash = await bcrypt.hash(password, 10);
  const [result] = await db.query(
    'INSERT INTO users (name, email, password) VALUES (?, ?, ?)',
    [name, email, hash]
  );
  const userId = result.insertId;
  console.log(`✅ Created user: ${email} (id=${userId})`);
  console.log(`   Password: ${password}`);

  // Seed sample customers for this user
  await db.query(`
    INSERT INTO customers (user_id, name, phone, city, address) VALUES
    (?, 'City Pharmacy',          '0300-1234567', 'Lahore',     'Main Boulevard, Gulberg'),
    (?, 'Al-Shifa Medical Store', '0301-2345678', 'Karachi',    'Tariq Road, PECHS'),
    (?, 'Medicare Chemist',       '0302-3456789', 'Islamabad',  'Blue Area, F-7 Markaz'),
    (?, 'Health Plus Pharmacy',   '0303-4567890', 'Rawalpindi', 'Murree Road, Saddar'),
    (?, 'Life Care Pharmacy',     '0304-5678901', 'Peshawar',   'Hayatabad Phase 1')
  `, [userId, userId, userId, userId, userId]);
  console.log('✅ Seeded 5 sample customers.');

  process.exit(0);
}

seed().catch(err => {
  console.error('❌ Seed failed:', err.message);
  process.exit(1);
});
