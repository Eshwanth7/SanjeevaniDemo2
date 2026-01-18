const request = require('supertest');
const { MongoMemoryServer } = require('mongodb-memory-server');
const mongoose = require('mongoose');
const db = require('../db');
const app = require('../server');

let mongoServer;

beforeAll(async () => {
  mongoServer = await MongoMemoryServer.create();
  const uri = mongoServer.getUri();
  await db.connect(uri);
});

afterAll(async () => {
  await db.stop();
  if (mongoServer) await mongoServer.stop();
});

test('POST /booking saves to DB', async () => {
  const payload = {
    name: 'Test Booker',
    contact: '999',
    centerName: 'City Diagnostics',
    tests: [{ name: 'CBC', price: 500 }],
    total: 500,
    appointmentDate: new Date().toISOString()
  };

  const res = await request(app).post('/booking').send(payload).expect(201);
  expect(res.body.data.name).toBe(payload.name);

  const saved = await db.Booking.findOne({ name: payload.name });
  expect(saved).not.toBeNull();
  expect(saved.total).toBe(payload.total);
});