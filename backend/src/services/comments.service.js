import mongoose from 'mongoose';

import { Comment } from '../models/comment.model.js';
import { Post } from '../models/post.model.js';
import { User } from '../models/user.model.js';
import { DEMO_USER_ID } from '../config/prototype.js';
import { ApiError } from '../utils/api-error.js';

export async function listPostComments({
  postId,
  postModel = Post,
  commentModel = Comment,
  userModel = User,
}) {
  const post = await postModel.findById(postId).lean();
  if (!post) throw new ApiError(404, 'Post not found.');

  const demoUser = await userModel.findById(DEMO_USER_ID).lean();
  if (!demoUser) throw new ApiError(503, 'Prototype user is not initialized.');

  return commentModel
    .find({ postId: new mongoose.Types.ObjectId(postId) })
    .sort({ createdAt: 1 })
    .lean();
}

export async function createPostComment({
  postId,
  text,
  postModel = Post,
  commentModel = Comment,
  userModel = User,
}) {
  const post = await postModel.findById(postId).lean();
  if (!post) throw new ApiError(404, 'Post not found.');
  const demoUser = await userModel.findById(DEMO_USER_ID);
  if (!demoUser) throw new ApiError(503, 'Prototype user is not initialized.');

  return commentModel.create({
    postId: new mongoose.Types.ObjectId(postId),
    text,
    authorUserId: DEMO_USER_ID,
    authorName: demoUser.name,
  });
}
