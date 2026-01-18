const mongoose = require('mongoose');

const bloodRequestSchema = new mongoose.Schema({
  name: { type: String, required: true },
  bloodGroup: { type: String, required: true },
  hospital: { type: String },
  contact: { type: String },
  purpose: { type: String },
  units: { type: Number },
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('BloodRequest', bloodRequestSchema);
