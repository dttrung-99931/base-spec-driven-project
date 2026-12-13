import { Module } from '@nestjs/common';
import { APP_FILTER, APP_INTERCEPTOR } from '@nestjs/core';
import { CommonModule, CorrelationIdInterceptor, GlobalRpcExceptionFilter } from '@packages/common';
import { HealthModule } from './health/health.module';
import { PrismaModule } from './infrastructure/prisma/prisma.module';
import { IamModule } from './modules/iam/iam.module';

@Module({
  imports: [CommonModule, PrismaModule, HealthModule, IamModule],
  providers: [
    { provide: APP_INTERCEPTOR, useClass: CorrelationIdInterceptor },
    { provide: APP_FILTER, useClass: GlobalRpcExceptionFilter },
  ],
})
export class AppModule {}
