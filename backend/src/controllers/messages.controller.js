import {
  createConversationMessage,
  listConversationMessages,
  listConversations,
} from '../services/messages.service.js';
import {
  validateConversationId,
  validateMessage,
} from '../validation/messages.validation.js';

export function createMessagesController({
  conversationModel,
  messageModel,
  userModel,
} = {}) {
  return {
    conversations: async (request, response) => {
      const conversations = await listConversations({
        conversationModel,
        messageModel,
      });
      response.status(200).json({ data: { conversations } });
    },
    list: async (request, response) => {
      validateConversationId(request.params.conversationId);
      const messages = await listConversationMessages({
        conversationId: request.params.conversationId,
        conversationModel,
        messageModel,
      });
      response.status(200).json({ data: { messages } });
    },
    create: async (request, response) => {
      validateConversationId(request.params.conversationId);
      const input = validateMessage(request.body);
      const message = await createConversationMessage({
        conversationId: request.params.conversationId,
        ...input,
        conversationModel,
        messageModel,
        userModel,
      });
      response.status(200).json({ data: { message } });
    },
  };
}
