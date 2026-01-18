const mongoose = require('mongoose');

const diagnosticCenterSchema = new mongoose.Schema({
  name: { type: String, required: true },
  address: { type: String },
  distance: { type: Number },
  tests: [
    {
      name: String,
      description: String,
      price: Number,
    }
  ],
  createdAt: { type: Date, default: Date.now },
});

module.exports = mongoose.model('DiagnosticCenter', diagnosticCenterSchema);
