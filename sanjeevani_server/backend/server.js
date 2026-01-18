require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const logger = require('../lib/logger');
const kafka = require('../lib/kafka');
const db = require('./config/db');

const bloodRouter = require('./routes/blood');
const bookingRouter = require('./routes/booking');
const diagnosticRouter = require('./routes/diagnostic');
const authRouter = require('./routes/auth');

const app = express();
app.use(cors());
app.use(bodyParser.json());

app.use('/api/auth', authRouter);
app.use('/api/blood', bloodRouter);
app.use('/api/bookings', bookingRouter);
app.use('/api/diagnostic-centers', diagnosticRouter);

app.get('/', (req, res) => res.send('Sanjeevani Backend (structured)'));

app.get('/health', (req, res) => {
  const kafkaConfigured = !!(process.env.KAFKA_BROKERS && process.env.KAFKA_BROKERS.length);
  res.json({ status: 'ok', env: process.env.NODE_ENV || 'development', kafka: kafkaConfigured ? 'configured' : 'disabled' });
});

if (require.main === module) {
  (async () => {
    try {
      await db.connect();
      await kafka.init();

      const PORT = process.env.PORT || 3000;
      const server = app.listen(PORT, () => logger.info(`Backend server running on port ${PORT}`));

      const shutdown = async () => {
        logger.info('Shutting down backend server...');
        server.close(async () => {
          await kafka.stop();
          await db.stop();
          process.exit(0);
        });
      };

      process.on('SIGINT', shutdown);
      process.on('SIGTERM', shutdown);
    } catch (err) {
      logger.error('Failed to start backend server: %s', err.message);
      process.exit(1);
    }
  })();
}

module.exports = app;
