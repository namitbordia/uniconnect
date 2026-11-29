import { Router } from 'express';

import { createPrototypeController } from '../controllers/prototype.controller.js';
import { requireDatabase } from '../middleware/require-database.js';

export function prototypeRouter({
  userModel,
  conversationModel,
  databaseReady = () => true,
} = {}) {
  const router = Router();
  const controller = createPrototypeController({ userModel, conversationModel });
  router.use(requireDatabase(databaseReady));
  router.get('/', controller.config);
  router.get('/users/:userId', controller.getProfile);
  router.patch('/users/:userId', controller.updateProfile);
  return router;
}
