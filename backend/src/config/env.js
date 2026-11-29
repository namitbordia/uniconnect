import 'dotenv/config';

export function loadConfig() {
  const portValue = process.env.PORT ?? '3000';
  const port = Number(portValue);

  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be an integer between 1 and 65535.');
  }

  const mongodbUri = process.env.MONGODB_URI?.trim();

  const corsOrigins = (process.env.CORS_ORIGIN ?? 'http://localhost:3000')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);

  if (corsOrigins.length === 0) {
    throw new Error('CORS_ORIGIN must contain at least one origin.');
  }

  return { port, mongodbUri, corsOrigins };
}
