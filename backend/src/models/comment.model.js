import mongoose from 'mongoose';

const commentSchema = new mongoose.Schema(
  {
    postId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Post',
      required: true,
    },
    authorUserId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    text: { type: String, required: true, trim: true, maxlength: 1000 },
    authorName: { type: String, required: true, default: 'Campus member' },
  },
  { timestamps: true },
);

commentSchema.index({ postId: 1, createdAt: 1 });

export const Comment = mongoose.model('Comment', commentSchema);
