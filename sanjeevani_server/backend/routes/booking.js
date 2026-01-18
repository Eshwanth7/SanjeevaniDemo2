const express = require('express');
const router = express.Router();
const Booking = require('../models/Booking');
const kafka = require('../../lib/kafka');
const logger = require('../../lib/logger');

// POST /api/bookings/
router.post('/', async (req, res) => {
  try {
    const { name, contact, centerId, centerName, tests, total, appointmentDate } = req.body;
    const saved = await Booking.create({ name, contact, centerId, centerName, tests, total, appointmentDate });

    kafka.publish('bookings', saved).catch(err => logger.warn('Kafka publish failed: %s', err.message));

    res.status(201).json({ message: 'Booking saved', data: saved });
  } catch (err) {
    logger.error('Error saving booking: %s', err.message);
    res.status(500).json({ message: 'Failed to save booking' });
  }
});

// GET /api/bookings/
router.get('/', async (req, res) => {
  try {
    const bookings = await Booking.find().lean();
    res.json(bookings);
  } catch (err) {
    logger.error('Error fetching bookings: %s', err.message);
    res.status(500).json({ message: 'Failed to fetch bookings' });
  }
});

module.exports = router;
