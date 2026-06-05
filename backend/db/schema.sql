-- MediQuick Database Schema
-- Run this file in MySQL to create all tables

CREATE DATABASE IF NOT EXISTS mediquick CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mediquick;

-- ── Users ─────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS users (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(200)   NOT NULL,
  email        VARCHAR(200)   NOT NULL UNIQUE,
  password     VARCHAR(255)   NOT NULL,
  daily_target DECIMAL(12,2)  DEFAULT 0.00,
  created_at   DATETIME       DEFAULT NOW(),
  updated_at   DATETIME       DEFAULT NOW(),
  INDEX idx_email (email)
);

-- ── Categories ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS categories (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(100)  NOT NULL UNIQUE,
  color       VARCHAR(20)   DEFAULT '#1652C8',
  icon        VARCHAR(50)   DEFAULT 'medication',
  description TEXT,
  created_at  DATETIME      DEFAULT NOW(),
  updated_at  DATETIME      DEFAULT NOW()
);

-- ── Medicines ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS medicines (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  name             VARCHAR(200)   NOT NULL,
  price            DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
  category         VARCHAR(100)   NOT NULL DEFAULT 'General',
  unit             VARCHAR(50)    DEFAULT 'tablet',
  manufacturer     VARCHAR(200)   DEFAULT '',
  description      TEXT,
  strength         VARCHAR(100)   DEFAULT '',
  pack_size        INT            DEFAULT 1,
  stock_qty        INT            DEFAULT 0,
  min_stock_level  INT            DEFAULT 10,
  discount_percent DECIMAL(5,2)   DEFAULT 0.00,
  expiry_date      DATE           NULL,
  batch_no         VARCHAR(100)   DEFAULT '',
  image_url        VARCHAR(500)   DEFAULT '',
  is_active        TINYINT(1)     DEFAULT 1,
  created_at       DATETIME       DEFAULT NOW(),
  updated_at       DATETIME       DEFAULT NOW(),
  INDEX idx_category (category),
  INDEX idx_name (name),
  INDEX idx_active (is_active)
);

-- ── Customers ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  user_id        VARCHAR(128)   NOT NULL,
  name           VARCHAR(200)   NOT NULL,
  phone          VARCHAR(20)    DEFAULT '',
  address        TEXT,
  city           VARCHAR(100)   DEFAULT '',
  contact_person VARCHAR(200)   DEFAULT '',
  credit_limit   DECIMAL(12,2)  DEFAULT 0.00,
  balance        DECIMAL(12,2)  DEFAULT 0.00,
  notes          TEXT,
  is_active      TINYINT(1)     DEFAULT 1,
  created_at     DATETIME       DEFAULT NOW(),
  updated_at     DATETIME       DEFAULT NOW(),
  INDEX idx_user_id (user_id),
  INDEX idx_city (city)
);

-- ── Orders ────────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  user_id        VARCHAR(128)  NOT NULL,
  customer_id    INT           NULL,
  store_name     VARCHAR(200)  NOT NULL,
  invoice_no     VARCHAR(50)   NOT NULL UNIQUE,
  status         ENUM('pending','confirmed','dispatched','delivered','cancelled') DEFAULT 'pending',
  total_amount   DECIMAL(12,2) DEFAULT 0.00,
  discount_total DECIMAL(12,2) DEFAULT 0.00,
  notes          TEXT,
  date_key       DATE          NOT NULL,
  created_at     DATETIME      DEFAULT NOW(),
  updated_at     DATETIME      DEFAULT NOW(),
  FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  INDEX idx_user_date (user_id, date_key),
  INDEX idx_status (status),
  INDEX idx_invoice (invoice_no)
);

-- ── Order Items ───────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  order_id    INT            NOT NULL,
  medicine_id INT            NOT NULL,
  quantity    INT            NOT NULL DEFAULT 1,
  unit_price  DECIMAL(10,2)  NOT NULL,
  subtotal    DECIMAL(12,2)  NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE RESTRICT,
  INDEX idx_order (order_id),
  INDEX idx_medicine (medicine_id)
);

-- ── Seed default categories ───────────────────────────────────────────────────
INSERT IGNORE INTO categories (name, color, icon) VALUES
  ('Analgesic',             '#7C3AED', 'medication'),
  ('Antibiotic',            '#059669', 'science'),
  ('Anti-Inflammatory',     '#D97706', 'local_fire_department'),
  ('Antihistamine',         '#0891B2', 'air'),
  ('Antidiabetic',          '#DC2626', 'bloodtype'),
  ('Antacid',               '#7C3AED', 'water_drop'),
  ('Respiratory',           '#2563EB', 'monitor_heart'),
  ('Cardiovascular',        '#E11D48', 'favorite'),
  ('Vitamins & Supplements','#16A34A', 'spa'),
  ('Cough & Cold',          '#0891B2', 'local_hospital'),
  ('Antianxiety',           '#9333EA', 'psychology'),
  ('Dermatology',           '#F59E0B', 'face'),
  ('Diuretic',              '#0D9488', 'water'),
  ('Hormonal',              '#DB2777', 'biotech'),
  ('Cholesterol',           '#E11D48', 'favorite'),
  ('General',               '#1652C8', 'medication_liquid');
