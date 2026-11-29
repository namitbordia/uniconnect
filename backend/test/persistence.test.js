import assert from 'node:assert/strict';
import { once } from 'node:events';
import { test } from 'node:test';

import { createApp } from '../src/app.js';
import {
  DEMO_CONVERSATION_ID,
  DEMO_USER_ID,
  demoConversationProfile,
  demoUserProfile,
} from '../src/config/prototype.js';
import { ensurePrototypeData } from '../src/data/prototype-data.js';
import { sampleFeedPosts } from '../src/data/sample-posts.js';

const postId = '65f100000000000000000001';
const anotherPostId = '65f100000000000000000002';

function query(value) {
  return {
    sort(sortBy) {
      if (Array.isArray(value)) {
        const [field, direction] = Object.entries(sortBy)[0];
        value.sort(
          (left, right) =>
            direction *
            (left[field] > right[field] ? 1 : left[field] < right[field] ? -1 : 0),
        );
      }
      return this;
    },
    limit() {
      return this;
    },
    lean: async () => value,
    then: (resolve, reject) => Promise.resolve(value).then(resolve, reject),
  };
}

function createUserModel() {
  const users = new Map();
  const demo = {
    _id: DEMO_USER_ID,
    ...demoUserProfile,
    save: async function save() {
      users.set(String(this._id), this);
    },
  };
  users.set(DEMO_USER_ID, demo);
  return {
    users,
    findById: (id) => query(users.get(String(id)) ?? null),
    updateOne: async (filter, update) => {
      if (!users.has(String(filter._id))) {
        const inserted = {
          ...update.$setOnInsert,
          save: async function save() {
            users.set(String(this._id), this);
          },
        };
        users.set(String(filter._id), inserted);
      }
    },
  };
}

function createPostModel() {
  const posts = new Map([
    [postId, { _id: postId }],
    [anotherPostId, { _id: anotherPostId }],
  ]);
  return {
    posts,
    findById: (id) => query(posts.get(String(id)) ?? null),
    updateOne: async (filter, update) => {
      if (!posts.has(String(filter._id))) {
        posts.set(String(filter._id), update.$setOnInsert);
      }
    },
  };
}

function createCommentModel() {
  const comments = [];
  let nextId = 1;
  return {
    comments,
    find: ({ postId: filterPostId }) =>
      query(
        comments.filter(
          (comment) => String(comment.postId) === String(filterPostId),
        ),
      ),
    create: async (data) => {
      const comment = {
        ...data,
        _id: String(nextId++).padStart(24, '0'),
        createdAt: new Date(),
        updatedAt: new Date(),
      };
      comments.push(comment);
      return comment;
    },
  };
}

function createGroupModel() {
  const groups = [];
  let nextId = 1;
  return {
    groups,
    find: () => query([...groups]),
    findById: (id) =>
      query(groups.find((group) => group._id === String(id)) ?? null),
    create: async (data) => {
      const group = {
        ...data,
        _id: String(nextId++).padStart(24, '0'),
        createdAt: new Date(),
        updatedAt: new Date(),
      };
      groups.push(group);
      return group;
    },
  };
}

function createConversationModel() {
  const conversation = {
    _id: DEMO_CONVERSATION_ID,
    ...demoConversationProfile,
    memberUserIds: [DEMO_USER_ID],
    createdAt: new Date('2026-01-01T00:00:00Z'),
  };
  return {
    conversation,
    findById: (id) =>
      query(String(id) === DEMO_CONVERSATION_ID ? conversation : null),
    updateOne: async () => {},
  };
}

function createMessageModel() {
  const messages = [];
  let nextId = 1;
  return {
    messages,
    find: ({ conversationId }) =>
      query(
        messages.filter(
          (message) =>
            String(message.conversationId) === String(conversationId),
        ),
      ),
    findOne: (filter) => {
      const matching = messages.filter((message) =>
        Object.entries(filter).every(
          ([key, value]) => String(message[key]) === String(value),
        ),
      );
      return query(matching[0] ?? null);
    },
    create: async (data) => {
      if (
        messages.some(
          (message) =>
            message.conversationId === data.conversationId &&
            message.clientMessageId === data.clientMessageId,
        )
      ) {
        const error = new Error('Duplicate message.');
        error.code = 11000;
        throw error;
      }
      const message = {
        ...data,
        _id: String(nextId++).padStart(24, '0'),
        createdAt: new Date(),
      };
      messages.push(message);
      return message;
    },
    updateOne: async () => {},
  };
}

