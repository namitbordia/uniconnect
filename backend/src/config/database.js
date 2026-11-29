import mongoose from 'mongoose';

export async function connectToDatabase(uri) {
  await mongoose.connect(uri, { serverSelectionTimeoutMS: 10000 });
}
