import {
  getDemoProfile,
  getPrototypeConfig,
  updateDemoProfile,
} from '../services/prototype.service.js';
import { validateProfilePatch } from '../validation/profile.validation.js';

export function createPrototypeController({
  userModel,
  conversationModel,
} = {}) {
  return {
    config: async (request, response) => {
      const config = await getPrototypeConfig({ userModel, conversationModel });
      response.status(200).json({ data: config });
    },
    getProfile: async (request, response) => {
      const user = await getDemoProfile(request.params.userId, userModel);
      response.status(200).json({ data: { user } });
    },
    updateProfile: async (request, response) => {
      const input = validateProfilePatch(request.body);
      const user = await updateDemoProfile(
        request.params.userId,
        input,
        userModel,
      );
      response.status(200).json({ data: { user } });
    },
  };
}
