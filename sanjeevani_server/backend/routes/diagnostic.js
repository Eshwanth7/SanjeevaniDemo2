const express = require('express');
const router = express.Router();
const DiagnosticCenter = require('../models/DiagnosticCenter');
const logger = require('../../lib/logger');

// GET /api/diagnostic-centers/
router.get('/', async (req, res) => {
  try {
    const centers = await DiagnosticCenter.find().lean();
    res.json(centers);
  } catch (err) {
    logger.error('Error fetching diagnostic centers: %s', err.message);
    res.status(500).json({ message: 'Failed to fetch diagnostic centers' });
  }
});

module.exports = router;
