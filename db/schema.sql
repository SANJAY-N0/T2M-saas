-- Campus Canteen SaaS - schema (Day 1)
-- Money is ALWAYS in paise (integers). Never store rupees as float.

CREATE TABLE IF NOT EXISTS users (
  id          SERIAL PRIMARY KEY,
  campus_id   INT NOT NULL DEFAULT 1,            -- tenant key; other campuses later = new campus_id
  role        TEXT NOT NULL CHECK (role IN ('student','owner','admin')),
  name        TEXT NOT NULL,
  email       TEXT NOT NULL UNIQUE,
  phone       TEXT,
  pass_hash   TEXT NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Wallets removed by design: students pay per-order via Cashfree UPI.
-- Payment records live in the `payments` table (defined after orders, below).

CREATE TABLE IF NOT EXISTS canteens (
  id           SERIAL PRIMARY KEY,
  campus_id    INT NOT NULL DEFAULT 1,
  owner_user_id INT NOT NULL REFERENCES users(id),
  name         TEXT NOT NULL,
  is_active    BOOLEAN NOT NULL DEFAULT true,
  opens_at     TIME NOT NULL DEFAULT '08:00',
  closes_at    TIME NOT NULL DEFAULT '20:00'
);

CREATE TABLE IF NOT EXISTS menu_items (
  id           SERIAL PRIMARY KEY,
  canteen_id   INT NOT NULL REFERENCES canteens(id) ON DELETE CASCADE,
  name         TEXT NOT NULL,
  price_paise  INT NOT NULL CHECK (price_paise > 0),
  is_available BOOLEAN NOT NULL DEFAULT true,
  stock_qty    INT NOT NULL DEFAULT 100,
  image_url    TEXT
);

CREATE TABLE IF NOT EXISTS orders (
  id          SERIAL PRIMARY KEY,
  campus_id   INT NOT NULL DEFAULT 1,
  canteen_id  INT NOT NULL REFERENCES canteens(id),
  user_id     INT NOT NULL REFERENCES users(id),
  token_no    INT NOT NULL,                          -- resets daily per canteen
  order_day   DATE NOT NULL DEFAULT (now() AT TIME ZONE 'utc')::date,  -- day key for token reset
  status      TEXT NOT NULL DEFAULT 'PLACED'
              CHECK (status IN ('PLACED','ACCEPTED','PREPARING','READY','COMPLETED','CANCELLED','REFUNDED')),
  payment_status TEXT NOT NULL DEFAULT 'PENDING'
              CHECK (payment_status IN ('PENDING','PAID','FAILED','REFUNDED')),
  cashfree_order_id TEXT UNIQUE,                     -- idempotency: one CF order per meal order
  total_paise INT NOT NULL,
  qr_code     TEXT NOT NULL,
  placed_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Token numbers reset daily per canteen — the DB enforces no duplicates.
CREATE UNIQUE INDEX IF NOT EXISTS uq_token_per_day
  ON orders (canteen_id, order_day, token_no);

CREATE TABLE IF NOT EXISTS order_items (
  id                  SERIAL PRIMARY KEY,
  order_id            INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  menu_item_id        INT NOT NULL REFERENCES menu_items(id),
  qty                 INT NOT NULL CHECK (qty > 0),
  price_paise_snapshot INT NOT NULL                   -- price at time of order
);

-- Payment records (no-wallet design): every Cashfree attempt is stored here,
-- raw webhook body included, so payments are auditable and idempotent.
CREATE TABLE IF NOT EXISTS payments (
  id             BIGSERIAL PRIMARY KEY,
  order_id       INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  cf_order_id    TEXT NOT NULL,                      -- Cashfree order id
  cf_payment_id  TEXT,                               -- set after successful payment
  amount_paise   BIGINT NOT NULL CHECK (amount_paise > 0),
  method         TEXT,                               -- upi/card/netbanking/...
  status         TEXT NOT NULL DEFAULT 'pending'
                 CHECK (status IN ('pending','success','failed','refunded')),
  raw_webhook    JSONB,                              -- full webhook body, for audit/debug
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Hot-path indexes for peak hour
CREATE INDEX IF NOT EXISTS idx_orders_canteen_day ON orders (canteen_id, placed_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_user        ON orders (user_id, placed_at DESC);
CREATE INDEX IF NOT EXISTS idx_menu_canteen       ON menu_items (canteen_id);
CREATE INDEX IF NOT EXISTS idx_payments_order     ON payments (order_id);

-- UX fields ported from the old app (filters, categories, veg badges)
ALTER TABLE menu_items ADD COLUMN IF NOT EXISTS category TEXT NOT NULL DEFAULT 'Main Course';
ALTER TABLE menu_items ADD COLUMN IF NOT EXISTS is_veg BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE menu_items ADD COLUMN IF NOT EXISTS description TEXT NOT NULL DEFAULT '';

-- Student notifications: written by the backend when an order status changes,
-- never invented on the client. Read state stays server-authoritative.
CREATE TABLE IF NOT EXISTS notifications (
  id               BIGSERIAL PRIMARY KEY,
  user_id          INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  type             TEXT NOT NULL,
  title            TEXT NOT NULL,
  body             TEXT NOT NULL,
  is_read          BOOLEAN NOT NULL DEFAULT false,
  related_order_id INT REFERENCES orders(id) ON DELETE CASCADE,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications (user_id, created_at DESC);

-- Persistent favorites for the authenticated student.
CREATE TABLE IF NOT EXISTS favorites (
  user_id      INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  menu_item_id INT NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, menu_item_id)
);

-- One rating per completed order, written only by the backend.
CREATE TABLE IF NOT EXISTS ratings (
  id           BIGSERIAL PRIMARY KEY,
  order_id     INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  user_id      INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  menu_item_id INT REFERENCES menu_items(id) ON DELETE SET NULL,
  stars        INT NOT NULL CHECK (stars BETWEEN 1 AND 5),
  review       TEXT,
  taste        INT CHECK (taste BETWEEN 1 AND 5),
  quality      INT CHECK (quality BETWEEN 1 AND 5),
  value        INT CHECK (value BETWEEN 1 AND 5),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (order_id, user_id)
);
