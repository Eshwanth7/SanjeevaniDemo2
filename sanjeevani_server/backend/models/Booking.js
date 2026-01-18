const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema({
  name: { type: String, required: true },
  contact: { type: String },
  centerId: { type: mongoose.Schema.Types.ObjectId, ref: 'DiagnosticCenter' },
  centerName: { type: String },
  tests: [
    {
      name: String,
      price: Number,
    }
  ],
  total: Number,
  appointmentDate: { type: Date },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('Booking', bookingSchema);
