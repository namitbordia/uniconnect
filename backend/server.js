import { createApp } from './src/app.js';
import { loadConfig } from './src/config/env.js';
import { connectToDatabase } from './src/config/database.js';
import { ensurePrototypeData } from './src/data/prototype-data.js';

async function startServer() {
  const config = loadConfig();
  const app = createApp({
    corsOrigins: config.corsOrigins,
  });
  const server = app.listen(config.port, () => {
    console.info(`UniConnect API listening on port ${config.port}.`);
  });

  server.on('error', (error) => {
    console.error(`HTTP server failed to start (${error.code ?? error.name}).`);
    process.exitCode = 1;
  });

  if (!config.mongodbUri) {
    console.error(
      'MONGODB_URI is not set. The API will remain available in degraded mode; set it in backend/.env to enable database-backed features.',
    );
    return;
  }

  try {
    await connectToDatabase(config.mongodbUri);
    await ensurePrototypeData();
  } catch (error) {
    console.error(
      `MongoDB initialization failed (${error.name}). Check MONGODB_URI and Atlas network access; the API will remain available in degraded mode.`,
    );
    return;
  }

  console.info('MongoDB connection established.');
}

startServer().catch((error) => {
  console.error(`UniConnect API startup failed: ${error.message}`);
  process.exitCode = 1;
});
