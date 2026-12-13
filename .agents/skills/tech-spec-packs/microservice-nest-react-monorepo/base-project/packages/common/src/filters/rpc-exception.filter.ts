import { Catch, type RpcExceptionFilter, type ArgumentsHost, Logger } from '@nestjs/common';
import { RpcException } from '@nestjs/microservices';
import { Observable, throwError } from 'rxjs';
import { CorrelationIdService } from '../correlation/correlation-id.service';

@Catch()
export class GlobalRpcExceptionFilter implements RpcExceptionFilter {
  private readonly logger = new Logger(GlobalRpcExceptionFilter.name);

  constructor(private readonly correlationIdService: CorrelationIdService) {}

  catch(exception: unknown, _host: ArgumentsHost): Observable<never> {
    const correlationId = this.correlationIdService.getId();
    const error =
      exception instanceof RpcException
        ? exception
        : new RpcException({
            code: 13,
            message: exception instanceof Error ? exception.message : 'Internal error',
            correlationId,
          });

    this.logger.error(
      JSON.stringify({
        correlationId,
        error: exception instanceof Error ? exception.message : String(exception),
      }),
    );

    return throwError(() => error);
  }
}
