# Sanjeevani Server

Local development setup

1. Option A - Connect to a local MongoDB server
   - Install MongoDB Community Server and start `mongod`.
   - Optionally set `MONGO_URI` environment variable, e.g. `mongodb://127.0.0.1:27017/sanjeevani`.
   - Start the server: `npm start`

2. Option B - Use the built-in in-memory MongoDB (dev fallback)
   - If a MongoDB URI is not available the server will attempt to start an in-memory MongoDB automatically (only in non-production environments).
   - Start: `node dev_start.js` or `npm start` (server will use memory DB if necessary).

3. Test endpoints
   - GET / -> server status
   - GET /health -> health check
   - POST /booking -> save booking
   - GET /bookings -> list bookings

Notes:
- For production, set `NODE_ENV=production` and provide `MONGO_URI`; the server will not use an in-memory DB in production and will fail startup on connection errors.

Kafka integration:
- Set `KAFKA_BROKERS` (comma-separated list of brokers) and `KAFKA_CLIENT_ID` if you want to publish events to Kafka.
- Start consumer worker that will store incoming Kafka messages into MongoDB: `npm run worker:consumer`.

Docker Compose (Local dev: Mongo + Kafka + app) 🔧

1. Copy or create `.env` from `.env.example` and adjust values if needed. The compose file will set sensible defaults for local development.

2. Start everything:

   ```bash
   docker compose up --build
   ```

3. Services:
   - MongoDB: `mongodb://localhost:27017` (DB: `sanjeevani`)
   - Kafka broker: `localhost:9092` (topics: `blood-requests`, `bookings`)
   - Backend API: http://localhost:3000 (health: `/health`)

4. Stop:
   ```bash
   docker compose down
   ```

Logging:
- Use `LOG_LEVEL` env var to control logging verbosity (default: info).
