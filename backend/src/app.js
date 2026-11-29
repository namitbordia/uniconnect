import cors from 'cors';
import express from 'express';
import helmet from 'helmet';

import { commentsRouter } from './routes/comments.routes.js';
import { groupsRouter } from './routes/groups.routes.js';
import { healthRouter } from './routes/health.routes.js';
import { messagesRouter } from './routes/messages.routes.js';
import { prototypeRouter } from './routes/prototype.routes.js';
import { usersRouter } from './routes/users.routes.js';
import mongoose from 'mongoose';

const defaultCorsOrigins = (process.env.CORS_ORIGIN ?? 'http://localhost:3000')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

export function createApp({
  corsOrigins = defaultCorsOrigins,
  userModel,
  postModel,
  commentModel,
  groupModel,
  conversationModel,
  messageModel,
  databaseReady = () => mongoose.connection.readyState === 1,
} = {}) {
  const app = express();

  app.use(helmet());
  app.use(cors({ origin: corsOrigins }));
  app.use(express.json({ limit: '10kb' }));
  app.use('/api/health', healthRouter);
  app.use(
    '/api/prototype',
    prototypeRouter({ userModel, conversationModel, databaseReady }),
  );
  app.use('/api/users', usersRouter({ userModel, databaseReady }));
  app.use(
    '/api/posts',
    commentsRouter({ postModel, commentModel, userModel, databaseReady }),
  );
  app.use(
    '/api/groups',
    groupsRouter({ groupModel, userModel, databaseReady }),
  );
  app.use(
    '/api/',
    messagesRouter({
      conversationModel,
      messageModel,
      userModel,
      databaseReady,
    }),
  );

  app.use((request, response) => {
    response.status(404).json({ error: { message: 'Route not found.' } });
  });

  app.use((error, request, response, next) => {
    if (response.headersSent) {
      next(error);
      return;
    }

    const status = error.statusCode ?? error.status ?? 500;
    if (status >= 500) {
      console.error(`Unhandled API error (${error.name ?? 'Error'}).`);
    }

    const message =
      error.type === 'entity.parse.failed'
        ? 'Request body must be valid JSON.'
        : error.type === 'entity.too.large'
          ? 'Request body exceeds the 10kb limit.'
          : status < 500
            ? error.message
            : 'An unexpected error occurred.';

    response.status(status).json({ error: { message } });
  });

  return app;
}
