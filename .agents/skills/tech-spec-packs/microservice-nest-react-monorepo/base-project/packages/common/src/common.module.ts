import { Global, Module } from '@nestjs/common';
import { CorrelationIdInterceptor } from './correlation/correlation-id.interceptor';
import { CorrelationIdService } from './correlation/correlation-id.service';
import { HttpCorrelationIdMiddleware } from './correlation/http-correlation-id.middleware';
import { GlobalHttpExceptionFilter } from './filters/http-exception.filter';
import { GlobalRpcExceptionFilter } from './filters/rpc-exception.filter';
import { AppLogger } from './logger/app-logger';

@Global()
@Module({
  providers: [
    CorrelationIdService,
    AppLogger,
    CorrelationIdInterceptor,
    HttpCorrelationIdMiddleware,
    GlobalRpcExceptionFilter,
    GlobalHttpExceptionFilter,
  ],
  exports: [
    CorrelationIdService,
    AppLogger,
    CorrelationIdInterceptor,
    HttpCorrelationIdMiddleware,
    GlobalRpcExceptionFilter,
    GlobalHttpExceptionFilter,
  ],
})
export class CommonModule {}
