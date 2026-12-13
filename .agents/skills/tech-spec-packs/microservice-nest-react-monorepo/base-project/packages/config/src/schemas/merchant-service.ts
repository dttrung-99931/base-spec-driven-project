import { z } from 'zod';
import { baseEnvSchema } from './base';

export const merchantServiceEnvSchema = baseEnvSchema.extend({
  MERCHANT_DATABASE_URL: z.string().url(),
  MERCHANT_GRPC_HOST: z.string().min(1).default('0.0.0.0'),
  MERCHANT_GRPC_PORT: z.coerce.number().int().positive().default(50052),
  MERCHANT_HTTP_PORT: z.coerce.number().int().positive().default(3002),
});

export type MerchantServiceEnv = z.infer<typeof merchantServiceEnvSchema>;
