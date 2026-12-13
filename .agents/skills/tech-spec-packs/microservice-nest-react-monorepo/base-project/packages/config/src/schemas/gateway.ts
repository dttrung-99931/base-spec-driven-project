import { z } from 'zod';
import { baseEnvSchema } from './base';

export const gatewayEnvSchema = baseEnvSchema.extend({
  GATEWAY_HTTP_PORT: z.coerce.number().int().positive().default(3000),
  IAM_GRPC_URL: z.string().min(1).default('127.0.0.1:50051'),
  MERCHANT_GRPC_URL: z.string().min(1).default('127.0.0.1:50052'),
  GRPC_TIMEOUT_MS: z.coerce.number().int().positive().default(3000),
  JWT_SECRET: z.string().min(16).default('dev-only-change-me-jwt-secret'),
});

export type GatewayEnv = z.infer<typeof gatewayEnvSchema>;
