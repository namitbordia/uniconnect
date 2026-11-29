import mongoose from 'mongoose';

const groupSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true, minlength: 3, maxlength: 80 },
    description: {
      type: String,
      required: true,
      trim: true,
      minlength: 5,
      maxlength: 500,
    },
    category: { type: String, required: true, enum: ['Project', 'Study'] },
    creatorUserId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
    creatorLabel: {
      type: String,
      required: true,
      default: 'UniConnect Demo Student',
    },
    memberUserIds: {
      type: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
      default: [],
    },
  },
  { timestamps: true },
);

groupSchema.index({ createdAt: -1 });

export const Group = mongoose.model('Group', groupSchema);
