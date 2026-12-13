import { BadRequestException, type PipeTransform, type Type } from '@nestjs/common';
import { createZodValidationPipe, ZodValidationException } from 'nestjs-zod';

export const HttpZodValidationPipe: Type<PipeTransform> = createZodValidationPipe({
  createValidationException: (error) =>
    error instanceof ZodValidationException ? error : new BadRequestException(error),
});
