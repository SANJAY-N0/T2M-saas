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

-- Align the old dev seed names with the reference app catalog
UPDATE menu_items SET name = 'Vegetable Sandwich'
 WHERE name = 'Veg Sandwich'
   AND NOT EXISTS (SELECT 1 FROM menu_items m2 WHERE m2.name = 'Vegetable Sandwich');

-- Reference-app catalog: 15 items (prices in paise, always integers).
-- image_url intentionally NULL for now (emoji tiles); Cloudinary URLs can be
-- dropped into menu_items.image_url later and cards will render real photos.
INSERT INTO menu_items (canteen_id, name, price_paise, stock_qty, category, is_veg, description)
  SELECT c.id, v.name, v.price, v.stock, v.category, v.is_veg, v.description
    FROM canteens c
   CROSS JOIN (VALUES
     ('Masala Dosa', 4500, 50, 'Breakfast', true,  'Crispy rice crepe filled with spiced potato masala, served with sambar and chutneys.'),
     ('Veg Thali', 8500, 30, 'Lunch', true,        'Complete meal with rice, roti, paneer butter masala, dal, salad, and sweet.'),
     ('Vegetable Sandwich', 3500, 40, 'Snacks', true, 'Fresh bread slices packed with crunchy cucumber, tomato, potato, and green chutney.'),
     ('Cold Coffee', 4000, 25, 'Snacks', true,     'Chilled thick blended coffee topped with chocolate sauce.'),
     ('Chicken Sandwich', 6000, 35, 'Snacks', false, 'Grilled sandwich packed with spiced shredded chicken, crispy lettuce, tomato, and creamy garlic mayonnaise.'),
     ('Chicken Nuggets', 5000, 40, 'Snacks', false, 'Golden crispy chicken nuggets fried to perfection and served with savory dip.'),
     ('Chicken Wings', 5000, 30, 'Snacks', false,  'Juicy fried chicken wings tossed in a flavorful barbecue seasoning mix.'),
     ('Chicken Biryani', 12000, 30, 'Lunch', false, 'Aromatic basmati rice slow-cooked with tender marinated chicken, authentic spices, and served with fresh raita.'),
     ('Chicken Fried Rice', 10000, 35, 'Lunch', false, 'Flavorful wok-tossed basmati rice with shredded chicken, scrambled egg, spring onions, and light soy sauce.'),
     ('Curd Rice', 4000, 40, 'Lunch', true,        'Comforting creamy curd rice tempered with mustard seeds, curry leaves, green chillies, and ginger.'),
     ('Tomato Rice', 5000, 30, 'Lunch', true,      'Tangy South Indian style rice cooked with ripe tomatoes, roasted spices, curry leaves, and crunchy peanuts.'),
     ('Rose Milk', 4000, 50, 'Milkshakes', true,   'Light pink milkshake with rose syrup drizzle, delicate edible rose petals, and creamy whipped cream topping.'),
     ('Oreo Milkshake', 6000, 50, 'Milkshakes', true, 'Thick cookies-and-cream shake topped with crushed crunchy Oreo cookies, chocolate drizzle, and whipped cream.'),
     ('Chocolate Milkshake', 8000, 50, 'Milkshakes', true, 'Rich chocolate shake with chocolate syrup drizzle, fine cocoa powder dusting, chocolate curls, and whipped cream.'),
     ('Vanilla Milkshake', 7000, 50, 'Milkshakes', true, 'Creamy Madagascar vanilla shake topped with a scoop of vanilla ice cream, whipped cream, and a glazed cherry.')
   ) AS v(name, price, stock, category, is_veg, description)
   WHERE NOT EXISTS (SELECT 1 FROM menu_items m WHERE m.name = v.name);

-- Keep catalog metadata in sync with the reference app on every boot.
UPDATE menu_items SET price_paise = 4500, category = 'Breakfast',
  description = 'Crispy rice crepe filled with spiced potato masala, served with sambar and chutneys.' WHERE name = 'Masala Dosa';
UPDATE menu_items SET price_paise = 3500, category = 'Snacks',
  description = 'Fresh bread slices packed with crunchy cucumber, tomato, potato, and green chutney.' WHERE name = 'Vegetable Sandwich';
UPDATE menu_items SET price_paise = 8500, category = 'Lunch',
  description = 'Complete meal with rice, roti, paneer butter masala, dal, salad, and sweet.' WHERE name = 'Veg Thali';
UPDATE menu_items SET price_paise = 4000, category = 'Snacks',
  description = 'Chilled thick blended coffee topped with chocolate sauce.' WHERE name = 'Cold Coffee';
UPDATE menu_items SET price_paise = 6000, category = 'Snacks', is_veg = false,
  description = 'Grilled sandwich packed with spiced shredded chicken, crispy lettuce, tomato, and creamy garlic mayonnaise.' WHERE name = 'Chicken Sandwich';
UPDATE menu_items SET price_paise = 5000, category = 'Snacks', is_veg = false,
  description = 'Golden crispy chicken nuggets fried to perfection and served with savory dip.' WHERE name = 'Chicken Nuggets';
UPDATE menu_items SET price_paise = 5000, category = 'Snacks', is_veg = false,
  description = 'Juicy fried chicken wings tossed in a flavorful barbecue seasoning mix.' WHERE name = 'Chicken Wings';
UPDATE menu_items SET price_paise = 12000, category = 'Lunch', is_veg = false,
  description = 'Aromatic basmati rice slow-cooked with tender marinated chicken, authentic spices, and served with fresh raita.' WHERE name = 'Chicken Biryani';
UPDATE menu_items SET price_paise = 10000, category = 'Lunch', is_veg = false,
  description = 'Flavorful wok-tossed basmati rice with shredded chicken, scrambled egg, spring onions, and light soy sauce.' WHERE name = 'Chicken Fried Rice';
UPDATE menu_items SET price_paise = 4000, category = 'Lunch',
  description = 'Comforting creamy curd rice tempered with mustard seeds, curry leaves, green chillies, and ginger.' WHERE name = 'Curd Rice';
UPDATE menu_items SET price_paise = 5000, category = 'Lunch',
  description = 'Tangy South Indian style rice cooked with ripe tomatoes, roasted spices, curry leaves, and crunchy peanuts.' WHERE name = 'Tomato Rice';
UPDATE menu_items SET price_paise = 4000, category = 'Milkshakes',
  description = 'Light pink milkshake with rose syrup drizzle, delicate edible rose petals, and creamy whipped cream topping.' WHERE name = 'Rose Milk';
UPDATE menu_items SET price_paise = 6000, category = 'Milkshakes',
  description = 'Thick cookies-and-cream shake topped with crushed crunchy Oreo cookies, chocolate drizzle, and whipped cream.' WHERE name = 'Oreo Milkshake';
UPDATE menu_items SET price_paise = 8000, category = 'Milkshakes',
  description = 'Rich chocolate shake with chocolate syrup drizzle, fine cocoa powder dusting, chocolate curls, and whipped cream.' WHERE name = 'Chocolate Milkshake';
UPDATE menu_items SET price_paise = 7000, category = 'Milkshakes',
  description = 'Creamy Madagascar vanilla shake topped with a scoop of vanilla ice cream, whipped cream, and a glazed cherry.' WHERE name = 'Vanilla Milkshake';
