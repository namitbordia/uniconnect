import {
  createPostComment,
  listPostComments,
} from '../services/comments.service.js';
import {
  validateComment,
  validatePostId,
} from '../validation/comments.validation.js';

export function createCommentsController({
  postModel,
  commentModel,
  userModel,
} = {}) {
  return {
    list: async (request, response) => {
      validatePostId(request.params.postId);
      const comments = await listPostComments({
        postId: request.params.postId,
        postModel,
        commentModel,
        userModel,
      });
      response.status(200).json({ data: { comments } });
    },
    create: async (request, response) => {
      validatePostId(request.params.postId);
      const input = validateComment(request.body);
      const comment = await createPostComment({
        postId: request.params.postId,
        ...input,
        postModel,
        commentModel,
        userModel,
      });
      response.status(201).json({ data: { comment } });
    },
  };
}
