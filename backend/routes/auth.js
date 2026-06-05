const router = require('express').Router();
const { body, validationResult } = require('express-validator');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');
const verifyToken = require('../middleware/auth');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(422).json({ success: false, errors: errors.array() });
  next();
};

function signToken(user) {
  return jwt.sign(
    { uid: user.id.toString(), email: user.email, name: user.name },
    process.env.JWT_SECRET,
    { expiresIn: '30d' }
  );
}

// POST /api/auth/register
router.post('/register',
  body('name').trim().notEmpty().withMessage('Name is required'),
  body('email').isEmail().normalizeEmail().withMessage('Valid email required'),
  body('password').isLength({ min: 6 }).withMessage('Password must be at least 6 characters'),
  validate,
  async (req, res) => {
    try {
      const { name, email, password } = req.body;
      const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
      if (existing.length) {
        return res.status(409).json({ success: false, message: 'An account with this email already exists.' });
      }
      const hash = await bcrypt.hash(password, 10);
      const [result] = await db.query(
        'INSERT INTO users (name, email, password) VALUES (?, ?, ?)',
        [name, email, hash]
      );
      const userId = result.insertId;

      // Seed sample medicines once (shared catalog — only if table is empty)
      const [[{ cnt }]] = await db.query('SELECT COUNT(*) as cnt FROM medicines');
      if (cnt === 0) {
        await db.query(`
          INSERT INTO medicines (name, price, category, unit, manufacturer, stock_qty, min_stock_level) VALUES
          ('Panadol 500mg',        15,  'Analgesic',              'tablet',  'GlaxoSmithKline', 500, 50),
          ('Disprin 300mg',         8,  'Analgesic',              'tablet',  'Reckitt Benckiser',300, 30),
          ('Brufen 400mg',         20,  'Anti-Inflammatory',      'tablet',  'Abbott',           400, 40),
          ('Voltaren 50mg',        25,  'Anti-Inflammatory',      'tablet',  'Novartis',         200, 20),
          ('Augmentin 625mg',      85,  'Antibiotic',             'tablet',  'GlaxoSmithKline',  300, 30),
          ('Amoxil 500mg',         45,  'Antibiotic',             'capsule', 'GlaxoSmithKline',  400, 40),
          ('Flagyl 400mg',         15,  'Antibiotic',             'tablet',  'Sanofi',           250, 25),
          ('Ventolin Inhaler',    120,  'Respiratory',            'inhaler', 'GlaxoSmithKline',  100, 10),
          ('Theo-Asthalin 100mg',  45,  'Respiratory',            'tablet',  'Cipla',            150, 15),
          ('Metformin 500mg',      12,  'Antidiabetic',           'tablet',  'Merck',            500, 50),
          ('Glibenclamide 5mg',    10,  'Antidiabetic',           'tablet',  'Various',          300, 30),
          ('Atenolol 50mg',        15,  'Cardiovascular',         'tablet',  'AstraZeneca',      400, 40),
          ('Amlodipine 5mg',       18,  'Cardiovascular',         'tablet',  'Pfizer',           350, 35),
          ('Cetirizine 10mg',      10,  'Antihistamine',          'tablet',  'UCB',              500, 50),
          ('Loratadine 10mg',      12,  'Antihistamine',          'tablet',  'Schering',         400, 40),
          ('Omeprazole 20mg',      15,  'Antacid',                'capsule', 'AstraZeneca',      600, 60),
          ('Lansoprazole 30mg',    20,  'Antacid',                'capsule', 'Takeda',           300, 30),
          ('Vitamin C 500mg',      25,  'Vitamins & Supplements', 'tablet',  'Berocca',          700, 70),
          ('Calcium + D3',         35,  'Vitamins & Supplements', 'tablet',  'Various',          400, 40),
          ('Cough Syrup 120ml',    65,  'Cough & Cold',           'syrup',   'Various',          200, 20)
        `);
      }

      // Seed sample customers for this user
      await db.query(`
        INSERT INTO customers (user_id, name, phone, city, address) VALUES
        (?, 'City Pharmacy',          '0300-1234567', 'Lahore',     'Main Boulevard, Gulberg'),
        (?, 'Al-Shifa Medical Store', '0301-2345678', 'Karachi',    'Tariq Road, PECHS'),
        (?, 'Medicare Chemist',       '0302-3456789', 'Islamabad',  'Blue Area, F-7 Markaz'),
        (?, 'Health Plus Pharmacy',   '0303-4567890', 'Rawalpindi', 'Murree Road, Saddar'),
        (?, 'Life Care Pharmacy',     '0304-5678901', 'Peshawar',   'Hayatabad Phase 1')
      `, [userId, userId, userId, userId, userId]);

      const user = { id: userId, name, email, daily_target: 0 };
      const token = signToken(user);
      res.status(201).json({ success: true, data: { token, user } });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// POST /api/auth/login
router.post('/login',
  body('email').isEmail().normalizeEmail().withMessage('Valid email required'),
  body('password').notEmpty().withMessage('Password is required'),
  validate,
  async (req, res) => {
    try {
      const { email, password } = req.body;
      const [rows] = await db.query('SELECT * FROM users WHERE email = ?', [email]);
      if (!rows.length) {
        return res.status(401).json({ success: false, message: 'Incorrect email or password.' });
      }
      const user = rows[0];
      const valid = await bcrypt.compare(password, user.password);
      if (!valid) {
        return res.status(401).json({ success: false, message: 'Incorrect email or password.' });
      }
      // Seed sample customers if this user has none (e.g. accounts created before seeding was added)
      const [[{ custCnt }]] = await db.query('SELECT COUNT(*) as custCnt FROM customers WHERE user_id = ?', [user.id]);
      if (custCnt === 0) {
        await db.query(`
          INSERT INTO customers (user_id, name, phone, city, address) VALUES
          (?, 'City Pharmacy',          '0300-1234567', 'Lahore',     'Main Boulevard, Gulberg'),
          (?, 'Al-Shifa Medical Store', '0301-2345678', 'Karachi',    'Tariq Road, PECHS'),
          (?, 'Medicare Chemist',       '0302-3456789', 'Islamabad',  'Blue Area, F-7 Markaz'),
          (?, 'Health Plus Pharmacy',   '0303-4567890', 'Rawalpindi', 'Murree Road, Saddar'),
          (?, 'Life Care Pharmacy',     '0304-5678901', 'Peshawar',   'Hayatabad Phase 1')
        `, [user.id, user.id, user.id, user.id, user.id]);
      }

      // Seed medicines if shared catalog is empty
      const [[{ medCnt }]] = await db.query('SELECT COUNT(*) as medCnt FROM medicines');
      if (medCnt === 0) {
        await db.query(`
          INSERT INTO medicines (name, price, category, unit, manufacturer, stock_qty, min_stock_level) VALUES
          ('Panadol 500mg',        15,  'Analgesic',              'tablet',  'GlaxoSmithKline',  500, 50),
          ('Disprin 300mg',         8,  'Analgesic',              'tablet',  'Reckitt Benckiser',300, 30),
          ('Brufen 400mg',         20,  'Anti-Inflammatory',      'tablet',  'Abbott',           400, 40),
          ('Voltaren 50mg',        25,  'Anti-Inflammatory',      'tablet',  'Novartis',         200, 20),
          ('Augmentin 625mg',      85,  'Antibiotic',             'tablet',  'GlaxoSmithKline',  300, 30),
          ('Amoxil 500mg',         45,  'Antibiotic',             'capsule', 'GlaxoSmithKline',  400, 40),
          ('Flagyl 400mg',         15,  'Antibiotic',             'tablet',  'Sanofi',           250, 25),
          ('Ventolin Inhaler',    120,  'Respiratory',            'inhaler', 'GlaxoSmithKline',  100, 10),
          ('Theo-Asthalin 100mg',  45,  'Respiratory',            'tablet',  'Cipla',            150, 15),
          ('Metformin 500mg',      12,  'Antidiabetic',           'tablet',  'Merck',            500, 50),
          ('Glibenclamide 5mg',    10,  'Antidiabetic',           'tablet',  'Various',          300, 30),
          ('Atenolol 50mg',        15,  'Cardiovascular',         'tablet',  'AstraZeneca',      400, 40),
          ('Amlodipine 5mg',       18,  'Cardiovascular',         'tablet',  'Pfizer',           350, 35),
          ('Cetirizine 10mg',      10,  'Antihistamine',          'tablet',  'UCB',              500, 50),
          ('Loratadine 10mg',      12,  'Antihistamine',          'tablet',  'Schering',         400, 40),
          ('Omeprazole 20mg',      15,  'Antacid',                'capsule', 'AstraZeneca',      600, 60),
          ('Lansoprazole 30mg',    20,  'Antacid',                'capsule', 'Takeda',           300, 30),
          ('Vitamin C 500mg',      25,  'Vitamins & Supplements', 'tablet',  'Berocca',          700, 70),
          ('Calcium + D3',         35,  'Vitamins & Supplements', 'tablet',  'Various',          400, 40),
          ('Cough Syrup 120ml',    65,  'Cough & Cold',           'syrup',   'Various',          200, 20)
        `);
      }

      const token = signToken(user);
      res.json({
        success: true,
        data: {
          token,
          user: { id: user.id, name: user.name, email: user.email, daily_target: user.daily_target }
        }
      });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// GET /api/auth/me — protected
router.get('/me', verifyToken, async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT id, name, email, daily_target, created_at FROM users WHERE id = ?',
      [req.uid]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'User not found' });
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// PUT /api/auth/profile — protected
router.put('/profile', verifyToken,
  body('name').trim().notEmpty().withMessage('Name is required'),
  validate,
  async (req, res) => {
    try {
      const { name, daily_target = 0 } = req.body;
      await db.query(
        'UPDATE users SET name = ?, daily_target = ?, updated_at = NOW() WHERE id = ?',
        [name, daily_target, req.uid]
      );
      res.json({ success: true, message: 'Profile updated' });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PUT /api/auth/change-password — protected
router.put('/change-password', verifyToken,
  body('current_password').notEmpty().withMessage('Current password required'),
  body('new_password').isLength({ min: 6 }).withMessage('New password must be at least 6 characters'),
  validate,
  async (req, res) => {
    try {
      const [rows] = await db.query('SELECT password FROM users WHERE id = ?', [req.uid]);
      if (!rows.length) return res.status(404).json({ success: false, message: 'User not found' });
      const valid = await bcrypt.compare(req.body.current_password, rows[0].password);
      if (!valid) return res.status(401).json({ success: false, message: 'Current password is incorrect.' });
      const hash = await bcrypt.hash(req.body.new_password, 10);
      await db.query('UPDATE users SET password = ?, updated_at = NOW() WHERE id = ?', [hash, req.uid]);
      res.json({ success: true, message: 'Password changed successfully' });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

module.exports = router;
