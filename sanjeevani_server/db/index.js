const mongoose = require('mongoose');
let mongodInstance = null;
let isUsingMemoryServer = false;

// Try connecting to provided URI (env or argument). If it fails and we're in a non-production
// environment, fall back to mongodb-memory-server automatically for a smooth developer experience.
const connect = async (uri) => {
  const mongoUri = uri || process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/sanjeevani';

  try {
    await mongoose.connect(mongoUri, {
      // options can be provided here if needed
    });
    console.log('Connected to MongoDB:', mongoUri);
    return;
  } catch (err) {
    console.warn(' Failed to connect to MongoDB at', mongoUri, '-', err.message);

    // If running in production, don't silently start an in-memory DB
    if (process.env.NODE_ENV === 'production') throw err;

    // Lazy-load mongodb-memory-server to avoid adding it in production bundles
    try {
      const { MongoMemoryServer } = require('mongodb-memory-server');
      mongodInstance = await MongoMemoryServer.create();
      const memUri = mongodInstance.getUri();
      await mongoose.connect(memUri, {});
      isUsingMemoryServer = true;
      console.log('Connected to in-memory MongoDB for development:', memUri);
    } catch (memErr) {
      console.error('Failed to start in-memory MongoDB:', memErr);
      throw memErr;
    }
  }
};

const stop = async () => {
  try {
    await mongoose.disconnect();
    if (mongodInstance) {
      await mongodInstance.stop();
      mongodInstance = null;
      isUsingMemoryServer = false;
    }
    console.log('Disconnected MongoDB');
  } catch (err) {
    console.warn('Error disconnecting MongoDB:', err);
  }
};

const bloodRequestSchema = new mongoose.Schema({
  name: { type: String, required: true },
  bloodGroup: { type: String, required: true },
  hospital: { type: String },
  contact: { type: String },
  purpose: { type: String },
  units: { type: Number },
  createdAt: { type: Date, default: Date.now },
});

const BloodRequest = mongoose.model('BloodRequest', bloodRequestSchema);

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

const DiagnosticCenter = mongoose.model('DiagnosticCenter', diagnosticCenterSchema);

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

const Booking = mongoose.model('Booking', bookingSchema);

module.exports = { connect, stop, BloodRequest, DiagnosticCenter, Booking, _isUsingMemoryServer: () => isUsingMemoryServer };
