import { Router } from 'express';
import rateLimit from 'express-rate-limit';

import { createCommentsController } from '../controllers/comments.controller.js';
import { requireDatabase } from '../middleware/require-database.js';

export function commentsRouter({
  postModel,
  commentModel,
  userModel,
  databaseReady = () => true,
} = {}) {
  const router = Router();
  const controller = createCommentsController({
    postModel,
    commentModel,
    userModel,
  });
  const submitLimit = rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 30,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    message: { error: { message: 'Too many comments. Please try again later.' } },
  });

  router.use(requireDatabase(databaseReady));
  router.get('/:postId/comments', controller.list);
  router.post('/:postId/comments', submitLimit, controller.create);
  return router;
}
