require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const compression = require('compression');

const verifyToken = require('./middleware/auth');
const authRouter = require('./routes/auth');
const categoriesRouter = require('./routes/categories');
const medicinesRouter = require('./routes/medicines');
const customersRouter = require('./routes/customers');
const ordersRouter = require('./routes/orders');

const app = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ────────────────────────────────────────────────────────────────
app.use(helmet());
app.use(compression());
app.use(cors({ origin: '*', methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'] }));
app.use(morgan('dev'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// ── Health check (no auth) ────────────────────────────────────────────────────
app.get('/health', (req, res) => {
  res.json({ success: true, message: 'MediQuick API is running', version: '1.0.0' });
});

// ── Auth routes (no auth middleware — login/register are public) ──────────────
app.use('/api/auth', authRouter);

// ── Protected routes ──────────────────────────────────────────────────────────
app.use('/api/categories', verifyToken, categoriesRouter);
app.use('/api/medicines',  verifyToken, medicinesRouter);
app.use('/api/customers',  verifyToken, customersRouter);
app.use('/api/orders',     verifyToken, ordersRouter);

// ── 404 handler ───────────────────────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: `Route ${req.method} ${req.path} not found` });
});

// ── Global error handler ──────────────────────────────────────────────────────
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ success: false, message: 'Internal server error' });
});

app.listen(PORT, () => {
  console.log(`MediQuick API running on http://localhost:${PORT}`);
  console.log(`Health: http://localhost:${PORT}/health`);
});
