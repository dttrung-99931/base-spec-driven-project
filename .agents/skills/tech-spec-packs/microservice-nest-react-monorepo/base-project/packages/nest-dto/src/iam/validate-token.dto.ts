import {
  validateTokenRequestSchema,
  validateTokenResponseSchema,
} from '@packages/validation-schemas';
import { createZodDto } from 'nestjs-zod';

export class ValidateTokenRequestDto extends createZodDto(validateTokenRequestSchema) {}

export class ValidateTokenResponseDto extends createZodDto(validateTokenResponseSchema) {}
