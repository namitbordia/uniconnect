import {
  DEMO_CONVERSATION_ID,
  DEMO_USER_ID,
  demoConversationProfile,
  demoUserProfile,
} from '../config/prototype.js';
import { Conversation } from '../models/conversation.model.js';
import { Message } from '../models/message.model.js';
import { User } from '../models/user.model.js';
import { ensureSamplePosts } from './sample-posts.js';

const initialMessages = [
  {
    clientMessageId: 'prototype-welcome-1',
    senderUserId: DEMO_CONVERSATION_ID,
    senderName: demoConversationProfile.title,
    text: 'Hey Alex! Welcome to your UniConnect demo chat.',
    createdAt: new Date('2026-01-01T10:00:00.000Z'),
  },
  {
    clientMessageId: 'prototype-welcome-2',
    senderUserId: DEMO_USER_ID,
    senderName: demoUserProfile.name,
    text: 'Thanks! I am exploring the campus community.',
    createdAt: new Date('2026-01-01T10:01:00.000Z'),
  },
];

export async function ensurePrototypeData({
  userModel = User,
  conversationModel = Conversation,
  messageModel = Message,
  postModel,
} = {}) {
  await userModel.updateOne(
    { _id: DEMO_USER_ID },
    { $setOnInsert: { _id: DEMO_USER_ID, ...demoUserProfile } },
    { upsert: true },
  );
  await conversationModel.updateOne(
    { _id: DEMO_CONVERSATION_ID },
    {
      $setOnInsert: {
        _id: DEMO_CONVERSATION_ID,
        ...demoConversationProfile,
        memberUserIds: [DEMO_USER_ID],
        isPrototype: true,
      },
    },
    { upsert: true },
  );
  await Promise.all(
    initialMessages.map((message) =>
      messageModel.updateOne(
        {
          conversationId: DEMO_CONVERSATION_ID,
          clientMessageId: message.clientMessageId,
        },
        {
          $setOnInsert: {
            ...message,
            conversationId: DEMO_CONVERSATION_ID,
            isDemoUser: message.senderUserId === DEMO_USER_ID,
          },
        },
        { upsert: true },
      ),
    ),
  );
  await ensureSamplePosts(postModel);
}
