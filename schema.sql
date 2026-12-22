PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY, email TEXT NOT NULL UNIQUE, name TEXT NOT NULL,
  password_hash TEXT NOT NULL, role TEXT NOT NULL CHECK(role IN ('admin','vendor')),
  vendor_id TEXT, active INTEGER NOT NULL DEFAULT 1, session_version INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK ((role='admin' AND vendor_id IS NULL) OR role='vendor')
);
CREATE TABLE IF NOT EXISTS vendors (
  id TEXT PRIMARY KEY, name TEXT NOT NULL, contact_name TEXT, email TEXT,
  phone TEXT, notes TEXT, active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS rate_cards (
  id TEXT PRIMARY KEY, vendor_id TEXT NOT NULL REFERENCES vendors(id),
  size_cm REAL NOT NULL, product_type TEXT NOT NULL CHECK(product_type IN ('single','double','triple','portrait')),
  price_paise INTEGER NOT NULL CHECK(price_paise >= 0),
  UNIQUE(vendor_id,size_cm,product_type)
);
CREATE TABLE IF NOT EXISTS production_batches (
  id TEXT PRIMARY KEY, vendor_id TEXT NOT NULL REFERENCES vendors(id),
  production_date TEXT NOT NULL, note TEXT, created_by TEXT NOT NULL REFERENCES users(id),
  idempotency_key TEXT UNIQUE, created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS production_items (
  id TEXT PRIMARY KEY, batch_id TEXT NOT NULL REFERENCES production_batches(id) ON DELETE CASCADE,
  size_cm REAL, product_type TEXT NOT NULL CHECK(product_type IN ('single','double','triple','portrait','custom')),
  quantity INTEGER NOT NULL DEFAULT 1 CHECK(quantity > 0),
  base_price_paise INTEGER NOT NULL DEFAULT 0, final_price_paise INTEGER NOT NULL CHECK(final_price_paise >= 0),
  is_custom INTEGER NOT NULL DEFAULT 0, adjustment_note TEXT
);
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY, vendor_id TEXT NOT NULL REFERENCES vendors(id),
  payment_date TEXT NOT NULL, amount_paise INTEGER NOT NULL CHECK(amount_paise > 0),
  reference TEXT, note TEXT, created_by TEXT NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS parcels (
  id TEXT PRIMARY KEY, vendor_id TEXT NOT NULL REFERENCES vendors(id),
  tracking_number TEXT, courier TEXT, status TEXT NOT NULL DEFAULT 'expected',
  expected_date TEXT, received_date TEXT, description TEXT, created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE TABLE IF NOT EXISTS audit_log (
  id TEXT PRIMARY KEY, actor_id TEXT NOT NULL, action TEXT NOT NULL,
  entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, details TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);
CREATE INDEX IF NOT EXISTS idx_batches_vendor_date ON production_batches(vendor_id,production_date);
CREATE INDEX IF NOT EXISTS idx_payments_vendor_date ON payments(vendor_id,payment_date);
CREATE INDEX IF NOT EXISTS idx_parcels_vendor ON parcels(vendor_id);
