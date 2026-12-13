import { Module } from '@nestjs/common';
import { ClientsModule, Transport } from '@nestjs/microservices';
import {
  MERCHANT_GRPC_CLIENT,
  MERCHANT_V1_PACKAGE,
  MERCHANT_V1_PROTO_PATH,
} from '@packages/contracts';
import { env } from '../env';

@Module({
  imports: [
    ClientsModule.register([
      {
        name: MERCHANT_GRPC_CLIENT,
        transport: Transport.GRPC,
        options: {
          package: MERCHANT_V1_PACKAGE,
          protoPath: MERCHANT_V1_PROTO_PATH,
          url: env.MERCHANT_GRPC_URL,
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
export class MerchantGrpcModule {}
