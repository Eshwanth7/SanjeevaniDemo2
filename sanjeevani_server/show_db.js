const mongoose = require('mongoose');
const db = require('./db');

(async () => {
  console.log('mongoose readyState (0 disconnected, 1 connected):', mongoose.connection.readyState);
  try {
    console.log('isUsingMemoryServer:', typeof db._isUsingMemoryServer === 'function' ? db._isUsingMemoryServer() : 'unknown');
    console.log('connection db name:', mongoose.connection.name);
    console.log('connection host(s):', mongoose.connection.client?.topology?.s?.description?.servers || mongoose.connection.host || 'n/a');
  } catch (err) {
    console.error('Error reading mongoose info:', err.message);
  }
  process.exit(0);
})();