import { Router } from 'express';
import rateLimit from 'express-rate-limit';

import { createGroupsController } from '../controllers/groups.controller.js';
import { requireDatabase } from '../middleware/require-database.js';

export function groupsRouter({
  groupModel,
  userModel,
  databaseReady = () => true,
} = {}) {
  const router = Router();
  const controller = createGroupsController({ groupModel, userModel });
  const createLimit = rateLimit({
    windowMs: 60 * 60 * 1000,
    limit: 10,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    message: { error: { message: 'Too many groups created. Try again later.' } },
  });

  router.use(requireDatabase(databaseReady));
  router.get('/', controller.list);
  router.get('/:groupId', controller.get);
  router.post('/', createLimit, controller.create);
  return router;
}
