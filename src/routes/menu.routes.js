// Menu routes — student browse (Day 4 read-only; owner CRUD is Day 5)
const express = require('express');
const { query } = require('../db');

const router = express.Router();

// GET /api/menu/:canteenId — available items with stock
router.get('/:canteenId', async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT id, name, price_paise, stock_qty, image_url, category, is_veg, description
         FROM menu_items
        WHERE canteen_id = $1 AND is_available = true AND stock_qty > 0
        ORDER BY id`,
      [Number(req.params.canteenId) || 1]
    );
    res.json({ canteenId: Number(req.params.canteenId) || 1, items: rows });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
