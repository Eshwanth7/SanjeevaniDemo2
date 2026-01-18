const { MongoMemoryServer } = require('mongodb-memory-server');
const db = require('./db');
const app = require('./server');

(async () => {
  const mongod = await MongoMemoryServer.create();
  const uri = mongod.getUri();
  await db.connect(uri);
  const PORT = process.env.PORT || 3000;
  const server = app.listen(PORT, () => console.log(`✅ Dev server running on port ${PORT} using in-memory MongoDB`));

  const shutdown = async () => {
    console.log('Shutting down dev server...');
    server.close(async () => {
      await mongod.stop();
      process.exit(0);
    });
  };

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
})();