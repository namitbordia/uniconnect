import assert from 'node:assert/strict';
import { test } from 'node:test';

import { loadConfig } from '../src/config/env.js';

test('configuration allows the API to start without MongoDB', () => {
  const originalUri = process.env.MONGODB_URI;
  delete process.env.MONGODB_URI;

  try {
    assert.equal(loadConfig().mongodbUri, undefined);
  } finally {
    if (originalUri === undefined) {
      delete process.env.MONGODB_URI;
    } else {
      process.env.MONGODB_URI = originalUri;
    }
  }
});
