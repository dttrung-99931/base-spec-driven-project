import { status } from '@grpc/grpc-js';
import type { PipeTransform, Type } from '@nestjs/common';
import { RpcException } from '@nestjs/microservices';
import { createZodValidationPipe, ZodValidationException } from 'nestjs-zod';

function messageFromZodError(error: unknown): string {
  if (error instanceof ZodValidationException) {
    const zodError = error.getZodError() as { message?: string } | undefined;
    return zodError?.message ?? error.message;
  }
  if (error instanceof Error) {
    return error.message;
  }
  return 'Validation failed';
}

export const RpcZodValidationPipe: Type<PipeTransform> = createZodValidationPipe({
  createValidationException: (error) =>
    new RpcException({
      code: status.INVALID_ARGUMENT,
      message: messageFromZodError(error),
    }),
});
