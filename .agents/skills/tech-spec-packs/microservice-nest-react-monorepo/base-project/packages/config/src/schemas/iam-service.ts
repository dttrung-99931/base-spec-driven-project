import { z } from 'zod';
import { baseEnvSchema } from './base';

export const iamServiceEnvSchema = baseEnvSchema.extend({
  IAM_DATABASE_URL: z.string().url(),
  IAM_GRPC_HOST: z.string().min(1).default('0.0.0.0'),
  IAM_GRPC_PORT: z.coerce.number().int().positive().default(50051),
  IAM_HTTP_PORT: z.coerce.number().int().positive().default(3001),
  JWT_SECRET: z.string().min(16),
  JWT_EXPIRES_IN: z.string().min(1).default('7d'),
  ADMIN_EMAIL: z.string().email(),
  ADMIN_PASSWORD: z.string().min(6),
});

export type IamServiceEnv = z.infer<typeof iamServiceEnvSchema>;
