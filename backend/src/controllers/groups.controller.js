import {
  createGroup,
  findGroup,
  listGroups,
} from '../services/groups.service.js';
import {
  validateGroup,
  validateGroupId,
} from '../validation/groups.validation.js';

export function createGroupsController({ groupModel, userModel } = {}) {
  return {
    list: async (request, response) => {
      const groups = await listGroups(groupModel);
      response.status(200).json({ data: { groups } });
    },
    get: async (request, response) => {
      validateGroupId(request.params.groupId);
      const group = await findGroup(request.params.groupId, groupModel);
      response.status(200).json({ data: { group } });
    },
    create: async (request, response) => {
      const input = validateGroup(request.body);
      const group = await createGroup(input, groupModel, userModel);
      response.status(201).json({ data: { group } });
    },
  };
}
