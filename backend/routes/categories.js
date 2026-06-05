const router = require('express').Router();
const { body, param, validationResult } = require('express-validator');
const db = require('../db');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(422).json({ success: false, errors: errors.array() });
  next();
};

// GET /api/categories - list all
router.get('/', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM categories ORDER BY name ASC'
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/categories/:id
router.get('/:id', param('id').isInt(), validate, async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM categories WHERE id = ?', [req.params.id]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Category not found' });
    res.json({ success: true, data: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST /api/categories - create
router.post('/',
  body('name').trim().notEmpty().withMessage('Name is required'),
  body('color').optional().trim(),
  body('icon').optional().trim(),
  body('description').optional().trim(),
  validate,
  async (req, res) => {
    const { name, color = '#1652C8', icon = 'medication', description = '' } = req.body;
    try {
      const [result] = await db.query(
        'INSERT INTO categories (name, color, icon, description) VALUES (?, ?, ?, ?)',
        [name, color, icon, description]
      );
      const [rows] = await db.query('SELECT * FROM categories WHERE id = ?', [result.insertId]);
      res.status(201).json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PUT /api/categories/:id - update
router.put('/:id',
  param('id').isInt(),
  body('name').trim().notEmpty().withMessage('Name is required'),
  validate,
  async (req, res) => {
    const { name, color, icon, description } = req.body;
    try {
      const [existing] = await db.query('SELECT id FROM categories WHERE id = ?', [req.params.id]);
      if (!existing.length) return res.status(404).json({ success: false, message: 'Category not found' });
      await db.query(
        'UPDATE categories SET name = ?, color = ?, icon = ?, description = ?, updated_at = NOW() WHERE id = ?',
        [name, color, icon, description, req.params.id]
      );
      const [rows] = await db.query('SELECT * FROM categories WHERE id = ?', [req.params.id]);
      res.json({ success: true, data: rows[0] });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// DELETE /api/categories/:id
router.delete('/:id', param('id').isInt(), validate, async (req, res) => {
  try {
    const [existing] = await db.query('SELECT id FROM categories WHERE id = ?', [req.params.id]);
    if (!existing.length) return res.status(404).json({ success: false, message: 'Category not found' });
    await db.query('DELETE FROM categories WHERE id = ?', [req.params.id]);
    res.json({ success: true, message: 'Category deleted successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
