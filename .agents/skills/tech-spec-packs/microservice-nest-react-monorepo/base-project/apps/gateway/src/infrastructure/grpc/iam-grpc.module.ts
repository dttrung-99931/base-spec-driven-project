import { Module } from '@nestjs/common';
import { ClientsModule, Transport } from '@nestjs/microservices';
import { IAM_GRPC_CLIENT, IAM_V1_PACKAGE, IAM_V1_PROTO_PATH } from '@packages/contracts';
import { env } from '../env';

@Module({
  imports: [
    ClientsModule.register([
      {
        name: IAM_GRPC_CLIENT,
        transport: Transport.GRPC,
        options: {
          package: IAM_V1_PACKAGE,
          protoPath: IAM_V1_PROTO_PATH,
          url: env.IAM_GRPC_URL,
          loader: {
            keepCase: false,
            longs: String,
            enums: String,
            defaults: true,
            oneofs: true,
          },
          channelOptions: {
            'grpc.keepalive_time_ms': 10_000,
            'grpc.keepalive_timeout_ms': 5_000,
          },
        },
      },
    ]),
  ],
  exports: [ClientsModule],
})
export class IamGrpcModule {}
