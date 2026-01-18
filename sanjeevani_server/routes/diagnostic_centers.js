const express = require('express');
const router = express.Router();
const db = require('../db');

// List all centers
router.get('/', async (req, res) => {
  try {
    const centers = await db.DiagnosticCenter.find().lean();
    res.json(centers);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Failed to fetch diagnostic centers' });
  }
});

// Get single center
router.get('/:id', async (req, res) => {
  try {
    const center = await db.DiagnosticCenter.findById(req.params.id).lean();
    if (!center) return res.status(404).json({ message: 'Not found' });
    res.json(center);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Failed to fetch diagnostic center' });
  }
});

// Create center
router.post('/', async (req, res) => {
  try {
    const created = await db.DiagnosticCenter.create(req.body);
    res.status(201).json(created);
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: 'Invalid data' });
  }
});

// Update center
router.put('/:id', async (req, res) => {
  try {
    const updated = await db.DiagnosticCenter.findByIdAndUpdate(req.params.id, req.body, { new: true, runValidators: true });
    if (!updated) return res.status(404).json({ message: 'Not found' });
    res.json(updated);
  } catch (err) {
    console.error(err);
    res.status(400).json({ message: 'Failed to update' });
  }
});

// Delete center
router.delete('/:id', async (req, res) => {
  try {
    const deleted = await db.DiagnosticCenter.findByIdAndDelete(req.params.id);
    if (!deleted) return res.status(404).json({ message: 'Not found' });
    res.json({ message: 'Deleted' });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Failed to delete' });
  }
});

module.exports = router;
