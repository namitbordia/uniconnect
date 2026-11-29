import { Group } from '../models/group.model.js';
import { User } from '../models/user.model.js';
import { DEMO_USER_ID } from '../config/prototype.js';
import { ApiError } from '../utils/api-error.js';

export async function listGroups(groupModel = Group) {
  return groupModel.find({}).sort({ createdAt: -1 }).limit(100).lean();
}

export async function findGroup(groupId, groupModel = Group) {
  const group = await groupModel.findById(groupId).lean();
  if (!group) throw new ApiError(404, 'Group not found.');
  return group;
}

export async function createGroup(
  input,
  groupModel = Group,
  userModel = User,
) {
  const demoUser = await userModel.findById(DEMO_USER_ID);
  if (!demoUser) throw new ApiError(503, 'Prototype user is not initialized.');
  return groupModel.create({
    ...input,
    creatorUserId: DEMO_USER_ID,
    creatorLabel: demoUser.name,
    memberUserIds: [DEMO_USER_ID],
  });
}
