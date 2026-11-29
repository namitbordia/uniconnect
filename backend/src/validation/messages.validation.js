import mongoose from 'mongoose';

import { DEMO_CONVERSATION_ID } from '../config/prototype.js';
import { ApiError } from '../utils/api-error.js';

export function validateConversationId(conversationId) {
  if (
    !mongoose.isValidObjectId(conversationId) ||
    conversationId !== DEMO_CONVERSATION_ID
  ) {
    throw new ApiError(404, 'Conversation not found.');
  }
}

export function validateMessage(body) {
  if (body === null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, 'Request body must be a JSON object.');
  }
  const text = typeof body.text === 'string' ? body.text.trim() : '';
  const clientMessageId =
    typeof body.clientMessageId === 'string' ? body.clientMessageId.trim() : '';
  if (text.length < 1 || text.length > 2000) {
    throw new ApiError(400, 'Message must be between 1 and 2000 characters.');
  }
  if (clientMessageId.length < 1 || clientMessageId.length > 100) {
    throw new ApiError(400, 'A valid client message ID is required.');
  }
  return { text, clientMessageId };
}
