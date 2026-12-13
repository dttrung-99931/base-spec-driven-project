import {
  loginRequestSchema,
  loginResponseSchema,
  registerRequestSchema,
  registerResponseSchema,
} from '@packages/validation-schemas';
import { createZodDto } from 'nestjs-zod';

export class LoginRequestDto extends createZodDto(loginRequestSchema) {}

export class LoginResponseDto extends createZodDto(loginResponseSchema) {}

export class RegisterRequestDto extends createZodDto(registerRequestSchema) {}

export class RegisterResponseDto extends createZodDto(registerResponseSchema) {}
