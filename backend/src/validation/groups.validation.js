import mongoose from 'mongoose';

import { ApiError } from '../utils/api-error.js';

export function validateGroupId(groupId) {
  if (!mongoose.isValidObjectId(groupId)) {
    throw new ApiError(400, 'Group ID is invalid.');
  }
}

export function validateGroup(body) {
  if (body === null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, 'Request body must be a JSON object.');
  }

  const name = typeof body.name === 'string' ? body.name.trim() : '';
  const description =
    typeof body.description === 'string' ? body.description.trim() : '';
  const category = body.category;

  if (name.length < 3 || name.length > 80) {
    throw new ApiError(400, 'Group name must be between 3 and 80 characters.');
  }
  if (description.length < 5 || description.length > 500) {
    throw new ApiError(
      400,
      'Group description must be between 5 and 500 characters.',
    );
  }
  if (category !== 'Project' && category !== 'Study') {
    throw new ApiError(400, 'Group category must be Project or Study.');
  }

  return { name, description, category };
}
