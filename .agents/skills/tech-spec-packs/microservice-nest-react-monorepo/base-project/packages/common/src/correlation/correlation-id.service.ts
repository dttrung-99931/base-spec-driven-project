import { Injectable } from '@nestjs/common';
import { AsyncLocalStorage } from 'node:async_hooks';
import { v4 as uuidv4 } from 'uuid';

export const CORRELATION_ID_HEADER = 'x-correlation-id';

type Store = { correlationId: string };

@Injectable()
export class CorrelationIdService {
  private readonly storage = new AsyncLocalStorage<Store>();

  run<T>(correlationId: string | undefined, fn: () => T): T {
    const id = correlationId?.trim() || uuidv4();
    return this.storage.run({ correlationId: id }, fn);
  }

  /** Bind correlation id for the rest of the current async context (HTTP middleware). */
  bind(correlationId: string | undefined): string {
    const id = correlationId?.trim() || uuidv4();
    this.storage.enterWith({ correlationId: id });
    return id;
  }

  getId(): string {
    return this.storage.getStore()?.correlationId ?? 'unknown';
  }
}
