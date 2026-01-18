const express = require('express');
const router = express.Router();
const BloodRequest = require('../models/BloodRequest');
const kafka = require('../../lib/kafka');
const logger = require('../../lib/logger');

// POST /api/blood/request
router.post('/request', async (req, res) => {
  try {
    const { name, bloodGroup, hospital, contact, purpose, units } = req.body;
    const saved = await BloodRequest.create({ name, bloodGroup, hospital, contact, purpose, units });

    kafka.publish('blood-requests', saved).catch(err => logger.warn('Kafka publish failed: %s', err.message));

    res.status(201).json({ message: 'Blood request saved', data: saved });
  } catch (err) {
    logger.error('Error saving blood request: %s', err.message);
    res.status(500).json({ message: 'Failed to save blood request' });
  }
});

// GET /api/blood/requests
router.get('/requests', async (req, res) => {
  try {
    const requests = await BloodRequest.find().lean();
    res.json(requests);
  } catch (err) {
    logger.error('Error fetching blood requests: %s', err.message);
    res.status(500).json({ message: 'Failed to fetch blood requests' });
  }
});

module.exports = router;
