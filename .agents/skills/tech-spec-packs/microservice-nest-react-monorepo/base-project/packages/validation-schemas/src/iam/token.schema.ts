import { z } from 'zod';
import { userRoleSchema } from './login.schema';

export const validateTokenRequestSchema = z.object({
  token: z.string().min(1),
});

export const validateTokenResponseSchema = z.object({
  userId: z.string(),
  email: z.string(),
  role: z.union([userRoleSchema, z.literal('')]),
  valid: z.boolean(),
});
