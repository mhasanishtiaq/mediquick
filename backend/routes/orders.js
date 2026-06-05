const router = require('express').Router();
const { body, param, validationResult } = require('express-validator');
const db = require('../db');
const { v4: uuidv4 } = require('uuid');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) return res.status(422).json({ success: false, errors: errors.array() });
  next();
};

const ORDER_STATUSES = ['pending', 'confirmed', 'dispatched', 'delivered', 'cancelled'];

// Fetch order with items helper
async function getOrderWithItems(orderId) {
  const [orders] = await db.query('SELECT * FROM orders WHERE id = ?', [orderId]);
  if (!orders.length) return null;
  const order = orders[0];
  const [items] = await db.query(
    `SELECT oi.*, m.name AS medicine_name, m.unit, m.category
     FROM order_items oi
     JOIN medicines m ON oi.medicine_id = m.id
     WHERE oi.order_id = ?`,
    [orderId]
  );
  order.items = items;
  return order;
}

// GET /api/orders - list orders with optional date filter
router.get('/', async (req, res) => {
  try {
    const { date_key, from, to, status, customer_id } = req.query;
    let where = 'WHERE o.user_id = ?';
    const params = [req.uid];

    if (date_key) { where += ' AND date_key = ?'; params.push(date_key); }
    if (from)     { where += ' AND date_key >= ?'; params.push(from); }
    if (to)       { where += ' AND date_key <= ?'; params.push(to); }
    if (status)   { where += ' AND status = ?'; params.push(status); }
    if (customer_id) { where += ' AND customer_id = ?'; params.push(customer_id); }

    const [rows] = await db.query(
      `SELECT o.*,
        (SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.id) AS item_count,
        c.name AS customer_name
       FROM orders o
       LEFT JOIN customers c ON o.customer_id = c.id
       ${where}
       ORDER BY o.created_at DESC`,
      params
    );
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/orders/summary - daily summary stats
router.get('/summary', async (req, res) => {
  try {
    const date_key = req.query.date_key || new Date().toISOString().split('T')[0];
    const [stats] = await db.query(
      `SELECT
        COUNT(*) AS total_orders,
        COALESCE(SUM(total_amount), 0) AS total_sales,
        COUNT(DISTINCT store_name) AS stores_visited,
        COUNT(DISTINCT customer_id) AS customers_served
       FROM orders
       WHERE user_id = ? AND date_key = ?`,
      [req.uid, date_key]
    );
    const [topMeds] = await db.query(
      `SELECT m.name, SUM(oi.quantity) AS total_qty
       FROM order_items oi
       JOIN orders o ON oi.order_id = o.id
       JOIN medicines m ON oi.medicine_id = m.id
       WHERE o.user_id = ? AND o.date_key = ?
       GROUP BY m.id, m.name
       ORDER BY total_qty DESC LIMIT 5`,
      [req.uid, date_key]
    );
    res.json({ success: true, data: { ...stats[0], top_medicines: topMeds, date_key } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// GET /api/orders/:id
router.get('/:id', async (req, res) => {
  try {
    const order = await getOrderWithItems(req.params.id);
    if (!order || order.user_id !== req.uid)
      return res.status(404).json({ success: false, message: 'Order not found' });
    res.json({ success: true, data: order });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// POST /api/orders - create order with items
router.post('/',
  body('store_name').trim().notEmpty().withMessage('Store name is required'),
  body('items').isArray({ min: 1 }).withMessage('At least one item required'),
  body('items.*.medicine_id').notEmpty(),
  body('items.*.quantity').isInt({ min: 1 }),
  body('items.*.unit_price').isFloat({ min: 0 }),
  validate,
  async (req, res) => {
    const conn = await db.getConnection();
    try {
      await conn.beginTransaction();

      const {
        store_name, customer_id = null, items, notes = '',
        discount_total = 0
      } = req.body;

      const date_key = new Date().toISOString().split('T')[0];
      const total_amount = items.reduce((s, i) => s + (i.quantity * i.unit_price), 0) - discount_total;

      // Generate invoice number: INV-YYYYMMDD-XXXX
      const [countRow] = await conn.query(
        'SELECT COUNT(*) as cnt FROM orders WHERE date_key = ?', [date_key]
      );
      const invoiceSeq = String(countRow[0].cnt + 1).padStart(4, '0');
      const invoice_no = `INV-${date_key.replace(/-/g, '')}-${invoiceSeq}`;

      const [orderResult] = await conn.query(
        `INSERT INTO orders
         (user_id, customer_id, store_name, invoice_no, status, total_amount, discount_total, notes, date_key)
         VALUES (?, ?, ?, ?, 'pending', ?, ?, ?, ?)`,
        [req.uid, customer_id, store_name, invoice_no, total_amount, discount_total, notes, date_key]
      );
      const orderId = orderResult.insertId;

      for (const item of items) {
        const subtotal = item.quantity * item.unit_price;
        await conn.query(
          'INSERT INTO order_items (order_id, medicine_id, quantity, unit_price, subtotal) VALUES (?, ?, ?, ?, ?)',
          [orderId, item.medicine_id, item.quantity, item.unit_price, subtotal]
        );
        // Reduce stock
        await conn.query(
          'UPDATE medicines SET stock_qty = GREATEST(stock_qty - ?, 0), updated_at = NOW() WHERE id = ?',
          [item.quantity, item.medicine_id]
        );
      }

      await conn.commit();
      const order = await getOrderWithItems(orderId);
      res.status(201).json({ success: true, data: order });
    } catch (err) {
      await conn.rollback();
      res.status(500).json({ success: false, message: err.message });
    } finally {
      conn.release();
    }
  }
);

// PUT /api/orders/:id - update order (only if pending)
router.put('/:id',
  body('store_name').trim().notEmpty(),
  validate,
  async (req, res) => {
    try {
      const [existing] = await db.query(
        'SELECT * FROM orders WHERE id = ? AND user_id = ?', [req.params.id, req.uid]
      );
      if (!existing.length) return res.status(404).json({ success: false, message: 'Order not found' });
      if (existing[0].status !== 'pending')
        return res.status(400).json({ success: false, message: 'Only pending orders can be edited' });

      const { store_name, customer_id, notes } = req.body;
      await db.query(
        'UPDATE orders SET store_name=?, customer_id=?, notes=?, updated_at=NOW() WHERE id=?',
        [store_name, customer_id || null, notes, req.params.id]
      );
      const order = await getOrderWithItems(req.params.id);
      res.json({ success: true, data: order });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// PATCH /api/orders/:id/status - update status
router.patch('/:id/status',
  body('status').isIn(ORDER_STATUSES).withMessage(`Status must be one of: ${ORDER_STATUSES.join(', ')}`),
  validate,
  async (req, res) => {
    try {
      const [existing] = await db.query(
        'SELECT id, status FROM orders WHERE id = ? AND user_id = ?', [req.params.id, req.uid]
      );
      if (!existing.length) return res.status(404).json({ success: false, message: 'Order not found' });
      await db.query(
        'UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?',
        [req.body.status, req.params.id]
      );
      res.json({ success: true, message: `Status updated to ${req.body.status}` });
    } catch (err) {
      res.status(500).json({ success: false, message: err.message });
    }
  }
);

// DELETE /api/orders/:id
router.delete('/:id', async (req, res) => {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [existing] = await conn.query(
      'SELECT * FROM orders WHERE id = ? AND user_id = ?', [req.params.id, req.uid]
    );
    if (!existing.length) {
      await conn.rollback();
      return res.status(404).json({ success: false, message: 'Order not found' });
    }
    // Restore stock
    const [items] = await conn.query('SELECT * FROM order_items WHERE order_id = ?', [req.params.id]);
    for (const item of items) {
      await conn.query(
        'UPDATE medicines SET stock_qty = stock_qty + ?, updated_at = NOW() WHERE id = ?',
        [item.quantity, item.medicine_id]
      );
    }
    await conn.query('DELETE FROM order_items WHERE order_id = ?', [req.params.id]);
    await conn.query('DELETE FROM orders WHERE id = ?', [req.params.id]);
    await conn.commit();
    res.json({ success: true, message: 'Order deleted successfully' });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
});

module.exports = router;
