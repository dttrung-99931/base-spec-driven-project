import { Module } from '@nestjs/common';
import { MerchantGrpcModule } from '../../infrastructure/grpc/merchant-grpc.module';
import { MerchantsController } from './merchants.controller';
import { MerchantsGatewayService } from './merchants.service';

@Module({
  imports: [MerchantGrpcModule],
  controllers: [MerchantsController],
  providers: [MerchantsGatewayService],
})
export class MerchantsModule {}
