import mongoose from 'mongoose';

const userSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, trim: true, maxlength: 80 },
    email: {
      type: String,
      default: '',
      lowercase: true,
      trim: true,
      maxlength: 254,
    },
    college: { type: String, trim: true, maxlength: 120, default: '' },
    course: { type: String, trim: true, maxlength: 120, default: '' },
    academicYear: { type: String, trim: true, maxlength: 40, default: '' },
    bio: { type: String, trim: true, maxlength: 500, default: '' },
    interests: { type: [String], default: [] },
    skills: { type: [String], default: [] },
    profileImageUrl: { type: String, trim: true, default: '' },
  },
  { timestamps: true },
);

userSchema.set('toJSON', {
  transform(document, result) {
    delete result.__v;
    return result;
  },
});

export const User = mongoose.model('User', userSchema);
