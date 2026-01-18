const { MongoClient } = require('mongodb');

(async () => {
  const uri = process.env.MONGO_URI || 'mongodb://127.0.0.1:27017/sanjeevani';
  const client = new MongoClient(uri);
  try {
    await client.connect();
    const db = client.db();
    const bookings = await db.collection('bookings').find().sort({ createdAt: -1 }).limit(10).toArray();
    console.log('Found', bookings.length, 'bookings:');
    console.log(JSON.stringify(bookings, null, 2));
  } catch (err) {
    console.error('Error:', err.message);
  } finally {
    await client.close();
  }
})();