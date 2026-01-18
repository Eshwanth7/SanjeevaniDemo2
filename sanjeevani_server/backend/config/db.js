const mongoose = require('mongoose');
const logger = require('../../lib/logger');

const connect = async (uri) => {
  const mongoUri = uri || process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/sanjeevani';

  try {
    await mongoose.connect(mongoUri, {});
    logger.info('Connected to MongoDB: %s', mongoUri);
  } catch (err) {
    logger.warn('Failed to connect to MongoDB at %s - %s', mongoUri, err.message);
    if (process.env.NODE_ENV === 'production') throw err;

    try {
      const { MongoMemoryServer } = require('mongodb-memory-server');
      const mongod = await MongoMemoryServer.create();
      const memUri = mongod.getUri();
      await mongoose.connect(memUri, {});
      logger.info('Using in-memory MongoDB for development: %s', memUri);
    } catch (memErr) {
      logger.error('Failed to start in-memory MongoDB: %s', memErr.message);
      throw memErr;
    }
  }
};

const stop = async () => {
  try {
    await mongoose.disconnect();
    logger.info('Disconnected MongoDB');
  } catch (err) {
    logger.warn('Error disconnecting MongoDB: %s', err.message);
  }
};

module.exports = { connect, stop };
