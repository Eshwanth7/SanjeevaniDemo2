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
  await mongoose.disconnect();
  if (mongoServer) await mongoServer.stop();
});

test('POST /blood-request saves to DB', async () => {
  const payload = {
    name: 'Test User',
    bloodGroup: 'B+',
    hospital: 'Test Hospital',
    contact: '9876543210',
    purpose: 'emergency',
    units: 2
  };

  const res = await request(app).post('/blood-request').send(payload).expect(201);
  expect(res.body.data.name).toBe(payload.name);

  const saved = await db.BloodRequest.findOne({ name: payload.name });
  expect(saved).not.toBeNull();
  expect(saved.bloodGroup).toBe(payload.bloodGroup);
});
