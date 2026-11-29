import { Router } from 'express';

import { createPrototypeController } from '../controllers/prototype.controller.js';
import { requireDatabase } from '../middleware/require-database.js';

export function usersRouter({ userModel, databaseReady = () => true } = {}) {
  const router = Router();
  const controller = createPrototypeController({ userModel });
  router.use(requireDatabase(databaseReady));
  router.get('/:userId', controller.getProfile);
  router.patch('/:userId', controller.updateProfile);
  return router;
}
