import { DEMO_CONVERSATION_ID, DEMO_USER_ID } from '../config/prototype.js';
import { Conversation } from '../models/conversation.model.js';
import { User } from '../models/user.model.js';
import { ApiError } from '../utils/api-error.js';

function serializeDemoUser(user) {
  const result =
    typeof user.toObject === 'function' ? user.toObject() : { ...user };
  delete result.passwordHash;
  delete result.__v;
  return result;
}

export async function getPrototypeConfig({
  userModel = User,
  conversationModel = Conversation,
} = {}) {
  const [demoUser, demoConversation] = await Promise.all([
    userModel.findById(DEMO_USER_ID).lean(),
    conversationModel.findById(DEMO_CONVERSATION_ID).lean(),
  ]);
  if (!demoUser || !demoConversation) {
    throw new ApiError(503, 'Prototype data is not initialized.');
  }
  return {
    demoUser: serializeDemoUser(demoUser),
    demoConversation,
    demoUserId: DEMO_USER_ID,
    demoConversationId: DEMO_CONVERSATION_ID,
  };
}

export async function getDemoProfile(userId, userModel = User) {
  if (userId !== DEMO_USER_ID) throw new ApiError(404, 'User not found.');
  const user = await userModel.findById(userId).lean();
  if (!user) throw new ApiError(404, 'User not found.');
  return serializeDemoUser(user);
}

export async function updateDemoProfile(userId, input, userModel = User) {
  if (userId !== DEMO_USER_ID) throw new ApiError(404, 'User not found.');
  const user = await userModel.findById(userId);
  if (!user) throw new ApiError(404, 'User not found.');
  Object.assign(user, input);
  await user.save();
  return serializeDemoUser(user);
}
