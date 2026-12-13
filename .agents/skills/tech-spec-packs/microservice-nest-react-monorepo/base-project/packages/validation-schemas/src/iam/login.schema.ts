import { z } from 'zod';

export const userRoleSchema = z.enum(['admin', 'merchant', 'customer']);

export const loginRequestSchema = z.object({
  email: z.string().email({ message: 'Valid email is required' }),
  password: z.string().min(1, { message: 'Password is required' }),
});

export const loginResponseSchema = z.object({
  userId: z.string().min(1),
  email: z.string().email(),
  role: userRoleSchema,
  token: z.string().min(1),
});

export const registerRequestSchema = z.object({
  email: z.string().email({ message: 'Valid email is required' }),
  password: z.string().min(6, { message: 'Password must be at least 6 characters' }),
  role: z.string().optional(),
});

export const registerResponseSchema = z.object({
  userId: z.string().min(1),
  email: z.string().email(),
  role: userRoleSchema,
});
