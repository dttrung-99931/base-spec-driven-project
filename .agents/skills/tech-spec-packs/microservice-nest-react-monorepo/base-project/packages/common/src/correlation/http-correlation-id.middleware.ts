import { Injectable, type NestMiddleware } from '@nestjs/common';
import type { NextFunction, Request, Response } from 'express';
import { CORRELATION_ID_HEADER, CorrelationIdService } from './correlation-id.service';

@Injectable()
export class HttpCorrelationIdMiddleware implements NestMiddleware {
  constructor(private readonly correlationIdService: CorrelationIdService) {}

  use(req: Request, res: Response, next: NextFunction): void {
    const id = this.correlationIdService.bind(req.header(CORRELATION_ID_HEADER) ?? undefined);
    res.setHeader(CORRELATION_ID_HEADER, id);
    next();
  }
}
