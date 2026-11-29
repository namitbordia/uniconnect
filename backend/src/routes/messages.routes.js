import { Router } from 'express';

import { createMessagesController } from '../controllers/messages.controller.js';
import { requireDatabase } from '../middleware/require-database.js';

export function messagesRouter({
  conversationModel,
  messageModel,
  userModel,
  databaseReady = () => true,
} = {}) {
  const router = Router();
  const controller = createMessagesController({
    conversationModel,
    messageModel,
    userModel,
  });
  router.use(requireDatabase(databaseReady));
  router.get('/conversations', controller.conversations);
  router.get('/conversations/:conversationId/messages', controller.list);
  router.post('/conversations/:conversationId/messages', controller.create);
  return router;
}
