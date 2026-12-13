import { Injectable, type LoggerService } from '@nestjs/common';
import { CorrelationIdService } from '../correlation/correlation-id.service';

type Level = 'log' | 'error' | 'warn' | 'debug' | 'verbose';

@Injectable()
export class AppLogger implements LoggerService {
  constructor(private readonly correlationIdService: CorrelationIdService) {}

  log(message: unknown, context?: string): void {
    this.write('log', message, context);
  }

  error(message: unknown, trace?: string, context?: string): void {
    this.write('error', message, context, trace);
  }

  warn(message: unknown, context?: string): void {
    this.write('warn', message, context);
  }

  debug?(message: unknown, context?: string): void {
    this.write('debug', message, context);
  }

  verbose?(message: unknown, context?: string): void {
    this.write('verbose', message, context);
  }

  private write(level: Level, message: unknown, context?: string, trace?: string): void {
    const payload = {
      level,
      message: typeof message === 'string' ? message : JSON.stringify(message),
      context,
      trace,
      correlationId: this.correlationIdService.getId(),
      timestamp: new Date().toISOString(),
    };
    // Structured JSON logging for aggregation; Nest forbids console.log in app code.
    process.stdout.write(`${JSON.stringify(payload)}\n`);
  }
}
