import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppLogger, setupGracefulShutdown } from '@packages/common';
import { AppModule } from './app.module';
import { env } from './infrastructure/env';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule, { bufferLogs: true });
  const logger = app.get(AppLogger);
  app.useLogger(logger);
  setupGracefulShutdown(app, logger);
  await app.listen(env.GATEWAY_HTTP_PORT);
  Logger.log(`gateway listening on :${env.GATEWAY_HTTP_PORT}`);
}

void bootstrap();
