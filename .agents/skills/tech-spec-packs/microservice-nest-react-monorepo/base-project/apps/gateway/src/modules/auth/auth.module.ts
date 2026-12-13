import { Module } from '@nestjs/common';
import { IamGrpcModule } from '../../infrastructure/grpc/iam-grpc.module';
import { AuthController } from './auth.controller';
import { AuthGatewayService } from './auth.service';

@Module({
  imports: [IamGrpcModule],
  controllers: [AuthController],
  providers: [AuthGatewayService],
  exports: [AuthGatewayService],
})
export class AuthModule {}
