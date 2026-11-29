import mongoose from 'mongoose';

const conversationSchema = new mongoose.Schema(
  {
    title: { type: String, required: true, trim: true, maxlength: 80 },
    initials: { type: String, required: true, maxlength: 4 },
    color: { type: String, required: true, match: /^#[0-9A-Fa-f]{6}$/ },
    memberUserIds: {
      type: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
      required: true,
    },
    isPrototype: { type: Boolean, default: true, immutable: true },
  },
  { timestamps: true },
);

export const Conversation = mongoose.model(
  'Conversation',
  conversationSchema,
);
