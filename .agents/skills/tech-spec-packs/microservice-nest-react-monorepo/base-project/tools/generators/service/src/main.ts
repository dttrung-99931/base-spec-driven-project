import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { type MicroserviceOptions, Transport } from '@nestjs/microservices';
import { AppLogger, setupGracefulShutdown } from '@repo/common';
import { join } from 'node:path';
import { AppModule } from './app.module';
import { env } from './infrastructure/env';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule, { bufferLogs: true });
  const logger = app.get(AppLogger);
  app.useLogger(logger);

  app.connectMicroservice<MicroserviceOptions>({
    transport: Transport.GRPC,
    options: {
      package: '{{featureName}}.v1',
      protoPath: join(
        __dirname,
        '../../../packages/contracts/proto/{{featureName}}/v1/{{featureName}}.proto',
      ),
      url: `${env.{{FEATURE_NAME}}_GRPC_HOST}:${env.{{FEATURE_NAME}}_GRPC_PORT}`,
      loader: {
        keepCase: false,
        longs: String,
        enums: String,
        defaults: true,
        oneofs: true,
      },
    },
  });

  setupGracefulShutdown(app, logger);
  await app.startAllMicroservices();
  await app.listen(env.{{FEATURE_NAME}}_HTTP_PORT);
  Logger.log(
    `{{service-name}} gRPC ${env.{{FEATURE_NAME}}_GRPC_HOST}:${env.{{FEATURE_NAME}}_GRPC_PORT}, health :${env.{{FEATURE_NAME}}_HTTP_PORT}`,
  );
}

void bootstrap();
