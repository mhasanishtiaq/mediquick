const router = require('express').Router();
const { body, param, query, validationResult } = require('express-validator');
const db = require('../db');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(422).json({ success: false, errors: errors.array() });
  next();
};

// GET /api/medicines - list with search, filter, pagination
router.get('/', async (req, res) => {
  try {
    const search = req.query.q || '';
    const category = req.query.category || '';
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 50;
    const offset = (page - 1) * limit;
    const lowStock = req.query.low_stock === 'true';

    let where = 'WHERE m.is_active = 1';
    const params = [];

    if (search) {
      where += ' AND (m.name LIKE ? OR m.manufacturer LIKE ? OR m.strength LIKE ?)';
      params.push(`%${search}%`, `%${search}%`, `%${search}%`);
    }
    if (category) {
      where += ' AND m.category = ?';
      params.push(category);
    }
    if (lowStock) {
      where += ' AND m.stock_qty <= m.min_stock_level';
    }

    const [countRows] = await db.query(
      `SELECT COUNT(*) as total FROM medicines m ${where}`, params
    );
    const total = countRows[0].total;

    const [rows] = await db.query(
      `SELECT m.* FROM medicines m ${where} ORDER BY m.name ASC LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    res.json({
      success: true,
      data: rows,
      pagination: { page, limit, total, pages: Math.ceil(total / limit) }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/medicines/low-stock
router.get('/low-stock', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM medicines WHERE stock_qty <= min_stock_level AND is_active = 1 ORDER BY stock_qty ASC'
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/medicines/:id
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM medicines WHERE id = ?', [req.params.id]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Medicine not found' });
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST /api/medicines - create
router.post('/',
  body('name').trim().notEmpty().withMessage('Name is required'),
  body('price').isFloat({ min: 0 }).withMessage('Price must be a positive number'),
  body('category').trim().notEmpty().withMessage('Category is required'),
  body('unit').optional().trim(),
  body('manufacturer').optional().trim(),
  body('description').optional().trim(),
  body('strength').optional().trim(),
  body('pack_size').optional().isInt({ min: 1 }),
  body('stock_qty').optional().isInt({ min: 0 }),
  body('min_stock_level').optional().isInt({ min: 0 }),
  body('discount_percent').optional().isFloat({ min: 0, max: 100 }),
  validate,
  async (req, res) => {
    const {
      name, price, category, unit = 'tablet', manufacturer = '',
      description = '', strength = '', pack_size = 1,
      stock_qty = 0, min_stock_level = 10, discount_percent = 0,
      expiry_date = null, batch_no = '', image_url = ''
    } = req.body;
    try {
      const [result] = await db.query(
        `INSERT INTO medicines
         (name, price, category, unit, manufacturer, description, strength, pack_size,
          stock_qty, min_stock_level, discount_percent, expiry_date, batch_no, image_url, is_active)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1)`,
        [name, price, category, unit, manufacturer, description, strength, pack_size,
         stock_qty, min_stock_level, discount_percent, expiry_date, batch_no, image_url]
      );
      const [rows] = await db.query('SELECT * FROM medicines WHERE id = ?', [result.insertId]);
      res.status(201).json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PUT /api/medicines/:id - update
router.put('/:id',
  body('name').trim().notEmpty().withMessage('Name is required'),
  body('price').isFloat({ min: 0 }),
  body('category').trim().notEmpty(),
  validate,
  async (req, res) => {
    const {
      name, price, category, unit, manufacturer, description,
      strength, pack_size, stock_qty, min_stock_level,
      discount_percent, expiry_date, batch_no, image_url, is_active
    } = req.body;
    try {
      const [existing] = await db.query('SELECT id FROM medicines WHERE id = ?', [req.params.id]);
      if (!existing.length) return res.status(404).json({ success: false, message: 'Medicine not found' });

      await db.query(
        `UPDATE medicines SET
          name=?, price=?, category=?, unit=?, manufacturer=?, description=?,
          strength=?, pack_size=?, stock_qty=?, min_stock_level=?, discount_percent=?,
          expiry_date=?, batch_no=?, image_url=?, is_active=?, updated_at=NOW()
         WHERE id=?`,
        [name, price, category, unit, manufacturer, description, strength, pack_size,
         stock_qty, min_stock_level, discount_percent, expiry_date, batch_no, image_url,
         is_active !== undefined ? is_active : 1, req.params.id]
      );
      const [rows] = await db.query('SELECT * FROM medicines WHERE id = ?', [req.params.id]);
      res.json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PATCH /api/medicines/:id/stock - update stock only
router.patch('/:id/stock',
  body('stock_qty').isInt({ min: 0 }),
  validate,
  async (req, res) => {
    try {
      await db.query(
        'UPDATE medicines SET stock_qty = ?, updated_at = NOW() WHERE id = ?',
        [req.body.stock_qty, req.params.id]
      );
      res.json({ success: true, message: 'Stock updated' });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// DELETE /api/medicines/:id - soft delete
router.delete('/:id', async (req, res) => {
  try {
    const [existing] = await db.query('SELECT id FROM medicines WHERE id = ?', [req.params.id]);
    if (!existing.length) return res.status(404).json({ success: false, message: 'Medicine not found' });
    await db.query('UPDATE medicines SET is_active = 0, updated_at = NOW() WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Medicine deleted successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
