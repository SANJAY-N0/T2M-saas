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
  SELECT u.id, 'Main Canteen' FROM users u
   WHERE u.role = 'owner'
     AND NOT EXISTS (SELECT 1 FROM canteens c WHERE c.owner_user_id = u.id AND c.name = 'Main Canteen');

INSERT INTO menu_items (canteen_id, name, price_paise, stock_qty)
  (SELECT c.id, 'Veg Sandwich', 4000, 100 FROM canteens c
     WHERE NOT EXISTS (SELECT 1 FROM menu_items m WHERE m.canteen_id = c.id AND m.name = 'Veg Sandwich') LIMIT 1)
UNION ALL
  (SELECT c.id, 'Masala Dosa', 5000, 80 FROM canteens c
     WHERE NOT EXISTS (SELECT 1 FROM menu_items m WHERE m.canteen_id = c.id AND m.name = 'Masala Dosa') LIMIT 1)
UNION ALL
  (SELECT c.id, 'Chai', 1500, 300 FROM canteens c
     WHERE NOT EXISTS (SELECT 1 FROM menu_items m WHERE m.canteen_id = c.id AND m.name = 'Chai') LIMIT 1);

-- Categories for the old-app filter UX
UPDATE menu_items SET category = 'Sandwiches',  is_veg = true  WHERE name = 'Veg Sandwich';
UPDATE menu_items SET category = 'South Indian', is_veg = true WHERE name = 'Masala Dosa';
UPDATE menu_items SET category = 'Beverages',   is_veg = true  WHERE name = 'Chai';
