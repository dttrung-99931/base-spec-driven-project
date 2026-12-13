import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { type MicroserviceOptions, Transport } from '@nestjs/microservices';
import { AppLogger, setupGracefulShutdown } from '@packages/common';
import { IAM_V1_PACKAGE, IAM_V1_PROTO_PATH } from '@packages/contracts';
import { AppModule } from './app.module';
import { env } from './infrastructure/env';

async function bootstrap(): Promise<void> {
  const app = await NestFactory.create(AppModule, { bufferLogs: true });
  const logger = app.get(AppLogger);
  app.useLogger(logger);

  app.connectMicroservice<MicroserviceOptions>({
    transport: Transport.GRPC,
    options: {
      package: IAM_V1_PACKAGE,
      protoPath: IAM_V1_PROTO_PATH,
      url: `${env.IAM_GRPC_HOST}:${env.IAM_GRPC_PORT}`,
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
  await app.listen(env.IAM_HTTP_PORT);
  Logger.log(
    `iam-service gRPC ${env.IAM_GRPC_HOST}:${env.IAM_GRPC_PORT}, health :${env.IAM_HTTP_PORT}`,
  );
}

void bootstrap();
