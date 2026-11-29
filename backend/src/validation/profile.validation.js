import { ApiError } from '../utils/api-error.js';

export function validateProfilePatch(body) {
  if (body === null || typeof body !== 'object' || Array.isArray(body)) {
    throw new ApiError(400, 'Request body must be a JSON object.');
  }

  const allowedFields = new Set([
    'name',
    'college',
    'course',
    'academicYear',
    'bio',
    'interests',
    'skills',
  ]);
  const keys = Object.keys(body);
  if (keys.length === 0 || keys.some((key) => !allowedFields.has(key))) {
    throw new ApiError(400, 'Profile contains no fields or unsupported fields.');
  }

  const result = {};
  for (const field of ['name', 'college', 'course', 'academicYear', 'bio']) {
    if (body[field] === undefined) continue;
    if (typeof body[field] !== 'string') {
      throw new ApiError(400, `${field} must be a string.`);
    }
    const value = body[field].trim();
    const limits = {
      name: [1, 80],
      college: [0, 120],
      course: [0, 120],
      academicYear: [0, 40],
      bio: [0, 500],
    }[field];
    if (value.length < limits[0] || value.length > limits[1]) {
      throw new ApiError(400, `${field} has an invalid length.`);
    }
    result[field] = value;
  }

  for (const field of ['interests', 'skills']) {
    if (body[field] === undefined) continue;
    if (
      !Array.isArray(body[field]) ||
      body[field].length > 30 ||
      body[field].some(
        (value) =>
          typeof value !== 'string' ||
          value.trim().length < 1 ||
          value.trim().length > 40,
      )
    ) {
      throw new ApiError(400, `${field} must contain up to 30 short strings.`);
    }
    result[field] = body[field].map((value) => value.trim());
  }

  if (result.name === undefined && result.college === undefined &&
      result.course === undefined && result.academicYear === undefined &&
      result.bio === undefined && result.interests === undefined &&
      result.skills === undefined) {
    throw new ApiError(400, 'Profile must include at least one editable field.');
  }
  return result;
}
