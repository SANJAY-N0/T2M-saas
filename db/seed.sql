-- Day 1 seed: 1 admin, 1 owner + canteen, 2 students. Passwords set via register script or reset in dev.
-- Hashes below are bcrypt of "test1234" (DEV ONLY).
INSERT INTO users (role, name, email, phone, pass_hash) VALUES
  ('admin',   'Campus Admin',  'admin@campus.test',  '9000000001', '$2a$10$1QhsoMF3z2UgRM2JZHgA7uk4eRJZqrOfoHwM.Zc8fih9/3A9QFxGW'),
  ('owner',   'Main Canteen',  'owner@campus.test',  '9000000002', '$2a$10$1QhsoMF3z2UgRM2JZHgA7uk4eRJZqrOfoHwM.Zc8fih9/3A9QFxGW'),
  ('student', 'Test Student1', 'stud1@campus.test',  '9000000003', '$2a$10$1QhsoMF3z2UgRM2JZHgA7uk4eRJZqrOfoHwM.Zc8fih9/3A9QFxGW'),
  ('student', 'Test Student2', 'stud2@campus.test',  '9000000004', '$2a$10$1QhsoMF3z2UgRM2JZHgA7uk4eRJZqrOfoHwM.Zc8fih9/3A9QFxGW')
ON CONFLICT (email) DO NOTHING;

-- No-wallet design: students pay per-order via Cashfree UPI, so no wallets here.

INSERT INTO canteens (owner_user_id, name)
  SELECT id, 'Main Canteen' FROM users WHERE role = 'owner' LIMIT 1
ON CONFLICT DO NOTHING;

INSERT INTO menu_items (canteen_id, name, price_paise, stock_qty)
  (SELECT id, 'Veg Sandwich', 4000, 100 FROM canteens LIMIT 1)
UNION ALL
  (SELECT id, 'Masala Dosa', 5000, 80 FROM canteens LIMIT 1)
UNION ALL
  (SELECT id, 'Chai', 1500, 300 FROM canteens LIMIT 1)
ON CONFLICT DO NOTHING;
