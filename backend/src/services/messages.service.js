import mongoose from 'mongoose';

import { DEMO_CONVERSATION_ID, DEMO_USER_ID } from '../config/prototype.js';
import { Conversation } from '../models/conversation.model.js';
import { Message } from '../models/message.model.js';
import { User } from '../models/user.model.js';
import { ApiError } from '../utils/api-error.js';

export async function listConversations({
  conversationModel = Conversation,
  messageModel = Message,
}) {
  const conversation = await conversationModel
    .findById(DEMO_CONVERSATION_ID)
    .lean();
  if (!conversation) {
    throw new ApiError(503, 'Prototype conversation is not initialized.');
  }
  const lastMessage = await messageModel
    .findOne({ conversationId: DEMO_CONVERSATION_ID })
    .sort({ createdAt: -1 })
    .lean();
  return [
    {
      ...conversation,
      lastMessage: lastMessage?.text ?? '',
      lastMessageAt: lastMessage?.createdAt ?? conversation.createdAt,
    },
  ];
}

export async function listConversationMessages({
  conversationId,
  conversationModel = Conversation,
  messageModel = Message,
}) {
  const conversation = await conversationModel
    .findById(conversationId)
    .lean();
  if (!conversation) throw new ApiError(404, 'Conversation not found.');
  return messageModel
    .find({ conversationId: new mongoose.Types.ObjectId(conversationId) })
    .sort({ createdAt: 1, _id: 1 })
    .lean();
}

export async function createConversationMessage({
  conversationId,
  text,
  clientMessageId,
  conversationModel = Conversation,
  messageModel = Message,
  userModel = User,
}) {
  const conversation = await conversationModel.findById(conversationId);
  if (!conversation) throw new ApiError(404, 'Conversation not found.');
  const demoUser = await userModel.findById(DEMO_USER_ID);
  if (!demoUser) throw new ApiError(503, 'Prototype user is not initialized.');

  const existing = await messageModel.findOne({
    conversationId,
    clientMessageId,
  });
  if (existing) return existing;

  try {
    return await messageModel.create({
      conversationId,
      senderUserId: DEMO_USER_ID,
      senderName: demoUser.name,
      isDemoUser: true,
      text,
      clientMessageId,
    });
  } catch (error) {
    if (error.code !== 11000) throw error;
    const savedMessage = await messageModel.findOne({
      conversationId,
      clientMessageId,
    });
    if (savedMessage) return savedMessage;
    throw error;
  }
}
