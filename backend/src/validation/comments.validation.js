import mongoose from 'mongoose';

import { ApiError } from '../utils/api-error.js';

export function validatePostId(postId) {
  if (!mongoose.isValidObjectId(postId)) {
    throw new ApiError(400, 'Post ID is invalid.');
  }
}

export function validateComment(body) {
  if (body === null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, 'Request body must be a JSON object.');
  }
  if (typeof body.text !== 'string') {
    throw new ApiError(400, 'Comment text is required.');
  }

  const text = body.text.trim();
  if (text.length < 1 || text.length > 1000) {
    throw new ApiError(400, 'Comment must be between 1 and 1000 characters.');
  }
  return { text };
}
