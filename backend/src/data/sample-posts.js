import { Post } from '../models/post.model.js';

export const sampleFeedPosts = [
  {
    id: '65f100000000000000000001',
    title: 'Campus navigation prototype',
  },
  {
    id: '65f100000000000000000002',
    title: 'Genetics study group',
  },
];

export async function ensureSamplePosts(postModel = Post) {
  await Promise.all(
    sampleFeedPosts.map(({ id, title }) =>
      postModel.updateOne(
        { _id: id },
        { $setOnInsert: { _id: id, title } },
        { upsert: true },
      ),
    ),
  );
}
