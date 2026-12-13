import {
  type CallHandler,
  type ExecutionContext,
  Injectable,
  type NestInterceptor,
} from '@nestjs/common';
import type { Observable } from 'rxjs';
import { CORRELATION_ID_HEADER, CorrelationIdService } from './correlation-id.service';

@Injectable()
export class CorrelationIdInterceptor implements NestInterceptor {
  constructor(private readonly correlationIdService: CorrelationIdService) {}

  intercept(context: ExecutionContext, next: CallHandler): Observable<unknown> {
    const headerValue = this.extractCorrelationId(context);
    return this.correlationIdService.run(headerValue, () => next.handle());
  }

  private extractCorrelationId(context: ExecutionContext): string | undefined {
    try {
      const rpcContext = context.switchToRpc().getContext<{
        get?: (key: string) => string | Buffer | string[] | undefined;
      }>();
      const raw = rpcContext?.get?.(CORRELATION_ID_HEADER);
      if (Array.isArray(raw)) {
        return raw[0] != null ? String(raw[0]) : undefined;
      }
      if (raw != null) {
        return String(raw);
      }
    } catch {
      // Non-RPC contexts leave correlation id unset; a new one is generated.
    }
    return undefined;
  }
}
