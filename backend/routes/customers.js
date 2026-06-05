const router = require('express').Router();
const { body, param, validationResult } = require('express-validator');
const db = require('../db');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(422).json({ success: false, errors: errors.array() });
  next();
};

// GET /api/customers - list all for current user
router.get('/', async (req, res) => {
  try {
    const search = req.query.q || '';
    const city = req.query.city || '';
    let where = 'WHERE user_id = ? AND is_active = 1';
    const params = [req.uid];

    if (search) {
      where += ' AND (name LIKE ? OR phone LIKE ? OR contact_person LIKE ?)';
      params.push(`%${search}%`, `%${search}%`, `%${search}%`);
    }
    if (city) {
      where += ' AND city = ?';
      params.push(city);
    }

    const [rows] = await db.query(
      `SELECT * FROM customers ${where} ORDER BY name ASC`, params
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/customers/:id
router.get('/:id', param('id').isInt(), validate, async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM customers WHERE id = ? AND user_id = ?',
      [req.params.id, req.uid]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'Customer not found' });
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/customers/:id/orders - order history
router.get('/:id/orders', param('id').isInt(), validate, async (req, res) => {
  try {
    const [orders] = await db.query(
      `SELECT o.*,
        (SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id) AS item_count
       FROM orders o
       WHERE o.customer_id = ? AND o.user_id = ?
       ORDER BY o.created_at DESC LIMIT 50`,
      [req.params.id, req.uid]
    );
    res.json({ success: true, data: orders });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST /api/customers - create
router.post('/',
  body('name').trim().notEmpty().withMessage('Name is required'),
  body('phone').optional().trim(),
  body('address').optional().trim(),
  body('city').optional().trim(),
  body('contact_person').optional().trim(),
  body('credit_limit').optional().isFloat({ min: 0 }),
  body('notes').optional().trim(),
  validate,
  async (req, res) => {
    const {
      name, phone = '', address = '', city = '',
      contact_person = '', credit_limit = 0, notes = ''
    } = req.body;
    try {
      const [result] = await db.query(
        `INSERT INTO customers (user_id, name, phone, address, city, contact_person, credit_limit, notes, is_active)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1)`,
        [req.uid, name, phone, address, city, contact_person, credit_limit, notes]
      );
      const [rows] = await db.query('SELECT * FROM customers WHERE id = ?', [result.insertId]);
      res.status(201).json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PUT /api/customers/:id - update
router.put('/:id',
  param('id').isInt(),
  body('name').trim().notEmpty().withMessage('Name is required'),
  validate,
  async (req, res) => {
    const { name, phone, address, city, contact_person, credit_limit, notes } = req.body;
    try {
      const [existing] = await db.query(
        'SELECT id FROM customers WHERE id = ? AND user_id = ?', [req.params.id, req.uid]
      );
      if (!existing.length) return res.status(404).json({ success: false, message: 'Customer not found' });

      await db.query(
        `UPDATE customers SET name=?, phone=?, address=?, city=?, contact_person=?,
         credit_limit=?, notes=?, updated_at=NOW() WHERE id=?`,
        [name, phone, address, city, contact_person, credit_limit, notes, req.params.id]
      );
      const [rows] = await db.query('SELECT * FROM customers WHERE id = ?', [req.params.id]);
      res.json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// DELETE /api/customers/:id - soft delete
router.delete('/:id', param('id').isInt(), validate, async (req, res) => {
  try {
    const [existing] = await db.query(
      'SELECT id FROM customers WHERE id = ? AND user_id = ?', [req.params.id, req.uid]
    );
    if (!existing.length) return res.status(404).json({ success: false, message: 'Customer not found' });
    await db.query(
      'UPDATE customers SET is_active = 0, updated_at = NOW() WHERE id = ?', [req.params.id]
    );
    res.json({ success: true, message: 'Customer deleted successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