async function startTestServer(t, models = {}, { databaseReady = true } = {}) {
  const server = createApp({
    ...models,
    databaseReady: () => databaseReady,
  }).listen(0);
  await once(server, 'listening');
  t.after(
    () =>
      new Promise((resolve, reject) => {
        server.close((error) => (error ? reject(error) : resolve()));
      }),
  );
  const address = server.address();
  assert.notEqual(address, null);
  assert.equal(typeof address, 'object');
  return `http://127.0.0.1:${address.port}`;
}

async function request(baseUrl, path, { method = 'GET', body } = {}) {
  return fetch(`${baseUrl}${path}`, {
    method,
    headers: body === undefined ? {} : { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
}

function createTestModels() {
  return {
    userModel: createUserModel(),
    postModel: createPostModel(),
    commentModel: createCommentModel(),
    groupModel: createGroupModel(),
    conversationModel: createConversationModel(),
    messageModel: createMessageModel(),
  };
}

test('comments persist for the matching post and use the prototype user', async (t) => {
  const models = createTestModels();
  const baseUrl = await startTestServer(t, models);

  const created = await request(baseUrl, `/api/posts/${postId}/comments`, {
    method: 'POST',
    body: { text: '  Looking forward to this!  ' },
  });
  assert.equal(created.status, 201);
  const createdComment = (await created.json()).data.comment;
  assert.equal(createdComment.text, 'Looking forward to this!');
  assert.equal(createdComment.postId, postId);
  assert.equal(createdComment.authorName, demoUserProfile.name);
  assert.equal(createdComment.authorUserId, DEMO_USER_ID);

  const correctPost = await request(
    baseUrl,
    `/api/posts/${postId}/comments`,
  );
  assert.equal((await correctPost.json()).data.comments.length, 1);
  const otherPost = await request(
    baseUrl,
    `/api/posts/${anotherPostId}/comments`,
  );
  assert.deepEqual((await otherPost.json()).data.comments, []);
});

test('comments reject empty input, invalid IDs, and missing posts', async (t) => {
  const baseUrl = await startTestServer(t, createTestModels());
  assert.equal(
    (
      await request(baseUrl, `/api/posts/${postId}/comments`, {
        method: 'POST',
        body: { text: '   ' },
      })
    ).status,
    400,
  );
  assert.equal(
    (
      await request(baseUrl, '/api/posts/not-an-id/comments', {
        method: 'POST',
        body: { text: 'Hello' },
      })
    ).status,
    400,
  );
  assert.equal(
    (
      await request(baseUrl, '/api/posts/65f100000000000000000099/comments')
    ).status,
    404,
  );
});

test('groups are persistent and include the stable demo creator as a member', async (t) => {
  const models = createTestModels();
  const baseUrl = await startTestServer(t, models);
  const created = await request(baseUrl, '/api/groups', {
    method: 'POST',
    body: {
      name: 'Robotics Lab',
      description: 'Build and test campus robotics projects.',
      category: 'Project',
    },
  });
  assert.equal(created.status, 201);
  const group = (await created.json()).data.group;
  assert.equal(group.creatorUserId, DEMO_USER_ID);
  assert.equal(group.creatorLabel, demoUserProfile.name);
  assert.deepEqual(group.memberUserIds, [DEMO_USER_ID]);

  const list = await request(baseUrl, '/api/groups');
  assert.equal((await list.json()).data.groups.length, 1);
  const details = await request(baseUrl, `/api/groups/${group._id}`);
  assert.equal((await details.json()).data.group.name, 'Robotics Lab');

  const invalid = await request(baseUrl, '/api/groups', {
    method: 'POST',
    body: { name: 'x', description: '', category: 'Social' },
  });
  assert.equal(invalid.status, 400);
});

test('profile updates persist and reject invalid or unknown users', async (t) => {
  const models = createTestModels();
  const baseUrl = await startTestServer(t, models);
  const update = await request(
    baseUrl,
    `/api/users/${DEMO_USER_ID}`,
    {
      method: 'PATCH',
      body: { name: 'Taylor Student', course: 'Design', bio: 'Hello campus.' },
    },
  );
  assert.equal(update.status, 200);
  assert.equal((await update.json()).data.user.name, 'Taylor Student');

  const reload = await request(baseUrl, `/api/users/${DEMO_USER_ID}`);
  assert.equal((await reload.json()).data.user.course, 'Design');
  assert.equal(
    (
      await request(baseUrl, `/api/users/${DEMO_USER_ID}`, {
        method: 'PATCH',
        body: { name: '   ' },
      })
    ).status,
    400,
  );
  assert.equal(
    (
      await request(baseUrl, '/api/users/65f100000000000000000099')
    ).status,
    404,
  );
});

test('messages persist chronologically and repeated client IDs are idempotent', async (t) => {
  const models = createTestModels();
  const baseUrl = await startTestServer(t, models);
  const path = `/api/conversations/${DEMO_CONVERSATION_ID}/messages`;
  const payload = {
    text: 'Persistent demo message',
    clientMessageId: 'message-client-1',
  };

  const sent = await request(baseUrl, path, { method: 'POST', body: payload });
  assert.equal(sent.status, 200);
  assert.equal((await sent.json()).data.message.isDemoUser, true);
  const repeated = await request(baseUrl, path, {
    method: 'POST',
    body: payload,
  });
  assert.equal((await repeated.json()).data.message._id, '000000000000000000000001');
  assert.equal(models.messageModel.messages.length, 1);

  const history = await request(baseUrl, path);
  const returnedMessages = (await history.json()).data.messages;
  assert.equal(returnedMessages.length, 1);
  assert.equal(returnedMessages[0].text, payload.text);
});

test('prototype config and APIs are public and need no session', async (t) => {
  const baseUrl = await startTestServer(t, createTestModels());
  const config = await request(baseUrl, '/api/prototype');
  assert.equal(config.status, 200);
  const data = (await config.json()).data;
  assert.equal(data.demoUserId, DEMO_USER_ID);
  assert.equal(data.demoConversationId, DEMO_CONVERSATION_ID);
  assert.equal(data.demoUser.name, demoUserProfile.name);

  const removedAccountRoute = await request(baseUrl, '/api/accounts/session');
  assert.equal(removedAccountRoute.status, 404);
  assert.equal((await request(baseUrl, '/api/groups')).status, 200);
});

test('database unavailable and nonexistent resources return explicit errors', async (t) => {
  const disconnectedUrl = await startTestServer(
    t,
    {},
    { databaseReady: false },
  );
  assert.equal(
    (await request(disconnectedUrl, '/api/groups')).status,
    503,
  );

  const baseUrl = await startTestServer(t, createTestModels());
  assert.equal(
    (
      await request(
        baseUrl,
        '/api/conversations/65f100000000000000000099/messages',
      )
    ).status,
    404,
  );
});

test('prototype data seeding is stable and idempotent', async () => {
  const users = new Map();
  const conversations = new Map();
  const messages = new Map();
  const posts = new Map();
  const createUpsert = (store) => async (filter, update) => {
    const key = String(filter._id ?? `${filter.conversationId}:${filter.clientMessageId}`);
    if (!store.has(key)) store.set(key, update.$setOnInsert);
  };
  const userModel = { updateOne: createUpsert(users) };
  const conversationModel = { updateOne: createUpsert(conversations) };
  const messageModel = { updateOne: createUpsert(messages) };
  const postModel = { updateOne: createUpsert(posts) };
  const options = { userModel, conversationModel, messageModel, postModel };

  await ensurePrototypeData(options);
  await ensurePrototypeData(options);

  assert.equal(users.size, 1);
  assert.equal(conversations.size, 1);
  assert.equal(messages.size, 2);
  assert.equal(posts.size, sampleFeedPosts.length);
});
