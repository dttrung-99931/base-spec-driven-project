import {
  loginRequestSchema,
  loginResponseSchema,
  registerRequestSchema,
  registerResponseSchema,
  userRoleSchema,
} from '@packages/validation-schemas';
import type { z } from 'zod';

export type UserRole = z.infer<typeof userRoleSchema>;
export type LoginRequestDto = z.infer<typeof loginRequestSchema>;
export type LoginResponseDto = z.infer<typeof loginResponseSchema>;
export type RegisterRequestDto = z.infer<typeof registerRequestSchema>;
export type RegisterResponseDto = z.infer<typeof registerResponseSchema>;

/** @deprecated Prefer `@packages/validation-schemas` for runtime schemas. */
export {
  userRoleSchema,
  loginRequestSchema,
  loginResponseSchema,
  registerRequestSchema,
  registerResponseSchema,
};
