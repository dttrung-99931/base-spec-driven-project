import { z } from 'zod';

/**
 * Scaffold only. Move this schema into `@repo/validation-schemas` and the
 * nestjs-zod class into `@repo/nest-dto`, then import the shared DTO here.
 */
export const create{{FeatureName}}Schema = z.object({
  title: z.string().min(1).max(200),
  description: z.string().max(2000).optional().default(''),
});
